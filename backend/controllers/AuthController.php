<?php
require_once 'models/Utilisateur.php';
require_once 'utils/JwtHelper.php';

class AuthController {
    private $db;
    private $utilisateur;

    public function __construct() {
        $database = new Database();
        $this->db = $database->getConnection();
        $this->utilisateur = new Utilisateur($this->db);
    }

    public function handleRequest($method, $uri) {
        if ($method === 'POST') {
            if (strpos($uri, '/api/auth/login') === 0) {
                $this->login();
            } elseif (strpos($uri, '/api/auth/register') === 0) {
                $this->register();
            } else {
                Response::json(404, false, "Endpoint introuvable.");
            }
        } else {
            Response::json(405, false, "Méthode non autorisée.");
        }
    }

    private function login() {
        $data = json_decode(file_get_contents("php://input"));
        
        if(!empty($data->email) && !empty($data->mot_de_passe)) {
            $this->utilisateur->email = $data->email;
            $this->utilisateur->mot_de_passe = $data->mot_de_passe;
            
            if($this->utilisateur->login()) {
                $payload = array(
                    "iss" => "rachcargo.com",
                    "iat" => time(),
                    "exp" => time() + (60 * 60 * 24 * 7), // Exp in 7 days
                    "data" => array(
                        "id" => $this->utilisateur->id,
                        "nom" => $this->utilisateur->nom,
                        "email" => $this->utilisateur->email,
                        "role" => $this->utilisateur->role
                    )
                );
                $jwt = JwtHelper::encode($payload);
                Response::json(200, true, "Connexion réussie.", [
                    "token" => $jwt,
                    "utilisateur" => $payload['data']
                ]);
            } else {
                Response::json(401, false, "Email ou mot de passe incorrect.");
            }
        } else {
            Response::json(400, false, "Données incomplètes. Email et mot de passe requis.");
        }
    }

    private function register() {
         $data = json_decode(file_get_contents("php://input"));
         
         // Only admin can create managers/admins through another endpoint, here we force client or allow if no JWT is passed currently. Actually, a public register should always enforce "client" role. We'll enforce it here explicitly.
         if(!empty($data->nom) && !empty($data->email) && !empty($data->mot_de_passe)) {
             $this->utilisateur->nom = $data->nom;
             $this->utilisateur->email = $data->email;
             $this->utilisateur->telephone = isset($data->telephone) ? $data->telephone : null;
             $this->utilisateur->mot_de_passe = $data->mot_de_passe;
             $this->utilisateur->role = 'client'; // Force to client for open registration
             
             if($this->utilisateur->emailExists()) {
                 Response::json(400, false, "Cet email est déjà utilisé.");
             }
             
             if($this->utilisateur->create()) {
                 Response::json(201, true, "Compte créé avec succès.");
             } else {
                 Response::json(503, false, "Erreur serveur. Impossible de créer le compte.");
             }
         } else {
             Response::json(400, false, "Données incomplètes. Nom, email et mot de passe requis.");
         }
    }
}
?>
