<?php
require_once 'models/Colis.php';
require_once 'utils/JwtHelper.php';

class ColisController {
    private $db;
    private $colis;

    public function __construct() {
        $database = new Database();
        $this->db = $database->getConnection();
        $this->colis = new Colis($this->db);
    }

    public function handleRequest($method, $uri) {
        if ($method === 'GET' && strpos($uri, '/api/colis/tracking') === 0) {
            $this->trackColis();
        } else {
            Response::json(404, false, "Endpoint introuvable.");
        }
    }

    private function trackColis() {
        if (!isset($_GET['q']) || empty(trim($_GET['q']))) {
            Response::json(400, false, "Paramètre de recherche 'q' manquant (numéro suivi, email ou tél).");
        }
        
        $query_str = trim($_GET['q']);
        $results = $this->colis->getTrackingInfo($query_str);
        
        if (count($results) > 0) {
            Response::json(200, true, "Colis trouvé(s).", $results);
        } else {
            Response::json(404, false, "Aucun colis trouvé avec ces informations.");
        }
    }
}
?>
