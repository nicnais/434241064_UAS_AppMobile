<?php
/**
 * Kumpulan fungsi untuk mengambil & menyimpan data tiket beserta relasinya
 * (komentar, histori, lampiran) dari/ke MySQL.
 *
 * Catatan penting soal ID:
 * - Model Flutter `Ticket.id` merepresentasikan kode tiket yang dibaca
 *   manusia, misalnya "TCK-2005" (lihat lib/core/app_controller.dart).
 * - Tabel `tickets` di MySQL punya dua kolom: `id` (UUID, primary key,
 *   dipakai untuk relasi/FK) dan `ticket_code` (VARCHAR unik).
 * - Endpoint ini selalu mengirim/menerima `ticket_code` sebagai field "id"
 *   di JSON, sehingga model Flutter tidak perlu diubah sama sekali.
 */

function fetchAllTickets(PDO $pdo): array
{
    $rows = $pdo->query(
        'SELECT t.*, req.name AS requester_name, asg.name AS assignee_name
         FROM tickets t
         JOIN app_users req ON req.id = t.requester_id
         LEFT JOIN app_users asg ON asg.id = t.assigned_to_id
         ORDER BY t.updated_at DESC'
    )->fetchAll();

    return array_map(fn($row) => hydrateTicket($pdo, $row), $rows);
}

function fetchTicketByCode(PDO $pdo, string $ticketCode): ?array
{
    $stmt = $pdo->prepare(
        'SELECT t.*, req.name AS requester_name, asg.name AS assignee_name
         FROM tickets t
         JOIN app_users req ON req.id = t.requester_id
         LEFT JOIN app_users asg ON asg.id = t.assigned_to_id
         WHERE t.ticket_code = :code'
    );
    $stmt->execute(['code' => $ticketCode]);
    $row = $stmt->fetch();
    return $row ? hydrateTicket($pdo, $row) : null;
}

function hydrateTicket(PDO $pdo, array $row): array
{
    $ticketId = $row['id'];

    $attachmentsStmt = $pdo->prepare(
        'SELECT file_name FROM ticket_attachments
         WHERE ticket_id = :id ORDER BY created_at ASC'
    );
    $attachmentsStmt->execute(['id' => $ticketId]);
    $attachmentNames = array_column($attachmentsStmt->fetchAll(), 'file_name');

    $commentsStmt = $pdo->prepare(
        'SELECT c.id, c.author_id, u.name AS author_name, c.message, c.created_at
         FROM ticket_comments c
         JOIN app_users u ON u.id = c.author_id
         WHERE c.ticket_id = :id
         ORDER BY c.created_at ASC'
    );
    $commentsStmt->execute(['id' => $ticketId]);
    $comments = array_map(function ($c) {
        return [
            'id' => $c['id'],
            'authorId' => $c['author_id'],
            'authorName' => $c['author_name'],
            'message' => $c['message'],
            'createdAt' => toIso($c['created_at']),
        ];
    }, $commentsStmt->fetchAll());

    $historyStmt = $pdo->prepare(
        'SELECT h.id, h.actor_id, u.name AS actor_name, h.title, h.description, h.created_at
         FROM ticket_histories h
         LEFT JOIN app_users u ON u.id = h.actor_id
         WHERE h.ticket_id = :id
         ORDER BY h.created_at ASC'
    );
    $historyStmt->execute(['id' => $ticketId]);
    $history = array_map(function ($h) {
        return [
            'id' => $h['id'],
            'title' => $h['title'],
            'description' => $h['description'],
            'actorId' => $h['actor_id'] ?? '',
            'actorName' => $h['actor_name'] ?? 'Sistem',
            'createdAt' => toIso($h['created_at']),
        ];
    }, $historyStmt->fetchAll());

    return [
        'id' => $row['ticket_code'],
        'title' => $row['title'],
        'description' => $row['description'],
        'category' => $row['category'],
        'priority' => $row['priority'],
        'status' => mapTicketStatusFromDb($row['status']),
        'requesterId' => $row['requester_id'],
        'requesterName' => $row['requester_name'],
        'assignedToId' => $row['assigned_to_id'],
        'assignedToName' => $row['assignee_name'],
        'attachments' => $attachmentNames,
        'comments' => $comments,
        'history' => $history,
        'isDeleted' => (bool) $row['is_deleted'],
        'createdAt' => toIso($row['created_at']),
        'updatedAt' => toIso($row['updated_at']),
    ];
}

function createTicket(PDO $pdo, array $body): void
{
    $uuid = generateUuid();

    $stmt = $pdo->prepare(
        'INSERT INTO tickets (
            id, ticket_code, title, description, category, priority,
            status, requester_id, assigned_to_id, is_deleted, created_at, updated_at
         ) VALUES (
            :id, :code, :title, :description, :category, :priority,
            :status, :requester_id, :assigned_to_id, 0, :created_at, :updated_at
         )'
    );
    $stmt->execute([
        'id' => $uuid,
        'code' => $body['id'],
        'title' => $body['title'] ?? '',
        'description' => $body['description'] ?? '',
        'category' => $body['category'] ?? 'service',
        'priority' => $body['priority'] ?? 'medium',
        'status' => mapTicketStatusToDb($body['status'] ?? 'open'),
        'requester_id' => $body['requesterId'],
        'assigned_to_id' => $body['assignedToId'] ?? null,
        'created_at' => $body['createdAt'] ?? date('Y-m-d H:i:s'),
        'updated_at' => $body['updatedAt'] ?? date('Y-m-d H:i:s'),
    ]);

    foreach (($body['history'] ?? []) as $h) {
        insertHistory($pdo, $uuid, $h);
    }
    foreach (($body['attachments'] ?? []) as $fileName) {
        insertAttachment($pdo, $uuid, $body['requesterId'], $fileName);
    }
}

function updateTicket(PDO $pdo, array $body): void
{
    $existing = $pdo->prepare('SELECT id FROM tickets WHERE ticket_code = :code');
    $existing->execute(['code' => $body['id']]);
    $row = $existing->fetch();
    if (!$row) {
        jsonError('Tiket tidak ditemukan.', 404);
    }
    $ticketId = $row['id'];

    $status = mapTicketStatusToDb($body['status'] ?? 'open');
    $updatedAt = $body['updatedAt'] ?? date('Y-m-d H:i:s');
    $closedAt = $status === 'closed' ? $updatedAt : null;

    $stmt = $pdo->prepare(
        'UPDATE tickets SET
            title = :title,
            description = :description,
            category = :category,
            priority = :priority,
            status = :status,
            assigned_to_id = :assigned_to_id,
            is_deleted = :is_deleted,
            closed_at = :closed_at,
            updated_at = :updated_at
         WHERE id = :id'
    );
    $stmt->execute([
        'title' => $body['title'] ?? '',
        'description' => $body['description'] ?? '',
        'category' => $body['category'] ?? 'service',
        'priority' => $body['priority'] ?? 'medium',
        'status' => $status,
        'assigned_to_id' => $body['assignedToId'] ?? null,
        'is_deleted' => !empty($body['isDeleted']) ? 1 : 0,
        'closed_at' => $closedAt,
        'updated_at' => $updatedAt,
        'id' => $ticketId,
    ]);

    // Komentar & histori bersifat append-only: baris dengan id yang sudah
    // ada di DB dilewati, hanya baris baru dari client yang di-insert.
    foreach (($body['comments'] ?? []) as $c) {
        if (!rowExists($pdo, 'ticket_comments', $c['id'])) {
            insertComment($pdo, $ticketId, $c);
        }
    }
    foreach (($body['history'] ?? []) as $h) {
        if (!rowExists($pdo, 'ticket_histories', $h['id'])) {
            insertHistory($pdo, $ticketId, $h);
        }
    }
}

function rowExists(PDO $pdo, string $table, string $id): bool
{
    $stmt = $pdo->prepare("SELECT id FROM {$table} WHERE id = :id");
    $stmt->execute(['id' => $id]);
    return (bool) $stmt->fetch();
}

function insertComment(PDO $pdo, string $ticketId, array $c): void
{
    $stmt = $pdo->prepare(
        'INSERT INTO ticket_comments (id, ticket_id, author_id, message, created_at)
         VALUES (:id, :ticket_id, :author_id, :message, :created_at)'
    );
    $stmt->execute([
        'id' => $c['id'],
        'ticket_id' => $ticketId,
        'author_id' => $c['authorId'],
        'message' => $c['message'],
        'created_at' => $c['createdAt'] ?? date('Y-m-d H:i:s'),
    ]);
}

function insertHistory(PDO $pdo, string $ticketId, array $h): void
{
    $stmt = $pdo->prepare(
        'INSERT INTO ticket_histories (id, ticket_id, actor_id, title, description, created_at)
         VALUES (:id, :ticket_id, :actor_id, :title, :description, :created_at)'
    );
    $stmt->execute([
        'id' => $h['id'],
        'ticket_id' => $ticketId,
        'actor_id' => $h['actorId'] ?? null,
        'title' => $h['title'],
        'description' => $h['description'],
        'created_at' => $h['createdAt'] ?? date('Y-m-d H:i:s'),
    ]);
}

function insertAttachment(PDO $pdo, string $ticketId, string $uploaderId, string $fileName): void
{
    $stmt = $pdo->prepare(
        'INSERT INTO ticket_attachments (id, ticket_id, uploaded_by, file_name, file_url)
         VALUES (:id, :ticket_id, :uploaded_by, :file_name, :file_url)'
    );
    $stmt->execute([
        'id' => generateUuid(),
        'ticket_id' => $ticketId,
        'uploaded_by' => $uploaderId,
        'file_name' => $fileName,
        'file_url' => '/uploads/tickets/' . $ticketId . '/' . $fileName,
    ]);
}
