<?php
class Colis {
    private $conn;
    private $table_name = "Colis";

    public $id;
    public $numero_suivi;
    public $utilisateur_id;
    public $destinataire_nom;
    public $destinataire_email;
    public $destinataire_telephone;
    public $pays_destination_id;
    public $est_fragile;
    public $statut_actuel;
    public $cout_prevu;
    public $cout_reel;

    public function __construct($db) {
        $this->conn = $db;
    }

    public function generateTrackingNumber() {
        $year = date("y");
        $query = "SELECT COUNT(*) as total FROM " . $this->table_name . " WHERE numero_suivi LIKE 'COL$year%'";
        $stmt = $this->conn->prepare($query);
        $stmt->execute();
        $row = $stmt->fetch(PDO::FETCH_ASSOC);
        $count = $row['total'] + 1;
        return "COL" . $year . str_pad($count, 6, "0", STR_PAD_LEFT);
    }

    public function create() {
        $this->numero_suivi = $this->generateTrackingNumber();

        $query = "INSERT INTO " . $this->table_name . "
                  SET numero_suivi=:numero_suivi, utilisateur_id=:utilisateur_id,
                  expediteur_nom=:expediteur_nom, expediteur_telephone=:expediteur_telephone,
                  expediteur_email=:expediteur_email, pays_depart_id=:pays_depart_id,
                  destinataire_nom=:destinataire_nom, destinataire_email=:destinataire_email,
                  destinataire_telephone=:destinataire_telephone, pays_destination_id=:pays_destination_id,
                  poids_kg=:poids_kg, longueur_cm=:longueur_cm, largeur_cm=:largeur_cm, hauteur_cm=:hauteur_cm,
                  type_contenu=:type_contenu, description=:description,
                  est_fragile=:est_fragile, statut_actuel=:statut_actuel,
                  cout_prevu=:cout_prevu, cout_reel=:cout_reel";

        $stmt = $this->conn->prepare($query);
        $this->est_fragile = $this->est_fragile ? 1 : 0;
        $this->statut_actuel = $this->statut_actuel ?? 'Enregistré';

        $stmt->bindParam(":numero_suivi", $this->numero_suivi);
        $stmt->bindParam(":utilisateur_id", $this->utilisateur_id);
        $stmt->bindParam(":expediteur_nom", $this->expediteur_nom);
        $stmt->bindParam(":expediteur_telephone", $this->expediteur_telephone);
        $stmt->bindParam(":expediteur_email", $this->expediteur_email);
        $stmt->bindParam(":pays_depart_id", $this->pays_depart_id);
        $stmt->bindParam(":destinataire_nom", $this->destinataire_nom);
        $stmt->bindParam(":destinataire_email", $this->destinataire_email);
        $stmt->bindParam(":destinataire_telephone", $this->destinataire_telephone);
        $stmt->bindParam(":pays_destination_id", $this->pays_destination_id);
        $stmt->bindParam(":poids_kg", $this->poids_kg);
        $stmt->bindParam(":longueur_cm", $this->longueur_cm);
        $stmt->bindParam(":largeur_cm", $this->largeur_cm);
        $stmt->bindParam(":hauteur_cm", $this->hauteur_cm);
        $stmt->bindParam(":type_contenu", $this->type_contenu);
        $stmt->bindParam(":description", $this->description);
        $stmt->bindParam(":est_fragile", $this->est_fragile, PDO::PARAM_INT);
        $stmt->bindParam(":statut_actuel", $this->statut_actuel);
        $stmt->bindParam(":cout_prevu", $this->cout_prevu);
        $stmt->bindParam(":cout_reel", $this->cout_reel);

        if ($stmt->execute()) {
            return $this->conn->lastInsertId();
        }
        return false;
    }

    /**
     * Liste paginée des colis avec recherche
     */
    public function getAll($search = null, $limite = 50, $offset = 0) {
        $where = "";
        if ($search) {
            $search = "%" . htmlspecialchars(strip_tags($search)) . "%";
            $where = "WHERE c.numero_suivi LIKE :search
                         OR c.destinataire_nom LIKE :search2
                         OR c.destinataire_telephone LIKE :search3
                         OR c.statut_actuel LIKE :search4";
        }

        $query = "SELECT c.id, c.numero_suivi, c.destinataire_nom, c.destinataire_telephone,
                         c.destinataire_email, c.statut_actuel, c.est_fragile,
                         c.cout_prevu, c.cout_reel, c.date_creation,
                         p.nom_pays as destination_pays
                  FROM " . $this->table_name . " c
                  LEFT JOIN Pays p ON c.pays_destination_id = p.id
                  $where
                  ORDER BY c.date_creation DESC
                  LIMIT :limite OFFSET :offset";

        $stmt = $this->conn->prepare($query);
        if ($search) {
            $stmt->bindParam(":search", $search);
            $stmt->bindParam(":search2", $search);
            $stmt->bindParam(":search3", $search);
            $stmt->bindParam(":search4", $search);
        }
        $stmt->bindParam(":limite", $limite, PDO::PARAM_INT);
        $stmt->bindParam(":offset", $offset, PDO::PARAM_INT);
        $stmt->execute();
        return $stmt->fetchAll(PDO::FETCH_ASSOC);
    }

    /**
     * Détail complet d'un colis avec ses étapes
     */
    public function getById($id) {
        $query = "SELECT c.*, p.nom_pays as destination_pays
                  FROM " . $this->table_name . " c
                  LEFT JOIN Pays p ON c.pays_destination_id = p.id
                  WHERE c.id = :id LIMIT 1";
        $stmt = $this->conn->prepare($query);
        $stmt->bindParam(':id', $id, PDO::PARAM_INT);
        $stmt->execute();
        $row = $stmt->fetch(PDO::FETCH_ASSOC);
        if (!$row) return null;

        // Charger les étapes
        $query_etapes = "SELECT e.id, e.description_statut, e.date_heure, p.nom_pays as pays_etape,
                                u.nom as manager_nom
                         FROM Etapes_Expedition e
                         LEFT JOIN Pays p ON e.pays_etape_id = p.id
                         LEFT JOIN Utilisateurs u ON e.manager_id = u.id
                         WHERE e.colis_id = :colis_id
                         ORDER BY e.date_heure DESC";
        $stmt2 = $this->conn->prepare($query_etapes);
        $stmt2->bindParam(':colis_id', $id, PDO::PARAM_INT);
        $stmt2->execute();
        $row['etapes'] = $stmt2->fetchAll(PDO::FETCH_ASSOC);
        return $row;
    }

    /**
     * Mise à jour du statut d'un colis individuel
     */
    public function updateStatut($id, $nouveau_statut, $manager_id, $pays_etape_id, $note = null) {
        try {
            $this->conn->beginTransaction();

            // Mettre à jour le statut global
            $query = "UPDATE " . $this->table_name . " SET statut_actuel = :statut WHERE id = :id";
            $stmt = $this->conn->prepare($query);
            $stmt->bindParam(':statut', $nouveau_statut);
            $stmt->bindParam(':id', $id, PDO::PARAM_INT);
            $stmt->execute();

            // Ajouter une étape de suivi
            $description = $note ? $nouveau_statut . ' - ' . $note : $nouveau_statut;
            $query_etape = "INSERT INTO Etapes_Expedition (colis_id, pays_etape_id, description_statut, manager_id)
                            VALUES (:colis_id, :pays_etape_id, :description, :manager_id)";
            $stmt2 = $this->conn->prepare($query_etape);
            $stmt2->bindParam(':colis_id', $id, PDO::PARAM_INT);
            $stmt2->bindParam(':pays_etape_id', $pays_etape_id);
            $stmt2->bindParam(':description', $description);
            $stmt2->bindParam(':manager_id', $manager_id);
            $stmt2->execute();

            $this->conn->commit();
            return true;
        } catch (\Exception $e) {
            $this->conn->rollBack();
            return false;
        }
    }

    /**
     * Ajouter une étape de position sans changer le statut principal
     */
    public function addEtape($colis_id, $pays_etape_id, $description, $manager_id) {
        $query = "INSERT INTO Etapes_Expedition (colis_id, pays_etape_id, description_statut, manager_id)
                  VALUES (:colis_id, :pays_etape_id, :description, :manager_id)";
        $stmt = $this->conn->prepare($query);
        $stmt->bindParam(':colis_id', $colis_id, PDO::PARAM_INT);
        $stmt->bindParam(':pays_etape_id', $pays_etape_id);
        $stmt->bindParam(':description', $description);
        $stmt->bindParam(':manager_id', $manager_id);
        return $stmt->execute();
    }

    public function getTrackingInfo($query_str) {
        $query = "SELECT c.*, p.nom_pays as destination_pays
                  FROM " . $this->table_name . " c
                  LEFT JOIN Pays p ON c.pays_destination_id = p.id
                  WHERE c.numero_suivi = :query_str
                     OR c.destinataire_email = :query_str_email
                     OR c.destinataire_telephone = :query_str_tel";
        $stmt = $this->conn->prepare($query);
        $query_str = htmlspecialchars(strip_tags($query_str));
        $stmt->bindParam(":query_str", $query_str);
        $stmt->bindParam(":query_str_email", $query_str);
        $stmt->bindParam(":query_str_tel", $query_str);
        $stmt->execute();

        $results = [];
        while ($row = $stmt->fetch(PDO::FETCH_ASSOC)) {
            $colis_id = $row['id'];
            $query_etapes = "SELECT e.description_statut, e.date_heure, p.nom_pays as pays_etape
                             FROM Etapes_Expedition e
                             LEFT JOIN Pays p ON e.pays_etape_id = p.id
                             WHERE e.colis_id = :colis_id ORDER BY e.date_heure DESC";
            $stmt_etapes = $this->conn->prepare($query_etapes);
            $stmt_etapes->bindParam(':colis_id', $colis_id);
            $stmt_etapes->execute();
            $row['etapes'] = $stmt_etapes->fetchAll(PDO::FETCH_ASSOC);
            $results[] = $row;
        }
        return $results;
    }

    public function bulkUpdateStatus($pays_destination_id, $pays_relais_actuel_id, $nouveau_statut, $nouveau_pays_etape_id, $manager_id) {
        try {
            $this->conn->beginTransaction();
            $query = "SELECT c.id FROM " . $this->table_name . " c
                      WHERE c.pays_destination_id = :pays_destination_id
                      AND c.statut_actuel != 'Livré'
                      AND (
                          SELECT pays_etape_id FROM Etapes_Expedition e
                          WHERE e.colis_id = c.id ORDER BY e.date_heure DESC LIMIT 1
                      ) = :pays_relais_actuel_id";

            $stmt = $this->conn->prepare($query);
            $stmt->bindParam(":pays_destination_id", $pays_destination_id);
            $stmt->bindParam(":pays_relais_actuel_id", $pays_relais_actuel_id);
            $stmt->execute();
            $colis_ids = $stmt->fetchAll(PDO::FETCH_COLUMN);

            if (empty($colis_ids)) {
                $this->conn->rollBack();
                return 0;
            }

            $insert_query = "INSERT INTO Etapes_Expedition (colis_id, pays_etape_id, description_statut, manager_id) VALUES ";
            $insert_values = [];
            $insert_params = [];
            foreach ($colis_ids as $index => $cid) {
                $insert_values[] = "(:cid$index, :peid$index, :desc$index, :mid$index)";
                $insert_params[":cid$index"] = $cid;
                $insert_params[":peid$index"] = $nouveau_pays_etape_id;
                $insert_params[":desc$index"] = $nouveau_statut;
                $insert_params[":mid$index"] = $manager_id;
            }

            $insert_query .= implode(', ', $insert_values);
            $stmt_insert = $this->conn->prepare($insert_query);
            foreach ($insert_params as $key => &$val) {
                $stmt_insert->bindParam($key, $val);
            }
            $stmt_insert->execute();

            $inQuery = implode(',', array_map('intval', $colis_ids));
            $update_query = "UPDATE " . $this->table_name . " SET statut_actuel = :nouveau_statut WHERE id IN ($inQuery)";
            $stmt_update = $this->conn->prepare($update_query);
            $stmt_update->bindParam(":nouveau_statut", $nouveau_statut);
            $stmt_update->execute();

            $this->conn->commit();
            return count($colis_ids);
        } catch (\Exception $e) {
            $this->conn->rollBack();
            return false;
        }
    }

    public function getDashboardStats() {
        $stats = [];
        $stmt = $this->conn->query("SELECT COUNT(*) as total FROM " . $this->table_name);
        $stats['total'] = $stmt->fetch(PDO::FETCH_ASSOC)['total'];

        $stmt = $this->conn->query("SELECT COUNT(*) as active FROM " . $this->table_name . " WHERE statut_actuel NOT IN ('Livré', 'Annulé')");
        $stats['active'] = $stmt->fetch(PDO::FETCH_ASSOC)['active'];

        $stmt = $this->conn->query("SELECT COUNT(*) as delivered_today FROM Etapes_Expedition WHERE description_statut LIKE 'Livré%' AND DATE(date_heure) = CURDATE()");
        $stats['delivered_today'] = $stmt->fetch(PDO::FETCH_ASSOC)['delivered_today'];

        $stmt = $this->conn->query("SELECT COUNT(*) as colis_retard FROM " . $this->table_name . " WHERE statut_actuel LIKE '%Retard%' OR statut_actuel LIKE '%Alerte%' OR statut_actuel LIKE '%Bloqué%'");
        $stats['delayed'] = $stmt->fetch(PDO::FETCH_ASSOC)['colis_retard'];

        return $stats;
    }
}
?>
