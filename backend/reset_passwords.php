<?php
// ============================================================
// Script de reset des mots de passe de test
// Accès : http://192.168.213.118:8000/reset_passwords.php
// SUPPRIMER CE FICHIER APRÈS UTILISATION !
// ============================================================
header("Content-Type: application/json; charset=utf-8");
require_once __DIR__ . '/config/database.php';

$database = new Database();
$db = $database->getConnection();

// Nouveau hash pour 'password123'
$nouveau_hash = password_hash('password123', PASSWORD_BCRYPT);

// Mise à jour de tous les comptes de test
$comptes = [
    'admin@rachcargo.com',
    'manager@rachcargo.com',
    'client@test.com',
];

$resultats = [];
foreach ($comptes as $email) {
    $stmt = $db->prepare("UPDATE Utilisateurs SET mot_de_passe = :hash WHERE email = :email");
    $stmt->bindParam(':hash', $nouveau_hash);
    $stmt->bindParam(':email', $email);
    $ok = $stmt->execute();
    $resultats[$email] = $ok && $stmt->rowCount() > 0 ? 'Mis à jour ✅' : 'Non trouvé ❌';
}

// Vérification finale
$stmt2 = $db->query("SELECT nom, email, role FROM Utilisateurs");
$users = $stmt2->fetchAll(PDO::FETCH_ASSOC);

echo json_encode([
    'nouveau_hash_genere' => $nouveau_hash,
    'mises_a_jour' => $resultats,
    'utilisateurs_en_db' => $users,
    'message' => 'Connectez-vous avec : admin@rachcargo.com / password123',
], JSON_UNESCAPED_UNICODE | JSON_PRETTY_PRINT);
?>
