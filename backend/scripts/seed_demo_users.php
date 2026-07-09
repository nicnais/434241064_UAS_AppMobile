<?php
/**
 * Jalankan file ini SEKALI lewat browser atau CLI setelah import
 * database/e_ticketing_helpdesk_mysql.sql, karena password_hash bawaan
 * di file .sql hanya placeholder (bukan hash bcrypt yang valid).
 *
 * Cara pakai:
 *   - Browser : http://localhost/e_ticketing_helpdesk/backend/scripts/seed_demo_users.php
 *   - CLI     : php backend/scripts/seed_demo_users.php
 *
 * Setelah dijalankan, semua akun demo (admin/helpdesk/support/user) akan
 * bisa login dengan password: password
 */

require_once __DIR__ . '/../config/database.php';

header('Content-Type: text/plain; charset=utf-8');

$pdo = getDbConnection();
$hash = password_hash('password', PASSWORD_BCRYPT);

$stmt = $pdo->prepare(
    "UPDATE app_users SET password_hash = :hash
     WHERE username IN ('admin', 'helpdesk', 'support', 'user')"
);
$stmt->execute(['hash' => $hash]);

echo "Berhasil! {$stmt->rowCount()} akun demo diperbarui.\n";
echo "Semua akun demo sekarang bisa login dengan password: password\n";
