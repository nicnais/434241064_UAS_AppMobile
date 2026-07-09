<?php
require_once __DIR__ . '/../../config/database.php';
require_once __DIR__ . '/../../helpers/cors.php';
require_once __DIR__ . '/../../helpers/response.php';
require_once __DIR__ . '/../../helpers/mappers.php';

applyCors();

if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    jsonError('Metode tidak diizinkan.', 405);
}

$body = readJsonBody();
$identity = strtolower(trim($body['identity'] ?? ''));
$password = $body['password'] ?? '';

if ($identity === '' || $password === '') {
    jsonError('Username/email dan password wajib diisi.');
}

$pdo = getDbConnection();
$stmt = $pdo->prepare(
    'SELECT * FROM app_users WHERE LOWER(username) = :identity1 OR LOWER(email) = :identity2 LIMIT 1'
);
$stmt->execute(['identity1' => $identity, 'identity2' => $identity]);
$row = $stmt->fetch();

if (!$row || !password_verify($password, $row['password_hash'])) {
    jsonError('Username/email atau password salah.', 401);
}

if (!$row['is_active']) {
    jsonError('Akun dinonaktifkan oleh admin.', 403);
}

$pdo->prepare('UPDATE app_users SET last_login_at = NOW() WHERE id = :id')
    ->execute(['id' => $row['id']]);

jsonResponse([
    'user' => mapUserRow($row),
    'token' => bin2hex(random_bytes(24)),
]);
