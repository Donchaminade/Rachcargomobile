<?php
// Global CORS setup
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Methods: GET, POST, PUT, DELETE, OPTIONS");
header("Access-Control-Allow-Headers: Content-Type, Authorization, X-Requested-With");

// Handle preflight requests
if ($_SERVER['REQUEST_METHOD'] == 'OPTIONS') {
    http_response_code(200);
    exit();
}

require_once 'utils/Response.php';
require_once 'config/database.php';

$uri = parse_url($_SERVER['REQUEST_URI'], PHP_URL_PATH);
$uri = str_replace('/backend', '', $uri);
$method = $_SERVER['REQUEST_METHOD'];

if (strpos($uri, '/api/auth') === 0) {
    require_once 'controllers/AuthController.php';
    $controller = new AuthController();
    $controller->handleRequest($method, $uri);
} elseif (strpos($uri, '/api/admin') === 0) {
    require_once 'controllers/AdminController.php';
    $controller = new AdminController();
    $controller->handleRequest($method, $uri);
} elseif (strpos($uri, '/api/colis') === 0) {
    require_once 'controllers/ColisController.php';
    $controller = new ColisController();
    $controller->handleRequest($method, $uri);
} else {
    Response::json(404, false, "Endpoint introuvable.");
}
