<?php
/**
 * Mengizinkan request lintas origin (dibutuhkan untuk Flutter web/desktop,
 * dan tidak masalah untuk mobile) serta menangani preflight OPTIONS.
 */
function applyCors(): void
{
    header('Access-Control-Allow-Origin: *');
    header('Access-Control-Allow-Methods: GET, POST, PUT, DELETE, OPTIONS');
    header('Access-Control-Allow-Headers: Content-Type, Authorization');
    header('Content-Type: application/json; charset=utf-8');

    if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') {
        http_response_code(204);
        exit;
    }
}
