-- --------------------------------------------------------
-- Host:                         127.0.0.1
-- Server version:               8.0.30 - MySQL Community Server - GPL
-- Server OS:                    Win64
-- HeidiSQL Version:             12.1.0.6537
-- --------------------------------------------------------

/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET NAMES utf8 */;
/*!50503 SET NAMES utf8mb4 */;
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*!40111 SET @OLD_SQL_NOTES=@@SQL_NOTES, SQL_NOTES=0 */;


-- Dumping database structure for e_ticketing_helpdesk
CREATE DATABASE IF NOT EXISTS `e_ticketing_helpdesk` /*!40100 DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci */ /*!80016 DEFAULT ENCRYPTION='N' */;
USE `e_ticketing_helpdesk`;

-- Dumping structure for table e_ticketing_helpdesk.app_users
CREATE TABLE IF NOT EXISTS `app_users` (
  `id` char(36) COLLATE utf8mb4_unicode_ci NOT NULL,
  `name` varchar(120) COLLATE utf8mb4_unicode_ci NOT NULL,
  `username` varchar(80) COLLATE utf8mb4_unicode_ci NOT NULL,
  `email` varchar(140) COLLATE utf8mb4_unicode_ci NOT NULL,
  `password_hash` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `role` enum('admin','helpdesk','user') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'user',
  `is_active` tinyint(1) NOT NULL DEFAULT '1',
  `last_login_at` datetime DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `username` (`username`),
  UNIQUE KEY `email` (`email`),
  KEY `idx_app_users_role` (`role`),
  KEY `idx_app_users_is_active` (`is_active`),
  CONSTRAINT `chk_app_users_email_format` CHECK ((`email` like _utf8mb4'%@%')),
  CONSTRAINT `chk_app_users_username_length` CHECK ((char_length(`username`) >= 3))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Dumping data for table e_ticketing_helpdesk.app_users: ~5 rows (approximately)
INSERT INTO `app_users` (`id`, `name`, `username`, `email`, `password_hash`, `role`, `is_active`, `last_login_at`, `created_at`, `updated_at`) VALUES
	('00000000-0000-0000-0000-000000000001', 'Admin Sistem', 'admin', 'admin@unair.ac.id', '$2y$10$qWLqV5fUjJGKD7mOVpU7P.eB7pmmkX9i0kiMIQ9YNHRlf42FeLbs6', 'admin', 1, '2026-07-09 12:34:37', '2026-07-07 05:57:45', '2026-07-09 12:34:37'),
	('00000000-0000-0000-0000-000000000002', 'Nadia Helpdesk', 'helpdesk', 'helpdesk@unair.ac.id', '$2y$10$qWLqV5fUjJGKD7mOVpU7P.eB7pmmkX9i0kiMIQ9YNHRlf42FeLbs6', 'helpdesk', 1, '2026-07-09 12:35:29', '2026-07-07 05:57:45', '2026-07-09 12:35:29'),
	('00000000-0000-0000-0000-000000000003', 'Raka Support', 'support', 'support@unair.ac.id', '$2y$10$qWLqV5fUjJGKD7mOVpU7P.eB7pmmkX9i0kiMIQ9YNHRlf42FeLbs6', 'helpdesk', 1, NULL, '2026-07-07 05:57:45', '2026-07-09 11:19:07'),
	('00000000-0000-0000-0000-000000000004', 'Bima Mahasiswa', 'user', 'bima@student.unair.ac.id', '$2y$10$qWLqV5fUjJGKD7mOVpU7P.eB7pmmkX9i0kiMIQ9YNHRlf42FeLbs6', 'user', 1, '2026-07-09 12:34:21', '2026-07-07 05:57:45', '2026-07-09 12:34:21'),
	('41417681-43f1-4d08-a674-69a2c81e9f0c', 'nicholas', 'nicnais', 'felkencx@gmail.com', '$2y$10$nf62qx44HnSJ83J1LQU5M.buc5ERn.aP.Dt7BIbUzJ/rNjnVx9tbi', 'user', 1, '2026-07-09 12:36:34', '2026-07-09 12:22:40', '2026-07-09 12:36:34');

-- Dumping structure for table e_ticketing_helpdesk.notifications
CREATE TABLE IF NOT EXISTS `notifications` (
  `id` char(36) COLLATE utf8mb4_unicode_ci NOT NULL,
  `user_id` char(36) COLLATE utf8mb4_unicode_ci NOT NULL,
  `ticket_id` char(36) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `title` varchar(140) COLLATE utf8mb4_unicode_ci NOT NULL,
  `message` text COLLATE utf8mb4_unicode_ci NOT NULL,
  `is_read` tinyint(1) NOT NULL DEFAULT '0',
  `read_at` datetime DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_notifications_user_id` (`user_id`),
  KEY `idx_notifications_ticket_id` (`ticket_id`),
  KEY `idx_notifications_is_read` (`is_read`),
  KEY `idx_notifications_created_at` (`created_at`),
  CONSTRAINT `fk_notifications_ticket` FOREIGN KEY (`ticket_id`) REFERENCES `tickets` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fk_notifications_user` FOREIGN KEY (`user_id`) REFERENCES `app_users` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `chk_notifications_read_at` CHECK ((((`is_read` = true) and (`read_at` is not null)) or (`is_read` = false)))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Dumping data for table e_ticketing_helpdesk.notifications: ~2 rows (approximately)
INSERT INTO `notifications` (`id`, `user_id`, `ticket_id`, `title`, `message`, `is_read`, `read_at`, `created_at`) VALUES
	('1a613aa7-798e-11f1-be74-d493904b6354', '00000000-0000-0000-0000-000000000004', '10000000-0000-0000-0000-000000000001', 'Update TCK-20260707-0001', 'Tiket Tidak bisa login SSO sedang diproses.', 0, NULL, '2026-07-07 00:57:46'),
	('1a614181-798e-11f1-be74-d493904b6354', '00000000-0000-0000-0000-000000000003', '10000000-0000-0000-0000-000000000002', 'Assign TCK-20260707-0002', 'Tiket Printer laboratorium ditugaskan kepada Anda.', 0, NULL, '2026-07-07 02:57:46');

-- Dumping structure for table e_ticketing_helpdesk.tickets
CREATE TABLE IF NOT EXISTS `tickets` (
  `id` char(36) COLLATE utf8mb4_unicode_ci NOT NULL,
  `ticket_code` varchar(24) COLLATE utf8mb4_unicode_ci NOT NULL,
  `title` varchar(160) COLLATE utf8mb4_unicode_ci NOT NULL,
  `description` text COLLATE utf8mb4_unicode_ci NOT NULL,
  `category` enum('hardware','software','network','account','service') COLLATE utf8mb4_unicode_ci NOT NULL,
  `priority` enum('low','medium','high','critical') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'medium',
  `status` enum('open','assigned','in_progress','closed') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'open',
  `requester_id` char(36) COLLATE utf8mb4_unicode_ci NOT NULL,
  `assigned_to_id` char(36) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `is_deleted` tinyint(1) NOT NULL DEFAULT '0',
  `closed_at` datetime DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `ticket_code` (`ticket_code`),
  KEY `idx_tickets_status` (`status`),
  KEY `idx_tickets_priority` (`priority`),
  KEY `idx_tickets_requester_id` (`requester_id`),
  KEY `idx_tickets_assigned_to_id` (`assigned_to_id`),
  KEY `idx_tickets_is_deleted` (`is_deleted`),
  KEY `idx_tickets_created_at` (`created_at`),
  CONSTRAINT `fk_tickets_assignee` FOREIGN KEY (`assigned_to_id`) REFERENCES `app_users` (`id`) ON DELETE SET NULL ON UPDATE CASCADE,
  CONSTRAINT `fk_tickets_requester` FOREIGN KEY (`requester_id`) REFERENCES `app_users` (`id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `chk_tickets_closed_status` CHECK ((((`status` = _utf8mb4'closed') and (`closed_at` is not null)) or (`status` <> _utf8mb4'closed'))),
  CONSTRAINT `chk_tickets_description_length` CHECK ((char_length(`description`) >= 10)),
  CONSTRAINT `chk_tickets_title_length` CHECK ((char_length(`title`) >= 5))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Dumping data for table e_ticketing_helpdesk.tickets: ~4 rows (approximately)
INSERT INTO `tickets` (`id`, `ticket_code`, `title`, `description`, `category`, `priority`, `status`, `requester_id`, `assigned_to_id`, `is_deleted`, `closed_at`, `created_at`, `updated_at`) VALUES
	('10000000-0000-0000-0000-000000000001', 'TCK-20260707-0001', 'Tidak bisa login SSO', 'Login SSO menolak password yang masih aktif.', 'account', 'high', 'in_progress', '00000000-0000-0000-0000-000000000004', '00000000-0000-0000-0000-000000000002', 0, NULL, '2026-07-05 05:57:45', '2026-07-07 00:57:45'),
	('10000000-0000-0000-0000-000000000002', 'TCK-20260707-0002', 'Printer laboratorium tidak terdeteksi', 'Printer Lab D tidak muncul pada jaringan praktikum.', 'hardware', 'medium', 'assigned', '00000000-0000-0000-0000-000000000004', '00000000-0000-0000-0000-000000000003', 0, NULL, '2026-07-06 15:57:45', '2026-07-07 02:57:45'),
	('10000000-0000-0000-0000-000000000003', 'TCK-20260707-0003', 'VPN fakultas timeout', 'Koneksi VPN timeout saat mengakses repository internal.', 'network', 'critical', 'open', '00000000-0000-0000-0000-000000000001', NULL, 0, NULL, '2026-07-06 23:57:45', '2026-07-06 23:57:45'),
	('4dae4f6c-3fbb-417c-8ec3-58747517119d', 'TCK-2004', 'test1', 'testtesttest', 'network', 'high', 'closed', '41417681-43f1-4d08-a674-69a2c81e9f0c', '00000000-0000-0000-0000-000000000002', 0, '2026-07-09 12:36:13', '2026-07-09 12:33:54', '2026-07-09 12:36:13');

-- Dumping structure for table e_ticketing_helpdesk.ticket_attachments
CREATE TABLE IF NOT EXISTS `ticket_attachments` (
  `id` char(36) COLLATE utf8mb4_unicode_ci NOT NULL,
  `ticket_id` char(36) COLLATE utf8mb4_unicode_ci NOT NULL,
  `uploaded_by` char(36) COLLATE utf8mb4_unicode_ci NOT NULL,
  `file_name` varchar(180) COLLATE utf8mb4_unicode_ci NOT NULL,
  `file_url` text COLLATE utf8mb4_unicode_ci NOT NULL,
  `mime_type` varchar(100) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `file_size_bytes` bigint DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `fk_ticket_attachments_uploaded_by` (`uploaded_by`),
  KEY `idx_ticket_attachments_ticket_id` (`ticket_id`),
  CONSTRAINT `fk_ticket_attachments_ticket` FOREIGN KEY (`ticket_id`) REFERENCES `tickets` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fk_ticket_attachments_uploaded_by` FOREIGN KEY (`uploaded_by`) REFERENCES `app_users` (`id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `chk_ticket_attachments_file_size` CHECK (((`file_size_bytes` is null) or (`file_size_bytes` >= 0)))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Dumping data for table e_ticketing_helpdesk.ticket_attachments: ~1 rows (approximately)
INSERT INTO `ticket_attachments` (`id`, `ticket_id`, `uploaded_by`, `file_name`, `file_url`, `mime_type`, `file_size_bytes`, `created_at`) VALUES
	('1a5ec9dd-798e-11f1-be74-d493904b6354', '10000000-0000-0000-0000-000000000001', '00000000-0000-0000-0000-000000000004', 'screenshot-sso.png', '/uploads/tickets/TCK-20260707-0001/screenshot-sso.png', 'image/png', 120000, '2026-07-07 05:57:45');

-- Dumping structure for table e_ticketing_helpdesk.ticket_comments
CREATE TABLE IF NOT EXISTS `ticket_comments` (
  `id` char(36) COLLATE utf8mb4_unicode_ci NOT NULL,
  `ticket_id` char(36) COLLATE utf8mb4_unicode_ci NOT NULL,
  `author_id` char(36) COLLATE utf8mb4_unicode_ci NOT NULL,
  `message` text COLLATE utf8mb4_unicode_ci NOT NULL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_ticket_comments_ticket_id` (`ticket_id`),
  KEY `idx_ticket_comments_author_id` (`author_id`),
  KEY `idx_ticket_comments_created_at` (`created_at`),
  CONSTRAINT `fk_ticket_comments_author` FOREIGN KEY (`author_id`) REFERENCES `app_users` (`id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `fk_ticket_comments_ticket` FOREIGN KEY (`ticket_id`) REFERENCES `tickets` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `chk_ticket_comments_message_length` CHECK ((char_length(`message`) >= 1))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Dumping data for table e_ticketing_helpdesk.ticket_comments: ~1 rows (approximately)
INSERT INTO `ticket_comments` (`id`, `ticket_id`, `author_id`, `message`, `created_at`) VALUES
	('1a5f79e7-798e-11f1-be74-d493904b6354', '10000000-0000-0000-0000-000000000001', '00000000-0000-0000-0000-000000000002', 'Sedang dicek pada authentication service.', '2026-07-07 00:57:45'),
	('c-1783575301475531', '4dae4f6c-3fbb-417c-8ec3-58747517119d', '00000000-0000-0000-0000-000000000001', 'test222', '2026-07-09 12:35:01'),
	('c-1783575372859261', '4dae4f6c-3fbb-417c-8ec3-58747517119d', '00000000-0000-0000-0000-000000000002', 'done', '2026-07-09 12:36:13');

-- Dumping structure for table e_ticketing_helpdesk.ticket_histories
CREATE TABLE IF NOT EXISTS `ticket_histories` (
  `id` char(36) COLLATE utf8mb4_unicode_ci NOT NULL,
  `ticket_id` char(36) COLLATE utf8mb4_unicode_ci NOT NULL,
  `actor_id` char(36) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `title` varchar(120) COLLATE utf8mb4_unicode_ci NOT NULL,
  `description` text COLLATE utf8mb4_unicode_ci NOT NULL,
  `old_status` enum('open','assigned','in_progress','closed') COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `new_status` enum('open','assigned','in_progress','closed') COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_ticket_histories_ticket_id` (`ticket_id`),
  KEY `idx_ticket_histories_actor_id` (`actor_id`),
  KEY `idx_ticket_histories_created_at` (`created_at`),
  CONSTRAINT `fk_ticket_histories_actor` FOREIGN KEY (`actor_id`) REFERENCES `app_users` (`id`) ON DELETE SET NULL ON UPDATE CASCADE,
  CONSTRAINT `fk_ticket_histories_ticket` FOREIGN KEY (`ticket_id`) REFERENCES `tickets` (`id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Dumping data for table e_ticketing_helpdesk.ticket_histories: ~4 rows (approximately)
INSERT INTO `ticket_histories` (`id`, `ticket_id`, `actor_id`, `title`, `description`, `old_status`, `new_status`, `created_at`) VALUES
	('1a6041ec-798e-11f1-be74-d493904b6354', '10000000-0000-0000-0000-000000000001', '00000000-0000-0000-0000-000000000004', 'Tiket dibuat', 'Pengguna membuat tiket.', NULL, 'open', '2026-07-05 05:57:46'),
	('1a604922-798e-11f1-be74-d493904b6354', '10000000-0000-0000-0000-000000000001', '00000000-0000-0000-0000-000000000002', 'Status diperbarui', 'Status menjadi In Progress.', 'assigned', 'in_progress', '2026-07-07 00:57:46'),
	('1a604ccb-798e-11f1-be74-d493904b6354', '10000000-0000-0000-0000-000000000002', '00000000-0000-0000-0000-000000000001', 'Assign tiket', 'Admin menugaskan tiket ke Raka Support.', 'open', 'assigned', '2026-07-07 02:57:46'),
	('h-1783575233985221', '4dae4f6c-3fbb-417c-8ec3-58747517119d', '41417681-43f1-4d08-a674-69a2c81e9f0c', 'Tiket dibuat', 'nicholas membuat tiket.', NULL, NULL, '2026-07-09 12:33:54'),
	('h-1783575285228807', '4dae4f6c-3fbb-417c-8ec3-58747517119d', '00000000-0000-0000-0000-000000000001', 'Status diperbarui', 'Admin Sistem mengubah status menjadi In Progress.', NULL, NULL, '2026-07-09 12:34:45'),
	('h-1783575287685422', '4dae4f6c-3fbb-417c-8ec3-58747517119d', '00000000-0000-0000-0000-000000000001', 'Assign tiket', 'Admin Sistem menugaskan tiket ke Nadia Helpdesk.', NULL, NULL, '2026-07-09 12:34:48'),
	('h-1783575301475531', '4dae4f6c-3fbb-417c-8ec3-58747517119d', '00000000-0000-0000-0000-000000000001', 'Komentar ditambahkan', 'Admin Sistem memberikan respon.', NULL, NULL, '2026-07-09 12:35:01'),
	('h-1783575351418420', '4dae4f6c-3fbb-417c-8ec3-58747517119d', '00000000-0000-0000-0000-000000000002', 'Status diperbarui', 'Nadia Helpdesk mengubah status menjadi In Progress.', NULL, NULL, '2026-07-09 12:35:51'),
	('h-1783575365868687', '4dae4f6c-3fbb-417c-8ec3-58747517119d', '00000000-0000-0000-0000-000000000002', 'Status diperbarui', 'Nadia Helpdesk mengubah status menjadi Closed.', NULL, NULL, '2026-07-09 12:36:06'),
	('h-1783575372859261', '4dae4f6c-3fbb-417c-8ec3-58747517119d', '00000000-0000-0000-0000-000000000002', 'Komentar ditambahkan', 'Nadia Helpdesk memberikan respon.', NULL, NULL, '2026-07-09 12:36:13');

-- Dumping structure for table e_ticketing_helpdesk.user_sessions
CREATE TABLE IF NOT EXISTS `user_sessions` (
  `id` char(36) COLLATE utf8mb4_unicode_ci NOT NULL,
  `user_id` char(36) COLLATE utf8mb4_unicode_ci NOT NULL,
  `refresh_token_hash` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `device_name` varchar(120) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `ip_address` varchar(45) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `user_agent` text COLLATE utf8mb4_unicode_ci,
  `expires_at` datetime NOT NULL,
  `revoked_at` datetime DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_user_sessions_user_id` (`user_id`),
  KEY `idx_user_sessions_expires_at` (`expires_at`),
  CONSTRAINT `fk_user_sessions_user` FOREIGN KEY (`user_id`) REFERENCES `app_users` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `chk_user_sessions_expiry` CHECK ((`expires_at` > `created_at`))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Dumping data for table e_ticketing_helpdesk.user_sessions: ~0 rows (approximately)

-- Dumping structure for view e_ticketing_helpdesk.v_dashboard_ticket_stats
-- Creating temporary table to overcome VIEW dependency errors
CREATE TABLE `v_dashboard_ticket_stats` (
	`total_tickets` BIGINT(19) NOT NULL,
	`open_tickets` BIGINT(19) NOT NULL,
	`assigned_tickets` BIGINT(19) NOT NULL,
	`in_progress_tickets` BIGINT(19) NOT NULL,
	`closed_tickets` BIGINT(19) NOT NULL
) ENGINE=MyISAM;

-- Dumping structure for view e_ticketing_helpdesk.v_ticket_details
-- Creating temporary table to overcome VIEW dependency errors
CREATE TABLE `v_ticket_details` (
	`id` CHAR(36) NOT NULL COLLATE 'utf8mb4_unicode_ci',
	`ticket_code` VARCHAR(24) NOT NULL COLLATE 'utf8mb4_unicode_ci',
	`title` VARCHAR(160) NOT NULL COLLATE 'utf8mb4_unicode_ci',
	`description` TEXT NOT NULL COLLATE 'utf8mb4_unicode_ci',
	`category` ENUM('hardware','software','network','account','service') NOT NULL COLLATE 'utf8mb4_unicode_ci',
	`priority` ENUM('low','medium','high','critical') NOT NULL COLLATE 'utf8mb4_unicode_ci',
	`status` ENUM('open','assigned','in_progress','closed') NOT NULL COLLATE 'utf8mb4_unicode_ci',
	`is_deleted` TINYINT(1) NOT NULL,
	`requester_name` VARCHAR(120) NOT NULL COLLATE 'utf8mb4_unicode_ci',
	`requester_email` VARCHAR(140) NOT NULL COLLATE 'utf8mb4_unicode_ci',
	`assigned_to_name` VARCHAR(120) NULL COLLATE 'utf8mb4_unicode_ci',
	`assigned_to_email` VARCHAR(140) NULL COLLATE 'utf8mb4_unicode_ci',
	`created_at` DATETIME NOT NULL,
	`updated_at` DATETIME NOT NULL,
	`closed_at` DATETIME NULL
) ENGINE=MyISAM;

-- Dumping structure for view e_ticketing_helpdesk.v_dashboard_ticket_stats
-- Removing temporary table and create final VIEW structure
DROP TABLE IF EXISTS `v_dashboard_ticket_stats`;
CREATE ALGORITHM=UNDEFINED SQL SECURITY DEFINER VIEW `v_dashboard_ticket_stats` AS select count((case when (`tickets`.`is_deleted` = false) then 1 end)) AS `total_tickets`,count((case when ((`tickets`.`status` = 'open') and (`tickets`.`is_deleted` = false)) then 1 end)) AS `open_tickets`,count((case when ((`tickets`.`status` = 'assigned') and (`tickets`.`is_deleted` = false)) then 1 end)) AS `assigned_tickets`,count((case when ((`tickets`.`status` = 'in_progress') and (`tickets`.`is_deleted` = false)) then 1 end)) AS `in_progress_tickets`,count((case when ((`tickets`.`status` = 'closed') and (`tickets`.`is_deleted` = false)) then 1 end)) AS `closed_tickets` from `tickets`;

-- Dumping structure for view e_ticketing_helpdesk.v_ticket_details
-- Removing temporary table and create final VIEW structure
DROP TABLE IF EXISTS `v_ticket_details`;
CREATE ALGORITHM=UNDEFINED SQL SECURITY DEFINER VIEW `v_ticket_details` AS select `t`.`id` AS `id`,`t`.`ticket_code` AS `ticket_code`,`t`.`title` AS `title`,`t`.`description` AS `description`,`t`.`category` AS `category`,`t`.`priority` AS `priority`,`t`.`status` AS `status`,`t`.`is_deleted` AS `is_deleted`,`requester`.`name` AS `requester_name`,`requester`.`email` AS `requester_email`,`assignee`.`name` AS `assigned_to_name`,`assignee`.`email` AS `assigned_to_email`,`t`.`created_at` AS `created_at`,`t`.`updated_at` AS `updated_at`,`t`.`closed_at` AS `closed_at` from ((`tickets` `t` join `app_users` `requester` on((`requester`.`id` = `t`.`requester_id`))) left join `app_users` `assignee` on((`assignee`.`id` = `t`.`assigned_to_id`)));

/*!40103 SET TIME_ZONE=IFNULL(@OLD_TIME_ZONE, 'system') */;
/*!40101 SET SQL_MODE=IFNULL(@OLD_SQL_MODE, '') */;
/*!40014 SET FOREIGN_KEY_CHECKS=IFNULL(@OLD_FOREIGN_KEY_CHECKS, 1) */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40111 SET SQL_NOTES=IFNULL(@OLD_SQL_NOTES, 1) */;
