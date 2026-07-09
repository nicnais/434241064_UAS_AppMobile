<?php
/**
 * Konversi antara nama kolom snake_case (MySQL) dan
 * nama field camelCase yang dipakai model Flutter.
 */

function mapUserRow(array $row): array
{
    return [
        'id' => $row['id'],
        'name' => $row['name'],
        'username' => $row['username'],
        'email' => $row['email'],
        'role' => $row['role'],
        'isActive' => (bool) $row['is_active'],
    ];
}

function mapTicketStatusToDb(string $status): string
{
    return $status === 'inProgress' ? 'in_progress' : $status;
}

function mapTicketStatusFromDb(string $status): string
{
    return $status === 'in_progress' ? 'inProgress' : $status;
}
