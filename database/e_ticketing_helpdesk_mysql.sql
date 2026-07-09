-- ============================================================
-- E-Ticketing Helpdesk Mobile Apps
-- Database schema MySQL 8+
-- Versi sesuai SRS Mobile Apps 2.0.0
-- Cocok untuk XAMPP/Laragon/phpMyAdmin/MySQL Workbench
-- ============================================================

CREATE DATABASE IF NOT EXISTS e_ticketing_helpdesk
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE e_ticketing_helpdesk;

SET FOREIGN_KEY_CHECKS = 0;

DROP TABLE IF EXISTS user_sessions;
DROP TABLE IF EXISTS notifications;
DROP TABLE IF EXISTS ticket_histories;
DROP TABLE IF EXISTS ticket_comments;
DROP TABLE IF EXISTS ticket_attachments;
DROP TABLE IF EXISTS tickets;
DROP TABLE IF EXISTS app_users;

SET FOREIGN_KEY_CHECKS = 1;

-- ============================================================
-- USERS
-- ============================================================

CREATE TABLE app_users (
  id CHAR(36) PRIMARY KEY,
  name VARCHAR(120) NOT NULL,
  username VARCHAR(80) NOT NULL UNIQUE,
  email VARCHAR(140) NOT NULL UNIQUE,
  password_hash VARCHAR(255) NOT NULL,
  role ENUM('admin', 'helpdesk', 'user') NOT NULL DEFAULT 'user',
  is_active BOOLEAN NOT NULL DEFAULT TRUE,
  last_login_at DATETIME NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,

  CONSTRAINT chk_app_users_username_length CHECK (CHAR_LENGTH(username) >= 3),
  CONSTRAINT chk_app_users_email_format CHECK (email LIKE '%@%')
);

CREATE INDEX idx_app_users_role ON app_users(role);
CREATE INDEX idx_app_users_is_active ON app_users(is_active);

-- ============================================================
-- TICKETS
-- ============================================================

CREATE TABLE tickets (
  id CHAR(36) PRIMARY KEY,
  ticket_code VARCHAR(24) NOT NULL UNIQUE,
  title VARCHAR(160) NOT NULL,
  description TEXT NOT NULL,
  category ENUM('hardware', 'software', 'network', 'account', 'service') NOT NULL,
  priority ENUM('low', 'medium', 'high', 'critical') NOT NULL DEFAULT 'medium',
  status ENUM('open', 'assigned', 'in_progress', 'closed') NOT NULL DEFAULT 'open',
  requester_id CHAR(36) NOT NULL,
  assigned_to_id CHAR(36) NULL,
  is_deleted BOOLEAN NOT NULL DEFAULT FALSE,
  closed_at DATETIME NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,

  CONSTRAINT fk_tickets_requester
    FOREIGN KEY (requester_id) REFERENCES app_users(id)
    ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT fk_tickets_assignee
    FOREIGN KEY (assigned_to_id) REFERENCES app_users(id)
    ON UPDATE CASCADE ON DELETE SET NULL,
  CONSTRAINT chk_tickets_title_length CHECK (CHAR_LENGTH(title) >= 5),
  CONSTRAINT chk_tickets_description_length CHECK (CHAR_LENGTH(description) >= 10),
  CONSTRAINT chk_tickets_closed_status CHECK (
    (status = 'closed' AND closed_at IS NOT NULL)
    OR (status <> 'closed')
  )
);

CREATE INDEX idx_tickets_status ON tickets(status);
CREATE INDEX idx_tickets_priority ON tickets(priority);
CREATE INDEX idx_tickets_requester_id ON tickets(requester_id);
CREATE INDEX idx_tickets_assigned_to_id ON tickets(assigned_to_id);
CREATE INDEX idx_tickets_is_deleted ON tickets(is_deleted);
CREATE INDEX idx_tickets_created_at ON tickets(created_at);

-- ============================================================
-- TICKET ATTACHMENTS
-- ============================================================

CREATE TABLE ticket_attachments (
  id CHAR(36) PRIMARY KEY,
  ticket_id CHAR(36) NOT NULL,
  uploaded_by CHAR(36) NOT NULL,
  file_name VARCHAR(180) NOT NULL,
  file_url TEXT NOT NULL,
  mime_type VARCHAR(100) NULL,
  file_size_bytes BIGINT NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,

  CONSTRAINT fk_ticket_attachments_ticket
    FOREIGN KEY (ticket_id) REFERENCES tickets(id)
    ON UPDATE CASCADE ON DELETE CASCADE,
  CONSTRAINT fk_ticket_attachments_uploaded_by
    FOREIGN KEY (uploaded_by) REFERENCES app_users(id)
    ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT chk_ticket_attachments_file_size CHECK (
    file_size_bytes IS NULL OR file_size_bytes >= 0
  )
);

CREATE INDEX idx_ticket_attachments_ticket_id ON ticket_attachments(ticket_id);

-- ============================================================
-- TICKET COMMENTS / REPLY
-- ============================================================

CREATE TABLE ticket_comments (
  id CHAR(36) PRIMARY KEY,
  ticket_id CHAR(36) NOT NULL,
  author_id CHAR(36) NOT NULL,
  message TEXT NOT NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,

  CONSTRAINT fk_ticket_comments_ticket
    FOREIGN KEY (ticket_id) REFERENCES tickets(id)
    ON UPDATE CASCADE ON DELETE CASCADE,
  CONSTRAINT fk_ticket_comments_author
    FOREIGN KEY (author_id) REFERENCES app_users(id)
    ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT chk_ticket_comments_message_length CHECK (CHAR_LENGTH(message) >= 1)
);

CREATE INDEX idx_ticket_comments_ticket_id ON ticket_comments(ticket_id);
CREATE INDEX idx_ticket_comments_author_id ON ticket_comments(author_id);
CREATE INDEX idx_ticket_comments_created_at ON ticket_comments(created_at);

-- ============================================================
-- TICKET HISTORY / TRACKING
-- ============================================================

CREATE TABLE ticket_histories (
  id CHAR(36) PRIMARY KEY,
  ticket_id CHAR(36) NOT NULL,
  actor_id CHAR(36) NULL,
  title VARCHAR(120) NOT NULL,
  description TEXT NOT NULL,
  old_status ENUM('open', 'assigned', 'in_progress', 'closed') NULL,
  new_status ENUM('open', 'assigned', 'in_progress', 'closed') NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,

  CONSTRAINT fk_ticket_histories_ticket
    FOREIGN KEY (ticket_id) REFERENCES tickets(id)
    ON UPDATE CASCADE ON DELETE CASCADE,
  CONSTRAINT fk_ticket_histories_actor
    FOREIGN KEY (actor_id) REFERENCES app_users(id)
    ON UPDATE CASCADE ON DELETE SET NULL
);

CREATE INDEX idx_ticket_histories_ticket_id ON ticket_histories(ticket_id);
CREATE INDEX idx_ticket_histories_actor_id ON ticket_histories(actor_id);
CREATE INDEX idx_ticket_histories_created_at ON ticket_histories(created_at);

-- ============================================================
-- NOTIFICATIONS
-- ============================================================

CREATE TABLE notifications (
  id CHAR(36) PRIMARY KEY,
  user_id CHAR(36) NOT NULL,
  ticket_id CHAR(36) NULL,
  title VARCHAR(140) NOT NULL,
  message TEXT NOT NULL,
  is_read BOOLEAN NOT NULL DEFAULT FALSE,
  read_at DATETIME NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,

  CONSTRAINT fk_notifications_user
    FOREIGN KEY (user_id) REFERENCES app_users(id)
    ON UPDATE CASCADE ON DELETE CASCADE,
  CONSTRAINT fk_notifications_ticket
    FOREIGN KEY (ticket_id) REFERENCES tickets(id)
    ON UPDATE CASCADE ON DELETE CASCADE,
  CONSTRAINT chk_notifications_read_at CHECK (
    (is_read = TRUE AND read_at IS NOT NULL)
    OR (is_read = FALSE)
  )
);

CREATE INDEX idx_notifications_user_id ON notifications(user_id);
CREATE INDEX idx_notifications_ticket_id ON notifications(ticket_id);
CREATE INDEX idx_notifications_is_read ON notifications(is_read);
CREATE INDEX idx_notifications_created_at ON notifications(created_at);

-- ============================================================
-- USER SESSIONS
-- ============================================================

CREATE TABLE user_sessions (
  id CHAR(36) PRIMARY KEY,
  user_id CHAR(36) NOT NULL,
  refresh_token_hash VARCHAR(255) NOT NULL,
  device_name VARCHAR(120) NULL,
  ip_address VARCHAR(45) NULL,
  user_agent TEXT NULL,
  expires_at DATETIME NOT NULL,
  revoked_at DATETIME NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,

  CONSTRAINT fk_user_sessions_user
    FOREIGN KEY (user_id) REFERENCES app_users(id)
    ON UPDATE CASCADE ON DELETE CASCADE,
  CONSTRAINT chk_user_sessions_expiry CHECK (expires_at > created_at)
);

CREATE INDEX idx_user_sessions_user_id ON user_sessions(user_id);
CREATE INDEX idx_user_sessions_expires_at ON user_sessions(expires_at);

-- ============================================================
-- VIEWS
-- ============================================================

CREATE OR REPLACE VIEW v_ticket_details AS
SELECT
  t.id,
  t.ticket_code,
  t.title,
  t.description,
  t.category,
  t.priority,
  t.status,
  t.is_deleted,
  requester.name AS requester_name,
  requester.email AS requester_email,
  assignee.name AS assigned_to_name,
  assignee.email AS assigned_to_email,
  t.created_at,
  t.updated_at,
  t.closed_at
FROM tickets t
JOIN app_users requester ON requester.id = t.requester_id
LEFT JOIN app_users assignee ON assignee.id = t.assigned_to_id;

CREATE OR REPLACE VIEW v_dashboard_ticket_stats AS
SELECT
  COUNT(CASE WHEN is_deleted = FALSE THEN 1 END) AS total_tickets,
  COUNT(CASE WHEN status = 'open' AND is_deleted = FALSE THEN 1 END) AS open_tickets,
  COUNT(CASE WHEN status = 'assigned' AND is_deleted = FALSE THEN 1 END) AS assigned_tickets,
  COUNT(CASE WHEN status = 'in_progress' AND is_deleted = FALSE THEN 1 END) AS in_progress_tickets,
  COUNT(CASE WHEN status = 'closed' AND is_deleted = FALSE THEN 1 END) AS closed_tickets
FROM tickets;

-- ============================================================
-- SEED DATA
-- Demo password for every user: password
-- NOTE:
-- password_hash below is a placeholder bcrypt-like hash.
-- In production, generate bcrypt/argon2 hash from backend.
-- ============================================================

INSERT INTO app_users (id, name, username, email, password_hash, role)
VALUES
  ('00000000-0000-0000-0000-000000000001', 'Admin Sistem', 'admin', 'admin@unair.ac.id', '$2y$10$demoHashReplaceWithBackendGeneratedHash', 'admin'),
  ('00000000-0000-0000-0000-000000000002', 'Nadia Helpdesk', 'helpdesk', 'helpdesk@unair.ac.id', '$2y$10$demoHashReplaceWithBackendGeneratedHash', 'helpdesk'),
  ('00000000-0000-0000-0000-000000000003', 'Raka Support', 'support', 'support@unair.ac.id', '$2y$10$demoHashReplaceWithBackendGeneratedHash', 'helpdesk'),
  ('00000000-0000-0000-0000-000000000004', 'Bima Mahasiswa', 'user', 'bima@student.unair.ac.id', '$2y$10$demoHashReplaceWithBackendGeneratedHash', 'user');

INSERT INTO tickets (
  id,
  ticket_code,
  title,
  description,
  category,
  priority,
  status,
  requester_id,
  assigned_to_id,
  created_at,
  updated_at
)
VALUES
  (
    '10000000-0000-0000-0000-000000000001',
    'TCK-20260707-0001',
    'Tidak bisa login SSO',
    'Login SSO menolak password yang masih aktif.',
    'account',
    'high',
    'in_progress',
    '00000000-0000-0000-0000-000000000004',
    '00000000-0000-0000-0000-000000000002',
    NOW() - INTERVAL 2 DAY,
    NOW() - INTERVAL 5 HOUR
  ),
  (
    '10000000-0000-0000-0000-000000000002',
    'TCK-20260707-0002',
    'Printer laboratorium tidak terdeteksi',
    'Printer Lab D tidak muncul pada jaringan praktikum.',
    'hardware',
    'medium',
    'assigned',
    '00000000-0000-0000-0000-000000000004',
    '00000000-0000-0000-0000-000000000003',
    NOW() - INTERVAL 14 HOUR,
    NOW() - INTERVAL 3 HOUR
  ),
  (
    '10000000-0000-0000-0000-000000000003',
    'TCK-20260707-0003',
    'VPN fakultas timeout',
    'Koneksi VPN timeout saat mengakses repository internal.',
    'network',
    'critical',
    'open',
    '00000000-0000-0000-0000-000000000001',
    NULL,
    NOW() - INTERVAL 6 HOUR,
    NOW() - INTERVAL 6 HOUR
  );

INSERT INTO ticket_attachments (
  id,
  ticket_id,
  uploaded_by,
  file_name,
  file_url,
  mime_type,
  file_size_bytes
)
VALUES
  (
    UUID(),
    '10000000-0000-0000-0000-000000000001',
    '00000000-0000-0000-0000-000000000004',
    'screenshot-sso.png',
    '/uploads/tickets/TCK-20260707-0001/screenshot-sso.png',
    'image/png',
    120000
  );

INSERT INTO ticket_comments (id, ticket_id, author_id, message, created_at)
VALUES
  (
    UUID(),
    '10000000-0000-0000-0000-000000000001',
    '00000000-0000-0000-0000-000000000002',
    'Sedang dicek pada authentication service.',
    NOW() - INTERVAL 5 HOUR
  );

INSERT INTO ticket_histories (
  id,
  ticket_id,
  actor_id,
  title,
  description,
  old_status,
  new_status,
  created_at
)
VALUES
  (
    UUID(),
    '10000000-0000-0000-0000-000000000001',
    '00000000-0000-0000-0000-000000000004',
    'Tiket dibuat',
    'Pengguna membuat tiket.',
    NULL,
    'open',
    NOW() - INTERVAL 2 DAY
  ),
  (
    UUID(),
    '10000000-0000-0000-0000-000000000001',
    '00000000-0000-0000-0000-000000000002',
    'Status diperbarui',
    'Status menjadi In Progress.',
    'assigned',
    'in_progress',
    NOW() - INTERVAL 5 HOUR
  ),
  (
    UUID(),
    '10000000-0000-0000-0000-000000000002',
    '00000000-0000-0000-0000-000000000001',
    'Assign tiket',
    'Admin menugaskan tiket ke Raka Support.',
    'open',
    'assigned',
    NOW() - INTERVAL 3 HOUR
  );

INSERT INTO notifications (id, user_id, ticket_id, title, message, created_at)
VALUES
  (
    UUID(),
    '00000000-0000-0000-0000-000000000004',
    '10000000-0000-0000-0000-000000000001',
    'Update TCK-20260707-0001',
    'Tiket Tidak bisa login SSO sedang diproses.',
    NOW() - INTERVAL 5 HOUR
  ),
  (
    UUID(),
    '00000000-0000-0000-0000-000000000003',
    '10000000-0000-0000-0000-000000000002',
    'Assign TCK-20260707-0002',
    'Tiket Printer laboratorium ditugaskan kepada Anda.',
    NOW() - INTERVAL 3 HOUR
  );

-- Useful queries:
-- SELECT * FROM v_dashboard_ticket_stats;
-- SELECT * FROM v_ticket_details WHERE is_deleted = FALSE ORDER BY updated_at DESC;
-- SELECT * FROM v_ticket_details WHERE requester_email = 'bima@student.unair.ac.id';
-- SELECT * FROM v_ticket_details WHERE assigned_to_email = 'helpdesk@unair.ac.id';
