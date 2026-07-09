<?php
/**
 * Konfigurasi koneksi ke database MySQL menggunakan PDO.
 *
 * Sesuaikan kredensial berikut dengan environment Anda (XAMPP/Laragon).
 * Bisa juga di-override lewat environment variable: DB_HOST, DB_PORT,
 * DB_NAME, DB_USER, DB_PASSWORD.
 */

function getDbConnection(): PDO
{
    $host = getenv('DB_HOST') ?: '127.0.0.1';
    $port = getenv('DB_PORT') ?: '3306';
    $dbName = getenv('DB_NAME') ?: 'e_ticketing_helpdesk';
    $user = getenv('DB_USER') ?: 'root';
    $password = getenv('DB_PASSWORD') ?: '';

    $dsn = "mysql:host={$host};port={$port};dbname={$dbName};charset=utf8mb4";

    try {
        return new PDO($dsn, $user, $password, [
            PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION,
            PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,
            PDO::ATTR_EMULATE_PREPARES => false,
        ]);
    } catch (PDOException $e) {
        http_response_code(500);
        header('Content-Type: application/json; charset=utf-8');
        echo json_encode([
            'error' => 'Koneksi database gagal: ' . $e->getMessage(),
        ]);
        exit;
    }
}
