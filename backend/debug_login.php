<?php
// ============================================================
// Script de diagnostic rapide — accès : http://192.168.213.118:8000/debug_login.php
// SUPPRIMER CE FICHIER APRÈS UTILISATION !
// ============================================================
header("Content-Type: application/json; charset=utf-8");
require_once __DIR__ . '/config/database.php';

$database = new Database();
$db = $database->getConnection();

// 1. Liste des utilisateurs en DB
$stmt = $db->query("SELECT id, nom, email, role, LEFT(mot_de_passe, 10) as hash_debut FROM Utilisateurs LIMIT 10");
$users = $stmt->fetchAll(PDO::FETCH_ASSOC);

// 2. Test du hash
$test_password = 'password123';
$expected_hash = '$2y$10$QjSH496pcT5CEjzjD/qAcOuCHtZzx.nONqWq3cMczZqB/h4/bI.3a';
$hash_ok = password_verify($test_password, $expected_hash);

// 3. Test login direct admin
$stmt2 = $db->prepare("SELECT id, nom, mot_de_passe, role FROM Utilisateurs WHERE email = :email");
$stmt2->bindValue(':email', 'admin@rachcargo.com');
$stmt2->execute();
$admin = $stmt2->fetch(PDO::FETCH_ASSOC);

$login_ok = false;
if ($admin) {
    $login_ok = password_verify($test_password, $admin['mot_de_passe']);
}

echo json_encode([
    'utilisateurs_en_db' => $users,
    'hash_test_password123_valide' => $hash_ok,
    'admin_trouve' => $admin ? true : false,
    'admin_login_ok' => $login_ok,
    'admin_role' => $admin ? $admin['role'] : 'N/A',
], JSON_UNESCAPED_UNICODE | JSON_PRETTY_PRINT);
?>
