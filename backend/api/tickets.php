<?php
require_once __DIR__ . '/../config/database.php';
require_once __DIR__ . '/../helpers/cors.php';
require_once __DIR__ . '/../helpers/response.php';
require_once __DIR__ . '/../helpers/mappers.php';
require_once __DIR__ . '/../helpers/ticket_repository.php';

applyCors();
$pdo = getDbConnection();
$method = $_SERVER['REQUEST_METHOD'];

if ($method === 'GET') {
    jsonResponse(fetchAllTickets($pdo));
}

if ($method === 'POST') {
    $body = readJsonBody();
    if (empty($body['id']) || empty($body['requesterId'])) {
        jsonError('Field id dan requesterId wajib diisi.');
    }
    createTicket($pdo, $body);
    jsonResponse(fetchTicketByCode($pdo, $body['id']), 201);
}

if ($method === 'PUT') {
    $body = readJsonBody();
    if (empty($body['id'])) {
        jsonError('Field id wajib diisi.');
    }
    updateTicket($pdo, $body);
    jsonResponse(fetchTicketByCode($pdo, $body['id']));
}

jsonError('Metode tidak diizinkan.', 405);
