<?php
require_once __DIR__ . '/../config/database.php';
require_once __DIR__ . '/../helpers/cors.php';
require_once __DIR__ . '/../helpers/response.php';
require_once __DIR__ . '/../helpers/mappers.php';

applyCors();
$pdo = getDbConnection();
$method = $_SERVER['REQUEST_METHOD'];

if ($method === 'GET') {
    $rows = $pdo->query('SELECT * FROM app_users ORDER BY created_at ASC')->fetchAll();
    jsonResponse(array_map('mapUserRow', $rows));
}

if ($method === 'PUT') {
    $body = readJsonBody();
    $id = $body['id'] ?? '';
    if ($id === '') {
        jsonError('id wajib diisi.');
    }

    $stmt = $pdo->prepare(
        'UPDATE app_users SET
            name = :name,
            username = :username,
            email = :email,
            role = :role,
            is_active = :is_active
         WHERE id = :id'
    );
    $stmt->execute([
        'name' => $body['name'] ?? '',
        'username' => strtolower($body['username'] ?? ''),
        'email' => $body['email'] ?? '',
        'role' => $body['role'] ?? 'user',
        'is_active' => !empty($body['isActive']) ? 1 : 0,
        'id' => $id,
    ]);

    $stmt = $pdo->prepare('SELECT * FROM app_users WHERE id = :id');
    $stmt->execute(['id' => $id]);
    $row = $stmt->fetch();

    if (!$row) {
        jsonError('Pengguna tidak ditemukan.', 404);
    }

    jsonResponse(mapUserRow($row));
}

jsonError('Metode tidak diizinkan.', 405);
