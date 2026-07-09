<?php
require_once __DIR__ . '/../../config/database.php';
require_once __DIR__ . '/../../helpers/cors.php';
require_once __DIR__ . '/../../helpers/response.php';

applyCors();

if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    jsonError('Metode tidak diizinkan.', 405);
}

$body = readJsonBody();
$name = trim($body['name'] ?? '');
$username = strtolower(trim($body['username'] ?? ''));
$email = trim($body['email'] ?? '');
$password = $body['password'] ?? '';

if ($name === '' || $username === '' || $email === '' || $password === '') {
    jsonError('Semua field wajib diisi.');
}
if (strlen($username) < 3) {
    jsonError('Username minimal 3 karakter.');
}

$pdo = getDbConnection();

$check = $pdo->prepare(
    'SELECT id FROM app_users WHERE username = :username OR email = :email'
);
$check->execute(['username' => $username, 'email' => $email]);
if ($check->fetch()) {
    jsonError('Username atau email sudah digunakan.', 409);
}

$id = generateUuid();
$hash = password_hash($password, PASSWORD_BCRYPT);

$stmt = $pdo->prepare(
    'INSERT INTO app_users (id, name, username, email, password_hash, role)
     VALUES (:id, :name, :username, :email, :hash, "user")'
);
$stmt->execute([
    'id' => $id,
    'name' => $name,
    'username' => $username,
    'email' => $email,
    'hash' => $hash,
]);

jsonResponse([
    'user' => [
        'id' => $id,
        'name' => $name,
        'username' => $username,
        'email' => $email,
        'role' => 'user',
        'isActive' => true,
    ],
    'token' => bin2hex(random_bytes(24)),
], 201);
