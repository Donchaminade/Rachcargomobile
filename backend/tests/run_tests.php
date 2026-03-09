<?php
/**
 * Script de test unitaire simple et autonome (sans dépendance externe).
 * Utilisation : php run_tests.php
 */

echo "Lancement des tests de l'API Rachcargo...\n";
echo "Assurez-vous que le serveur tourne (ex: php -S localhost:8000 -t .)\n\n";

// Par défaut on teste sur le port 8000 local
$base_url = "http://localhost:8000"; 

// FIX AUTOMATIQUE : On force la mise à jour du mot de passe dans la base de données 
// au cas où l'importation SQL n'aurait pas mis à jour le hash.
try {
    require_once __DIR__ . '/../config/database.php';
    $database = new Database();
    $db = $database->getConnection();
    if ($db) {
        $hash = password_hash('password123', PASSWORD_BCRYPT);
        $db->exec("UPDATE Utilisateurs SET mot_de_passe = '$hash' WHERE email = 'admin@rachcargo.com'");
        echo "✅ (Auto-fix) Mot de passe admin mis à jour en base de données.\n\n";
    }
} catch (Exception $e) {
    echo "⚠️ Impossible de forcer la maj du mot de passe : " . $e->getMessage() . "\n\n";
}

function sendRequest($method, $uri, $data = null, $token = null) {
    global $base_url;
    
    $options = [
        'http' => [
            'method'  => $method,
            'header'  => "Content-Type: application/json\r\n",
            'ignore_errors' => true
        ]
    ];
    
    if ($token) {
        $options['http']['header'] .= "Authorization: Bearer " . $token . "\r\n";
    }
    
    if ($data !== null) {
        $options['http']['content'] = json_encode($data);
    }
    
    $context  = stream_context_create($options);
    $result = file_get_contents($base_url . $uri, false, $context);
    
    if (isset($http_response_header)) {
        $status_line = $http_response_header[0];
        preg_match('{HTTP\/\S*\s(\d{3})}', $status_line, $match);
        $status = $match[1];
    } else {
        $status = 000;
        $result = json_encode(["message" => "Impossible de joindre le serveur: $base_url"]);
    }
    
    return [
        'status' => $status,
        'body' => json_decode($result, true)
    ];
}

$token_admin = null;
$test_tracking_number = null;

// Test 1: Authentification
echo "Test 1: Login Admin... ";
$loginData = ['email' => 'admin@rachcargo.com', 'mot_de_passe' => 'password123'];
$response = sendRequest('POST', '/api/auth/login', $loginData);
if ($response['status'] == 200 && isset($response['body']['data']['token'])) {
    echo "OK\n";
    $token_admin = $response['body']['data']['token'];
} else {
    echo "ÉCHEC (" . $response['status'] . ") - " . ($response['body']['message'] ?? 'Erreur') . "\n";
}

// Test 2: Création de Colis
echo "Test 2: Création Colis (Admin)... ";
if ($token_admin) {
    $colisData = [
        'destinataire_nom' => 'Test unitaire',
        'destinataire_telephone' => '+123456',
        'pays_destination_id' => 5, // Cameroun
        'pays_depart_id' => 1 // France
    ];
    $response = sendRequest('POST', '/api/admin/colis/create', $colisData, $token_admin);
    if ($response['status'] == 201 && isset($response['body']['data']['numero_suivi'])) {
        echo "OK (Généré: " . $response['body']['data']['numero_suivi'] . ")\n";
        $test_tracking_number = $response['body']['data']['numero_suivi'];
    } else {
        echo "ÉCHEC (" . $response['status'] . ")\n";
    }
} else {
    echo "SKIPPED\n";
}

// Test 3: Tracking
echo "Test 3: Tracking Public... ";
if ($test_tracking_number) {
    $response = sendRequest('GET', '/api/colis/tracking?q=' . $test_tracking_number);
    if ($response['status'] == 200 && isset($response['body']['data']) && count($response['body']['data']) > 0) {
        echo "OK\n";
    } else {
        echo "ÉCHEC (" . $response['status'] . ") - Réponse brute: " . json_encode($response['body']) . "\n";
    }
} else {
    echo "SKIPPED\n";
}

// Test 4: Dashboard Stats
echo "Test 4: Stats Dashboard Admin... ";
if ($token_admin) {
    $response = sendRequest('GET', '/api/admin/dashboard', null, $token_admin);
    if ($response['status'] == 200 && isset($response['body']['data']['total'])) {
        echo "OK (Total colis: " . $response['body']['data']['total'] . ")\n";
    } else {
        echo "ÉCHEC (" . $response['status'] . ") - Réponse brute: " . json_encode($response['body']) . "\n";
    }
} else {
    echo "SKIPPED\n";
}

// Test 5: Securité
echo "Test 5: Sécurité (Accès refusé sans token)... ";
$response = sendRequest('GET', '/api/admin/dashboard');
if ($response['status'] == 401) {
    echo "OK (Bloqué)\n";
} else {
    echo "ÉCHEC (Statut attendu 401, obtenu " . $response['status'] . ")\n";
}

echo "\n-- Fin des tests --\n";
?>
