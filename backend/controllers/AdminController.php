<?php
require_once 'models/Colis.php';
require_once 'models/Pays.php';
require_once 'models/Utilisateur.php';
require_once 'utils/JwtHelper.php';

class AdminController {
    private $db;
    private $colis;
    private $pays;
    private $utilisateur;

    public function __construct() {
        $database = new Database();
        $this->db = $database->getConnection();
        $this->colis = new Colis($this->db);
        $this->pays = new Pays($this->db);
        $this->utilisateur = new Utilisateur($this->db);
    }

    public function handleRequest($method, $uri) {
        // Colis Routes
        if ($method === 'POST' && strpos($uri, '/api/admin/colis/create') === 0) {
            $this->createColis();
        } elseif ($method === 'GET' && preg_match('/\/api\/admin\/colis\/(\d+)\/detail$/', $uri, $m)) {
            $this->getColisDetail($m[1]);
        } elseif ($method === 'PUT' && preg_match('/\/api\/admin\/colis\/(\d+)\/statut$/', $uri, $m)) {
            $this->updateColisStatut($m[1]);
        } elseif ($method === 'POST' && preg_match('/\/api\/admin\/colis\/(\d+)\/etape$/', $uri, $m)) {
            $this->addEtape($m[1]);
        } elseif ($method === 'PUT' && strpos($uri, '/api/admin/colis/bulk_update') === 0) {
            $this->bulkUpdate();
        } elseif ($method === 'GET' && strpos($uri, '/api/admin/colis') === 0) {
            $this->getColisList();
        }
        // Dashboard
        elseif ($method === 'GET' && strpos($uri, '/api/admin/dashboard') === 0) {
            $this->getDashboard();
        }
        // Pays
        elseif ($method === 'GET' && strpos($uri, '/api/admin/pays') === 0) {
            $this->getPays();
        }
        // Utilisateurs
        elseif ($method === 'POST' && strpos($uri, '/api/admin/utilisateurs/create') === 0) {
            $this->createUtilisateur();
        } elseif ($method === 'PUT' && preg_match('/\/api\/admin\/utilisateurs\/(\d+)$/', $uri, $m)) {
            $this->updateUtilisateur($m[1]);
        } elseif ($method === 'DELETE' && preg_match('/\/api\/admin\/utilisateurs\/(\d+)$/', $uri, $m)) {
            $this->deleteUtilisateur($m[1]);
        } elseif ($method === 'GET' && preg_match('/\/api\/admin\/utilisateurs\/(\d+)$/', $uri, $m)) {
            $this->getUtilisateurDetail($m[1]);
        } elseif ($method === 'GET' && strpos($uri, '/api/admin/utilisateurs') === 0) {
            $this->getUtilisateurs();
        } else {
            Response::json(404, false, "Endpoint admin introuvable.");
        }
    }

    private function getPays() {
        JwtHelper::enforceAdminOrManager();
        $results = $this->pays->getAll();
        Response::json(200, true, "Liste des pays.", $results);
    }

    private function getColisList() {
        JwtHelper::enforceAdminOrManager();
        $search = isset($_GET['q']) ? $_GET['q'] : null;
        $page = isset($_GET['page']) ? max(1, intval($_GET['page'])) : 1;
        $limite = 30;
        $offset = ($page - 1) * $limite;
        $results = $this->colis->getAll($search, $limite, $offset);
        Response::json(200, true, "Liste des colis.", $results);
    }

    private function getColisDetail($id) {
        JwtHelper::enforceAdminOrManager();
        $colis = $this->colis->getById(intval($id));
        if (!$colis) {
            Response::json(404, false, "Colis introuvable.");
            return;
        }
        Response::json(200, true, "Détail du colis.", $colis);
    }

    private function updateColisStatut($id) {
        $user = JwtHelper::enforceAdminOrManager();
        $data = json_decode(file_get_contents("php://input"));
        if (empty($data->nouveau_statut) || empty($data->pays_etape_id)) {
            Response::json(400, false, "Nouveau statut et pays sont requis.");
            return;
        }
        $note = isset($data->note) ? $data->note : null;
        $ok = $this->colis->updateStatut(intval($id), $data->nouveau_statut, $user->data->id, $data->pays_etape_id, $note);
        if ($ok) {
            Response::json(200, true, "Statut du colis mis à jour.");
        } else {
            Response::json(500, false, "Erreur lors de la mise à jour.");
        }
    }

    private function addEtape($colis_id) {
        $user = JwtHelper::enforceAdminOrManager();
        $data = json_decode(file_get_contents("php://input"));
        if (empty($data->pays_etape_id) || empty($data->description)) {
            Response::json(400, false, "Pays et description sont requis.");
            return;
        }
        $ok = $this->colis->addEtape(intval($colis_id), $data->pays_etape_id, $data->description, $user->data->id);
        if ($ok) {
            Response::json(200, true, "Étape ajoutée avec succès.");
        } else {
            Response::json(500, false, "Erreur lors de l'ajout de l'étape.");
        }
    }

    private function getUtilisateurs() {
        JwtHelper::enforceAdmin();
        $query = "SELECT id, nom, email, telephone, role, cree_le AS date_creation FROM Utilisateurs ORDER BY cree_le DESC";
        $stmt = $this->db->prepare($query);
        $stmt->execute();
        $results = $stmt->fetchAll(PDO::FETCH_ASSOC);
        Response::json(200, true, "Liste des utilisateurs.", $results);
    }

    private function getUtilisateurDetail($id) {
        JwtHelper::enforceAdmin();
        $stmt = $this->db->prepare("SELECT id, nom, email, telephone, role, cree_le AS date_creation FROM Utilisateurs WHERE id = :id");
        $stmt->bindParam(':id', $id);
        $stmt->execute();
        $user = $stmt->fetch(PDO::FETCH_ASSOC);
        if (!$user) { Response::json(404, false, "Utilisateur introuvable."); return; }
        // Nombre de colis liés
        $stmt2 = $this->db->prepare("SELECT COUNT(*) as nb_colis FROM Colis WHERE utilisateur_id = :id");
        $stmt2->bindParam(':id', $id);
        $stmt2->execute();
        $user['nb_colis'] = $stmt2->fetch(PDO::FETCH_ASSOC)['nb_colis'];
        Response::json(200, true, "Détail utilisateur.", $user);
    }

    private function updateUtilisateur($id) {
        JwtHelper::enforceAdmin();
        $data = json_decode(file_get_contents("php://input"));
        $fields = [];
        $params = [':id' => $id];
        if (!empty($data->nom)) { $fields[] = 'nom = :nom'; $params[':nom'] = htmlspecialchars(strip_tags($data->nom)); }
        if (!empty($data->telephone)) { $fields[] = 'telephone = :telephone'; $params[':telephone'] = htmlspecialchars(strip_tags($data->telephone)); }
        if (!empty($data->role)) {
            $roles_valides = ['admin', 'gestionnaire', 'client'];
            if (!in_array($data->role, $roles_valides)) { Response::json(400, false, "Role invalide."); return; }
            $fields[] = 'role = :role'; $params[':role'] = $data->role;
        }
        if (!empty($data->mot_de_passe)) {
            $fields[] = 'mot_de_passe = :mdp';
            $params[':mdp'] = password_hash($data->mot_de_passe, PASSWORD_BCRYPT);
        }
        if (empty($fields)) { Response::json(400, false, "Aucun champ à modifier."); return; }
        $sql = "UPDATE Utilisateurs SET " . implode(', ', $fields) . " WHERE id = :id";
        $stmt = $this->db->prepare($sql);
        if ($stmt->execute($params)) {
            Response::json(200, true, "Utilisateur mis à jour avec succès.");
        } else {
            Response::json(500, false, "Erreur lors de la mise à jour.");
        }
    }

    private function deleteUtilisateur($id) {
        JwtHelper::enforceAdmin();
        // Sécurité : ne pas supprimer son propre compte
        $user = JwtHelper::enforceAdmin();
        if ($user->data->id == $id) {
            Response::json(403, false, "Vous ne pouvez pas supprimer votre propre compte.");
            return;
        }
        $stmt = $this->db->prepare("DELETE FROM Utilisateurs WHERE id = :id");
        $stmt->bindParam(':id', $id);
        if ($stmt->execute() && $stmt->rowCount() > 0) {
            Response::json(200, true, "Utilisateur supprimé avec succès.");
        } else {
            Response::json(404, false, "Utilisateur introuvable ou déjà supprimé.");
        }
    }

    private function createUtilisateur() {
        JwtHelper::enforceAdmin();
        $data = json_decode(file_get_contents("php://input"));
        if (!empty($data->nom) && !empty($data->email) && !empty($data->mot_de_passe) && !empty($data->role)) {
            $roles_valides = ['admin', 'gestionnaire', 'client'];
            if (!in_array($data->role, $roles_valides)) {
                Response::json(400, false, "Role invalide.");
                return;
            }
            $this->utilisateur->nom = $data->nom;
            $this->utilisateur->email = $data->email;
            $this->utilisateur->telephone = isset($data->telephone) ? $data->telephone : null;
            $this->utilisateur->mot_de_passe = $data->mot_de_passe;
            $this->utilisateur->role = $data->role;
            if ($this->utilisateur->emailExists()) {
                Response::json(400, false, "Cet email est déjà utilisé.");
                return;
            }
            if ($this->utilisateur->create()) {
                Response::json(201, true, "Utilisateur ({$data->role}) créé avec succès.");
            } else {
                Response::json(503, false, "Erreur serveur.");
            }
        } else {
            Response::json(400, false, "nom, email, mot_de_passe et role sont requis.");
        }
    }

    private function createColis() {
        $user = JwtHelper::enforceAdminOrManager();
        $data = json_decode(file_get_contents("php://input"));
        if (!empty($data->destinataire_nom) && !empty($data->pays_destination_id)) {
            // Expéditeur
            $this->colis->expediteur_nom = isset($data->expediteur_nom) ? $data->expediteur_nom : null;
            $this->colis->expediteur_telephone = isset($data->expediteur_telephone) ? $data->expediteur_telephone : null;
            $this->colis->expediteur_email = isset($data->expediteur_email) ? $data->expediteur_email : null;
            $this->colis->pays_depart_id = isset($data->pays_depart_id) ? $data->pays_depart_id : null;
            // Destinataire
            $this->colis->utilisateur_id = isset($data->utilisateur_id) ? $data->utilisateur_id : null;
            $this->colis->destinataire_nom = $data->destinataire_nom;
            $this->colis->destinataire_email = isset($data->destinataire_email) ? $data->destinataire_email : null;
            $this->colis->destinataire_telephone = isset($data->destinataire_telephone) ? $data->destinataire_telephone : null;
            $this->colis->pays_destination_id = $data->pays_destination_id;
            // Colis physique
            $this->colis->poids_kg = isset($data->poids_kg) ? $data->poids_kg : null;
            $this->colis->longueur_cm = isset($data->longueur_cm) ? $data->longueur_cm : null;
            $this->colis->largeur_cm = isset($data->largeur_cm) ? $data->largeur_cm : null;
            $this->colis->hauteur_cm = isset($data->hauteur_cm) ? $data->hauteur_cm : null;
            $this->colis->type_contenu = isset($data->type_contenu) ? $data->type_contenu : 'Autre';
            $this->colis->description = isset($data->description) ? $data->description : null;
            $this->colis->est_fragile = isset($data->est_fragile) ? $data->est_fragile : false;
            // Finance
            $this->colis->statut_actuel = isset($data->statut_actuel) ? $data->statut_actuel : 'Enregistré';
            $this->colis->cout_prevu = isset($data->cout_prevu) ? $data->cout_prevu : null;
            $this->colis->cout_reel = null;

            $new_id = $this->colis->create();
            if ($new_id) {
                // Étape initiale automatique si pays de départ fourni
                if (isset($data->pays_depart_id) && $data->pays_depart_id) {
                    $q = "INSERT INTO Etapes_Expedition (colis_id, pays_etape_id, description_statut, manager_id)
                          VALUES (:colis_id, :pays_etape_id, 'Colis enregistré', :manager_id)";
                    $s = $this->db->prepare($q);
                    $s->bindParam(':colis_id', $new_id);
                    $s->bindParam(':pays_etape_id', $data->pays_depart_id);
                    $s->bindParam(':manager_id', $user->data->id);
                    $s->execute();
                }
                Response::json(201, true, "Colis créé.", [
                    "numero_suivi" => $this->colis->numero_suivi,
                    "colis_id" => (int)$new_id,
                ]);
            } else {
                Response::json(503, false, "Erreur lors de la création.");
            }
        } else {
            Response::json(400, false, "Nom destinataire et destination requis.");
        }
    }

    private function bulkUpdate() {
        $user = JwtHelper::enforceAdminOrManager();
        $data = json_decode(file_get_contents("php://input"));
        if (!empty($data->pays_destination_id) && !empty($data->pays_relais_actuel_id) &&
            !empty($data->nouveau_statut) && !empty($data->nouveau_pays_etape_id)) {
            $count = $this->colis->bulkUpdateStatus(
                $data->pays_destination_id, $data->pays_relais_actuel_id,
                $data->nouveau_statut, $data->nouveau_pays_etape_id, $user->data->id
            );
            if ($count !== false) {
                Response::json(200, true, "$count colis mis à jour.", ["colis_mis_a_jour" => $count]);
            } else {
                Response::json(500, false, "Erreur lors de la mise à jour groupée.");
            }
        } else {
            Response::json(400, false, "Tous les paramètres sont obligatoires.");
        }
    }

    private function getDashboard() {
        JwtHelper::enforceAdminOrManager();
        $stats = $this->colis->getDashboardStats();
        Response::json(200, true, "Statistiques.", $stats);
    }
}
?>
