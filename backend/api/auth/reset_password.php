<?php
require_once __DIR__ . '/../../config/database.php';
require_once __DIR__ . '/../../helpers/cors.php';
require_once __DIR__ . '/../../helpers/response.php';

applyCors();

if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    jsonError('Metode tidak diizinkan.', 405);
}

$body = readJsonBody();
$email = trim($body['email'] ?? '');

if ($email === '') {
    jsonError('Email wajib diisi.');
}

$pdo = getDbConnection();
$stmt = $pdo->prepare('SELECT id FROM app_users WHERE email = :email');
$stmt->execute(['email' => $email]);

if (!$stmt->fetch()) {
    jsonError('Email tidak ditemukan.', 404);
}

// Catatan: untuk kebutuhan produksi, kirim email berisi link/kode reset
// (mis. lewat PHPMailer) dan simpan token reset di tabel terpisah.
// Untuk kebutuhan tugas/demo, endpoint ini hanya memvalidasi keberadaan email.
jsonResponse(['success' => true]);
