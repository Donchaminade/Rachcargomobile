<?php
class Utilisateur {
    private $conn;
    private $table_name = "Utilisateurs";

    public $id;
    public $nom;
    public $email;
    public $telephone;
    public $mot_de_passe;
    public $role;

    public function __construct($db) {
        $this->conn = $db;
    }

    public function login() {
        $query = "SELECT id, nom, mot_de_passe, role FROM " . $this->table_name . " WHERE email = :email LIMIT 0,1";
        $stmt = $this->conn->prepare($query);
        
        $this->email = htmlspecialchars(strip_tags($this->email));
        $stmt->bindParam(":email", $this->email);
        $stmt->execute();
        
        if($stmt->rowCount() > 0) {
            $row = $stmt->fetch(PDO::FETCH_ASSOC);
            if(password_verify($this->mot_de_passe, $row['mot_de_passe'])) {
                $this->id = $row['id'];
                $this->nom = $row['nom'];
                $this->role = $row['role'];
                return true;
            }
        }
        return false;
    }

    public function create() {
        $query = "INSERT INTO " . $this->table_name . " SET nom=:nom, email=:email, telephone=:telephone, mot_de_passe=:mot_de_passe, role=:role";
        $stmt = $this->conn->prepare($query);
        
        $this->nom = htmlspecialchars(strip_tags($this->nom));
        $this->email = htmlspecialchars(strip_tags($this->email));
        $this->telephone = htmlspecialchars(strip_tags($this->telephone));
        $this->mot_de_passe = password_hash($this->mot_de_passe, PASSWORD_BCRYPT);
        
        $roles_valides = ['admin', 'gestionnaire', 'client'];
        $this->role = $this->role ? htmlspecialchars(strip_tags($this->role)) : 'client';
        if (!in_array($this->role, $roles_valides)) {
            $this->role = 'client';
        }
        
        $stmt->bindParam(":nom", $this->nom);
        $stmt->bindParam(":email", $this->email);
        $stmt->bindParam(":telephone", $this->telephone);
        $stmt->bindParam(":mot_de_passe", $this->mot_de_passe);
        $stmt->bindParam(":role", $this->role);
        
        if($stmt->execute()) {
            return true;
        }
        return false;
    }
    
    public function emailExists() {
        $query = "SELECT id FROM " . $this->table_name . " WHERE email = :email LIMIT 0,1";
        $stmt = $this->conn->prepare($query);
        $this->email = htmlspecialchars(strip_tags($this->email));
        $stmt->bindParam(":email", $this->email);
        $stmt->execute();
        return $stmt->rowCount() > 0;
    }
}
?>
