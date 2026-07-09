<?php
require_once __DIR__ . '/../config/database.php';
require_once __DIR__ . '/../helpers/cors.php';
require_once __DIR__ . '/../helpers/response.php';

applyCors();

if ($_SERVER['REQUEST_METHOD'] !== 'GET') {
    jsonError('Metode tidak diizinkan.', 405);
}

$userId = $_GET['user_id'] ?? '';
if ($userId === '') {
    jsonError('Parameter user_id wajib diisi.');
}

$pdo = getDbConnection();
$stmt = $pdo->prepare(
    'SELECT n.id, n.title, n.message, n.is_read, n.created_at, t.ticket_code
     FROM notifications n
     LEFT JOIN tickets t ON t.id = n.ticket_id
     WHERE n.user_id = :user_id
     ORDER BY n.created_at DESC
     LIMIT 50'
);
$stmt->execute(['user_id' => $userId]);

$result = array_map(function ($row) {
    return [
        'id' => $row['id'],
        'title' => $row['title'],
        'message' => $row['message'],
        'ticketId' => $row['ticket_code'],
        'createdAt' => toIso($row['created_at']),
        'isRead' => (bool) $row['is_read'],
    ];
}, $stmt->fetchAll());

jsonResponse($result);
