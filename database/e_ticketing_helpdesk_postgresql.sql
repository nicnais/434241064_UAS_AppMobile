-- ============================================================
-- E-Ticketing Helpdesk Mobile Apps
-- Database schema PostgreSQL
-- Versi sesuai SRS Mobile Apps 2.0.0
-- ============================================================

BEGIN;

-- Extensions
CREATE EXTENSION IF NOT EXISTS pgcrypto;
CREATE EXTENSION IF NOT EXISTS citext;

-- ============================================================
-- ENUM TYPES
-- ============================================================

DO $$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_type WHERE typname = 'user_role') THEN
    CREATE TYPE user_role AS ENUM ('admin', 'helpdesk', 'user');
  END IF;

  IF NOT EXISTS (SELECT 1 FROM pg_type WHERE typname = 'ticket_status') THEN
    CREATE TYPE ticket_status AS ENUM ('open', 'assigned', 'in_progress', 'closed');
  END IF;

  IF NOT EXISTS (SELECT 1 FROM pg_type WHERE typname = 'ticket_priority') THEN
    CREATE TYPE ticket_priority AS ENUM ('low', 'medium', 'high', 'critical');
  END IF;

  IF NOT EXISTS (SELECT 1 FROM pg_type WHERE typname = 'ticket_category') THEN
    CREATE TYPE ticket_category AS ENUM ('hardware', 'software', 'network', 'account', 'service');
  END IF;
END $$;

-- ============================================================
-- COMMON UPDATED_AT TRIGGER
-- ============================================================

CREATE OR REPLACE FUNCTION set_updated_at()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = NOW();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- ============================================================
-- USERS
-- ============================================================

CREATE TABLE IF NOT EXISTS app_users (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  name VARCHAR(120) NOT NULL,
  username CITEXT NOT NULL UNIQUE,
  email CITEXT NOT NULL UNIQUE,
  password_hash TEXT NOT NULL,
  role user_role NOT NULL DEFAULT 'user',
  is_active BOOLEAN NOT NULL DEFAULT TRUE,
  last_login_at TIMESTAMPTZ,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

  CONSTRAINT app_users_username_length CHECK (char_length(username) >= 3),
  CONSTRAINT app_users_email_format CHECK (position('@' IN email::TEXT) > 1)
);

CREATE INDEX IF NOT EXISTS idx_app_users_role ON app_users(role);
CREATE INDEX IF NOT EXISTS idx_app_users_is_active ON app_users(is_active);

DROP TRIGGER IF EXISTS trg_app_users_updated_at ON app_users;
CREATE TRIGGER trg_app_users_updated_at
BEFORE UPDATE ON app_users
FOR EACH ROW EXECUTE FUNCTION set_updated_at();

-- ============================================================
-- TICKETS
-- ============================================================

CREATE TABLE IF NOT EXISTS tickets (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  ticket_code VARCHAR(24) NOT NULL UNIQUE,
  title VARCHAR(160) NOT NULL,
  description TEXT NOT NULL,
  category ticket_category NOT NULL,
  priority ticket_priority NOT NULL DEFAULT 'medium',
  status ticket_status NOT NULL DEFAULT 'open',
  requester_id UUID NOT NULL REFERENCES app_users(id) ON UPDATE CASCADE ON DELETE RESTRICT,
  assigned_to_id UUID REFERENCES app_users(id) ON UPDATE CASCADE ON DELETE SET NULL,
  is_deleted BOOLEAN NOT NULL DEFAULT FALSE,
  closed_at TIMESTAMPTZ,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

  CONSTRAINT tickets_title_length CHECK (char_length(title) >= 5),
  CONSTRAINT tickets_description_length CHECK (char_length(description) >= 10),
  CONSTRAINT tickets_closed_status CHECK (
    (status = 'closed' AND closed_at IS NOT NULL)
    OR (status <> 'closed')
  )
);

CREATE INDEX IF NOT EXISTS idx_tickets_status ON tickets(status);
CREATE INDEX IF NOT EXISTS idx_tickets_priority ON tickets(priority);
CREATE INDEX IF NOT EXISTS idx_tickets_requester_id ON tickets(requester_id);
CREATE INDEX IF NOT EXISTS idx_tickets_assigned_to_id ON tickets(assigned_to_id);
CREATE INDEX IF NOT EXISTS idx_tickets_is_deleted ON tickets(is_deleted);
CREATE INDEX IF NOT EXISTS idx_tickets_created_at ON tickets(created_at DESC);

DROP TRIGGER IF EXISTS trg_tickets_updated_at ON tickets;
CREATE TRIGGER trg_tickets_updated_at
BEFORE UPDATE ON tickets
FOR EACH ROW EXECUTE FUNCTION set_updated_at();

-- ============================================================
-- TICKET ATTACHMENTS
-- ============================================================

CREATE TABLE IF NOT EXISTS ticket_attachments (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  ticket_id UUID NOT NULL REFERENCES tickets(id) ON UPDATE CASCADE ON DELETE CASCADE,
  uploaded_by UUID NOT NULL REFERENCES app_users(id) ON UPDATE CASCADE ON DELETE RESTRICT,
  file_name VARCHAR(180) NOT NULL,
  file_url TEXT NOT NULL,
  mime_type VARCHAR(100),
  file_size_bytes BIGINT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

  CONSTRAINT ticket_attachments_file_size CHECK (
    file_size_bytes IS NULL OR file_size_bytes >= 0
  )
);

CREATE INDEX IF NOT EXISTS idx_ticket_attachments_ticket_id ON ticket_attachments(ticket_id);

-- ============================================================
-- TICKET COMMENTS / REPLY
-- ============================================================

CREATE TABLE IF NOT EXISTS ticket_comments (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  ticket_id UUID NOT NULL REFERENCES tickets(id) ON UPDATE CASCADE ON DELETE CASCADE,
  author_id UUID NOT NULL REFERENCES app_users(id) ON UPDATE CASCADE ON DELETE RESTRICT,
  message TEXT NOT NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

  CONSTRAINT ticket_comments_message_length CHECK (char_length(message) >= 1)
);

CREATE INDEX IF NOT EXISTS idx_ticket_comments_ticket_id ON ticket_comments(ticket_id);
CREATE INDEX IF NOT EXISTS idx_ticket_comments_author_id ON ticket_comments(author_id);
CREATE INDEX IF NOT EXISTS idx_ticket_comments_created_at ON ticket_comments(created_at DESC);

-- ============================================================
-- TICKET HISTORY / TRACKING
-- ============================================================

CREATE TABLE IF NOT EXISTS ticket_histories (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  ticket_id UUID NOT NULL REFERENCES tickets(id) ON UPDATE CASCADE ON DELETE CASCADE,
  actor_id UUID REFERENCES app_users(id) ON UPDATE CASCADE ON DELETE SET NULL,
  title VARCHAR(120) NOT NULL,
  description TEXT NOT NULL,
  old_status ticket_status,
  new_status ticket_status,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_ticket_histories_ticket_id ON ticket_histories(ticket_id);
CREATE INDEX IF NOT EXISTS idx_ticket_histories_actor_id ON ticket_histories(actor_id);
CREATE INDEX IF NOT EXISTS idx_ticket_histories_created_at ON ticket_histories(created_at DESC);

-- ============================================================
-- NOTIFICATIONS
-- ============================================================

CREATE TABLE IF NOT EXISTS notifications (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES app_users(id) ON UPDATE CASCADE ON DELETE CASCADE,
  ticket_id UUID REFERENCES tickets(id) ON UPDATE CASCADE ON DELETE CASCADE,
  title VARCHAR(140) NOT NULL,
  message TEXT NOT NULL,
  is_read BOOLEAN NOT NULL DEFAULT FALSE,
  read_at TIMESTAMPTZ,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

  CONSTRAINT notifications_read_at_check CHECK (
    (is_read = TRUE AND read_at IS NOT NULL)
    OR (is_read = FALSE)
  )
);

CREATE INDEX IF NOT EXISTS idx_notifications_user_id ON notifications(user_id);
CREATE INDEX IF NOT EXISTS idx_notifications_ticket_id ON notifications(ticket_id);
CREATE INDEX IF NOT EXISTS idx_notifications_is_read ON notifications(is_read);
CREATE INDEX IF NOT EXISTS idx_notifications_created_at ON notifications(created_at DESC);

-- ============================================================
-- USER SESSIONS / AUTH TOKEN STORAGE
-- For JWT-based backend, access token can stay stateless.
-- Store refresh token hash here if refresh-token flow is used.
-- ============================================================

CREATE TABLE IF NOT EXISTS user_sessions (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES app_users(id) ON UPDATE CASCADE ON DELETE CASCADE,
  refresh_token_hash TEXT NOT NULL,
  device_name VARCHAR(120),
  ip_address INET,
  user_agent TEXT,
  expires_at TIMESTAMPTZ NOT NULL,
  revoked_at TIMESTAMPTZ,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

  CONSTRAINT user_sessions_expiry_check CHECK (expires_at > created_at)
);

CREATE INDEX IF NOT EXISTS idx_user_sessions_user_id ON user_sessions(user_id);
CREATE INDEX IF NOT EXISTS idx_user_sessions_expires_at ON user_sessions(expires_at);

-- ============================================================
-- HELPER FUNCTION: AUTO-GENERATE TICKET CODE
-- Example output: TCK-20260707-0001
-- ============================================================

CREATE OR REPLACE FUNCTION generate_ticket_code()
RETURNS TEXT AS $$
DECLARE
  today_text TEXT := TO_CHAR(NOW(), 'YYYYMMDD');
  next_number INTEGER;
BEGIN
  SELECT COALESCE(MAX(RIGHT(ticket_code, 4)::INTEGER), 0) + 1
  INTO next_number
  FROM tickets
  WHERE ticket_code LIKE 'TCK-' || today_text || '-%';

  RETURN 'TCK-' || today_text || '-' || LPAD(next_number::TEXT, 4, '0');
END;
$$ LANGUAGE plpgsql;

CREATE OR REPLACE FUNCTION set_ticket_code()
RETURNS TRIGGER AS $$
BEGIN
  IF NEW.ticket_code IS NULL OR NEW.ticket_code = '' THEN
    NEW.ticket_code = generate_ticket_code();
  END IF;
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS trg_tickets_ticket_code ON tickets;
CREATE TRIGGER trg_tickets_ticket_code
BEFORE INSERT ON tickets
FOR EACH ROW EXECUTE FUNCTION set_ticket_code();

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
  COUNT(*) FILTER (WHERE is_deleted = FALSE) AS total_tickets,
  COUNT(*) FILTER (WHERE status = 'open' AND is_deleted = FALSE) AS open_tickets,
  COUNT(*) FILTER (WHERE status = 'assigned' AND is_deleted = FALSE) AS assigned_tickets,
  COUNT(*) FILTER (WHERE status = 'in_progress' AND is_deleted = FALSE) AS in_progress_tickets,
  COUNT(*) FILTER (WHERE status = 'closed' AND is_deleted = FALSE) AS closed_tickets
FROM tickets;

-- ============================================================
-- SEED DATA
-- Demo password for every user: password
-- Backend verification example:
-- SELECT password_hash = crypt(:plain_password, password_hash)
-- FROM app_users WHERE username = :identity OR email = :identity;
-- ============================================================

INSERT INTO app_users (id, name, username, email, password_hash, role)
VALUES
  ('00000000-0000-0000-0000-000000000001', 'Admin Sistem', 'admin', 'admin@unair.ac.id', crypt('password', gen_salt('bf')), 'admin'),
  ('00000000-0000-0000-0000-000000000002', 'Nadia Helpdesk', 'helpdesk', 'helpdesk@unair.ac.id', crypt('password', gen_salt('bf')), 'helpdesk'),
  ('00000000-0000-0000-0000-000000000003', 'Raka Support', 'support', 'support@unair.ac.id', crypt('password', gen_salt('bf')), 'helpdesk'),
  ('00000000-0000-0000-0000-000000000004', 'Bima Mahasiswa', 'user', 'bima@student.unair.ac.id', crypt('password', gen_salt('bf')), 'user')
ON CONFLICT (id) DO NOTHING;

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
    NOW() - INTERVAL '2 days',
    NOW() - INTERVAL '5 hours'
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
    NOW() - INTERVAL '14 hours',
    NOW() - INTERVAL '3 hours'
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
    NOW() - INTERVAL '6 hours',
    NOW() - INTERVAL '6 hours'
  )
ON CONFLICT (id) DO NOTHING;

INSERT INTO ticket_attachments (
  ticket_id,
  uploaded_by,
  file_name,
  file_url,
  mime_type,
  file_size_bytes
)
VALUES
  (
    '10000000-0000-0000-0000-000000000001',
    '00000000-0000-0000-0000-000000000004',
    'screenshot-sso.png',
    '/uploads/tickets/TCK-20260707-0001/screenshot-sso.png',
    'image/png',
    120000
  )
ON CONFLICT DO NOTHING;

INSERT INTO ticket_comments (ticket_id, author_id, message, created_at)
VALUES
  (
    '10000000-0000-0000-0000-000000000001',
    '00000000-0000-0000-0000-000000000002',
    'Sedang dicek pada authentication service.',
    NOW() - INTERVAL '5 hours'
  )
ON CONFLICT DO NOTHING;

INSERT INTO ticket_histories (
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
    '10000000-0000-0000-0000-000000000001',
    '00000000-0000-0000-0000-000000000004',
    'Tiket dibuat',
    'Pengguna membuat tiket.',
    NULL,
    'open',
    NOW() - INTERVAL '2 days'
  ),
  (
    '10000000-0000-0000-0000-000000000001',
    '00000000-0000-0000-0000-000000000002',
    'Status diperbarui',
    'Status menjadi In Progress.',
    'assigned',
    'in_progress',
    NOW() - INTERVAL '5 hours'
  ),
  (
    '10000000-0000-0000-0000-000000000002',
    '00000000-0000-0000-0000-000000000001',
    'Assign tiket',
    'Admin menugaskan tiket ke Raka Support.',
    'open',
    'assigned',
    NOW() - INTERVAL '3 hours'
  )
ON CONFLICT DO NOTHING;

INSERT INTO notifications (user_id, ticket_id, title, message, created_at)
VALUES
  (
    '00000000-0000-0000-0000-000000000004',
    '10000000-0000-0000-0000-000000000001',
    'Update TCK-20260707-0001',
    'Tiket Tidak bisa login SSO sedang diproses.',
    NOW() - INTERVAL '5 hours'
  ),
  (
    '00000000-0000-0000-0000-000000000003',
    '10000000-0000-0000-0000-000000000002',
    'Assign TCK-20260707-0002',
    'Tiket Printer laboratorium ditugaskan kepada Anda.',
    NOW() - INTERVAL '3 hours'
  )
ON CONFLICT DO NOTHING;

COMMIT;

-- ============================================================
-- Useful queries
-- ============================================================

-- Login check:
-- SELECT id, name, role
-- FROM app_users
-- WHERE (username = 'admin' OR email = 'admin')
--   AND password_hash = crypt('password', password_hash)
--   AND is_active = TRUE;

-- Dashboard stats:
-- SELECT * FROM v_dashboard_ticket_stats;

-- Ticket list for user:
-- SELECT * FROM v_ticket_details
-- WHERE requester_email = 'bima@student.unair.ac.id' AND is_deleted = FALSE
-- ORDER BY updated_at DESC;

-- Ticket list for helpdesk:
-- SELECT * FROM v_ticket_details
-- WHERE assigned_to_email = 'helpdesk@unair.ac.id' AND is_deleted = FALSE
-- ORDER BY updated_at DESC;
