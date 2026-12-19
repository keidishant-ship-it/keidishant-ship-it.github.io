-- InstaBoost fresh database schema
-- Compatible with MySQL 5.7+ and MariaDB 10.3+
--
-- cPanel/phpMyAdmin:
-- 1. Create/select your database.
-- 2. Open the Import tab.
-- 3. Import this file.
-- 4. Match the same database credentials in api/config.php.

SET NAMES utf8mb4;
SET time_zone = '+00:00';

START TRANSACTION;

CREATE TABLE IF NOT EXISTS `settings` (
  `setting_key` varchar(100) NOT NULL,
  `setting_value` longtext NOT NULL,
  `updated_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`setting_key`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `plans` (
  `id` int unsigned NOT NULL AUTO_INCREMENT,
  `title` varchar(255) NOT NULL,
  `subtitle` varchar(255) NOT NULL DEFAULT '',
  `platform` varchar(20) NOT NULL DEFAULT 'instagram',
  `category_key` varchar(64) NOT NULL DEFAULT 'instagram_followers',
  `price` decimal(10,2) unsigned NOT NULL DEFAULT '0.00',
  `compare_price` decimal(10,2) unsigned DEFAULT NULL,
  `tag_text` varchar(80) NOT NULL DEFAULT '',
  `tag_style` varchar(24) NOT NULL DEFAULT 'discount',
  `tag_position` varchar(24) NOT NULL DEFAULT 'top-right',
  `sort_order` int NOT NULL DEFAULT '0',
  `is_active` tinyint(1) NOT NULL DEFAULT '1',
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_plans_active_order` (`is_active`,`sort_order`),
  KEY `idx_plans_platform_category` (`platform`,`category_key`,`is_active`,`sort_order`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Safe upgrades for an existing installation. These statements add only missing catalog columns.
SET @catalog_sql = IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'plans' AND COLUMN_NAME = 'platform') = 0, "ALTER TABLE `plans` ADD COLUMN `platform` varchar(20) NOT NULL DEFAULT 'instagram' AFTER `subtitle`", 'SELECT 1');
PREPARE catalog_stmt FROM @catalog_sql; EXECUTE catalog_stmt; DEALLOCATE PREPARE catalog_stmt;
SET @catalog_sql = IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'plans' AND COLUMN_NAME = 'category_key') = 0, "ALTER TABLE `plans` ADD COLUMN `category_key` varchar(64) NOT NULL DEFAULT 'instagram_followers' AFTER `platform`", 'SELECT 1');
PREPARE catalog_stmt FROM @catalog_sql; EXECUTE catalog_stmt; DEALLOCATE PREPARE catalog_stmt;
SET @catalog_sql = IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'plans' AND COLUMN_NAME = 'compare_price') = 0, "ALTER TABLE `plans` ADD COLUMN `compare_price` decimal(10,2) unsigned DEFAULT NULL AFTER `price`", 'SELECT 1');
PREPARE catalog_stmt FROM @catalog_sql; EXECUTE catalog_stmt; DEALLOCATE PREPARE catalog_stmt;
SET @catalog_sql = IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'plans' AND COLUMN_NAME = 'tag_text') = 0, "ALTER TABLE `plans` ADD COLUMN `tag_text` varchar(80) NOT NULL DEFAULT '' AFTER `compare_price`", 'SELECT 1');
PREPARE catalog_stmt FROM @catalog_sql; EXECUTE catalog_stmt; DEALLOCATE PREPARE catalog_stmt;
SET @catalog_sql = IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'plans' AND COLUMN_NAME = 'tag_style') = 0, "ALTER TABLE `plans` ADD COLUMN `tag_style` varchar(24) NOT NULL DEFAULT 'discount' AFTER `tag_text`", 'SELECT 1');
PREPARE catalog_stmt FROM @catalog_sql; EXECUTE catalog_stmt; DEALLOCATE PREPARE catalog_stmt;
SET @catalog_sql = IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'plans' AND COLUMN_NAME = 'tag_position') = 0, "ALTER TABLE `plans` ADD COLUMN `tag_position` varchar(24) NOT NULL DEFAULT 'top-right' AFTER `tag_style`", 'SELECT 1');
PREPARE catalog_stmt FROM @catalog_sql; EXECUTE catalog_stmt; DEALLOCATE PREPARE catalog_stmt;
SET @catalog_sql = IF((SELECT COUNT(*) FROM information_schema.STATISTICS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'plans' AND INDEX_NAME = 'idx_plans_platform_category') = 0, 'ALTER TABLE `plans` ADD KEY `idx_plans_platform_category` (`platform`,`category_key`,`is_active`,`sort_order`)', 'SELECT 1');
PREPARE catalog_stmt FROM @catalog_sql; EXECUTE catalog_stmt; DEALLOCATE PREPARE catalog_stmt;

CREATE TABLE IF NOT EXISTS `orders` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `order_id` varchar(32) NOT NULL,
  `plan_id` int unsigned DEFAULT NULL,
  `plan_title` varchar(255) NOT NULL,
  `plan_price` decimal(10,2) unsigned NOT NULL DEFAULT '0.00',
  `instagram_link` varchar(2048) NOT NULL,
  `upi_id` varchar(191) NOT NULL,
  `status` enum('pending','confirmed','processing','completed','failed') NOT NULL DEFAULT 'pending',
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_orders_order_id` (`order_id`),
  KEY `idx_orders_status_created` (`status`,`created_at`),
  KEY `idx_orders_plan_id` (`plan_id`),
  CONSTRAINT `fk_orders_plan` FOREIGN KEY (`plan_id`) REFERENCES `plans` (`id`) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

INSERT IGNORE INTO `plans` (`id`, `title`, `subtitle`, `platform`, `category_key`, `price`, `sort_order`, `is_active`) VALUES
  (1, '1K Followers', 'Non-drop / High Quality', 'instagram', 'instagram_followers', 49.00, 1, 1),
  (2, '5K Followers', 'Non-drop / High Quality', 'instagram', 'instagram_followers', 199.00, 2, 1),
  (3, '10K Followers', 'Non-drop / High Quality', 'instagram', 'instagram_followers', 349.00, 3, 1),
  (4, '25K Followers', 'Non-drop / High Quality', 'instagram', 'instagram_followers', 799.00, 4, 1),
  (5, '50K Followers', 'Non-drop / High Quality', 'instagram', 'instagram_followers', 1499.00, 5, 1),
  (6, '100K Followers', 'Non-drop / High Quality', 'instagram', 'instagram_followers', 2799.00, 6, 1);

INSERT IGNORE INTO `settings` (`setting_key`, `setting_value`) VALUES
  ('site_name', 'InstaBoost'),
  ('site_logo', ''),
  ('platform_logo', ''),
  ('youtube_platform_logo', ''),
  ('theme_color', '#8b5cf6'),
  ('border_color', '#8b5cf6'),
  ('site_theme', 'dark'),
  ('upi_id', 'instaboost@upi'),
  ('whatsapp_link', 'https://wa.me/919999999999'),
  ('youtube_link', 'https://youtube.com/'),
  ('carousel_images', '[]'),
  ('carousel_autoplay_ms', '4200'),
  ('carousel_border_mode', 'independence'),
  ('carousel_border_color_1', '#ff7a00'),
  ('carousel_border_color_2', '#ffffff'),
  ('carousel_border_color_3', '#16a34a'),
  ('carousel_border_speed', '5'),
  ('carousel_border_glow', '1'),
  ('click_sound', '1'),
  ('plan_input_types', '{"1":"username","2":"username","3":"username","4":"username","5":"username","6":"username"}'),
  ('service_categories', '[{"id":"instagram_followers","platform":"instagram","label":"Followers","icon_class":"fa-solid fa-user-group","icon_url":"","enabled":1,"sort_order":1},{"id":"instagram_likes","platform":"instagram","label":"Likes","icon_class":"fa-solid fa-heart","icon_url":"","enabled":1,"sort_order":2},{"id":"instagram_views","platform":"instagram","label":"Views","icon_class":"fa-solid fa-eye","icon_url":"","enabled":1,"sort_order":3},{"id":"instagram_comments","platform":"instagram","label":"Comments","icon_class":"fa-solid fa-comment-dots","icon_url":"","enabled":1,"sort_order":4},{"id":"instagram_share","platform":"instagram","label":"Shares","icon_class":"fa-solid fa-share-nodes","icon_url":"","enabled":1,"sort_order":5},{"id":"instagram_bluetick","platform":"instagram","label":"Blue Tick","icon_class":"fa-solid fa-certificate","icon_url":"","enabled":1,"sort_order":6},{"id":"youtube_subscribers","platform":"youtube","label":"Subscribers","icon_class":"fa-brands fa-youtube","icon_url":"","enabled":1,"sort_order":1},{"id":"youtube_likes","platform":"youtube","label":"Likes","icon_class":"fa-solid fa-thumbs-up","icon_url":"","enabled":1,"sort_order":2},{"id":"youtube_views","platform":"youtube","label":"Views","icon_class":"fa-solid fa-play","icon_url":"","enabled":1,"sort_order":3},{"id":"youtube_comments","platform":"youtube","label":"Comments","icon_class":"fa-solid fa-comment-dots","icon_url":"","enabled":1,"sort_order":4},{"id":"youtube_watchtime","platform":"youtube","label":"4000 Hours Watch Time","icon_class":"fa-solid fa-clock","icon_url":"","enabled":1,"sort_order":5}]'),
  ('notifications_enabled', '1'),
  ('notifications', '[]'),
  ('voice_assistant_enabled', '1'),
  ('voice_bar_visible', '1'),
  ('voice_home_text', 'नमस्ते! यहाँ वह प्लान चुनें जो आप खरीदना चाहते हैं।'),
  ('voice_link_username_text', 'यहाँ अपना इंस्टाग्राम यूज़रनेम डालें, फिर कंटिन्यू टू पेमेंट बटन पर क्लिक करें।'),
  ('voice_link_reel_text', 'यहाँ अपनी इंस्टाग्राम रील का लिंक डालें, फिर कंटिन्यू टू पेमेंट बटन पर क्लिक करें।'),
  ('voice_link_youtube_channel_text', 'यहाँ अपने यूट्यूब चैनल का लिंक डालें, फिर कंटिन्यू टू पेमेंट बटन पर क्लिक करें।'),
  ('voice_link_youtube_video_text', 'यहाँ अपने यूट्यूब वीडियो का लिंक डालें, फिर कंटिन्यू टू पेमेंट बटन पर क्लिक करें।'),
  ('voice_payment_text', 'डाउनलोड क्यू आर कोड बटन पर क्लिक करके क्यू आर डाउनलोड करें। फिर किसी भी पेमेंट ऐप से क्यू आर स्कैन करके पेमेंट करें।'),
  ('voice_rate', '0.94'),
  ('voice_pitch', '1.08'),
  ('voice_delay_ms', '650'),
  ('admin_password', '$2y$10$Qu3fcpYtbPnE6XFXVc1Waex.maO4Bijq7qP6/9jk8TKfaqmyZbtCC');

ALTER TABLE `plans` AUTO_INCREMENT = 7;

-- ---------------------------------------------------------------------------
-- Paytm Payment Gateway (additive and safe to re-run; existing data is untouched).
-- api/paytm_lib.php performs the same migration automatically on first use.
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `payment_gateway_settings` (
  `setting_key` varchar(64) NOT NULL,
  `setting_value` text NOT NULL,
  `updated_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`setting_key`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `paytm_transactions` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `order_id` varchar(32) NOT NULL,
  `paytm_order_id` varchar(50) NOT NULL,
  `attempt_no` int unsigned NOT NULL DEFAULT 1,
  `amount` decimal(10,2) NOT NULL DEFAULT '0.00',
  `status` varchar(20) NOT NULL DEFAULT 'initiated',
  `paytm_txn_id` varchar(64) DEFAULT NULL,
  `bank_txn_id` varchar(64) DEFAULT NULL,
  `payment_mode` varchar(32) DEFAULT NULL,
  `result_code` varchar(64) DEFAULT NULL,
  `result_msg` varchar(500) DEFAULT NULL,
  `raw_response` text,
  `source` varchar(24) DEFAULT NULL,
  `last_checked_at` timestamp NULL DEFAULT NULL,
  `verified_at` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_paytm_order_id` (`paytm_order_id`),
  KEY `idx_paytm_order` (`order_id`),
  KEY `idx_paytm_status_created` (`status`,`created_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

SET @pg_first_run = (SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'orders' AND COLUMN_NAME = 'payment_status') = 0;
SET @pg_sql = IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'orders' AND COLUMN_NAME = 'payment_method') = 0, "ALTER TABLE `orders` ADD COLUMN `payment_method` varchar(40) NOT NULL DEFAULT 'manual_upi'", 'SELECT 1');
PREPARE pg_stmt FROM @pg_sql; EXECUTE pg_stmt; DEALLOCATE PREPARE pg_stmt;
SET @pg_sql = IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'orders' AND COLUMN_NAME = 'payment_status') = 0, "ALTER TABLE `orders` ADD COLUMN `payment_status` varchar(20) NOT NULL DEFAULT 'pending'", 'SELECT 1');
PREPARE pg_stmt FROM @pg_sql; EXECUTE pg_stmt; DEALLOCATE PREPARE pg_stmt;
SET @pg_sql = IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'orders' AND COLUMN_NAME = 'paytm_txn_id') = 0, "ALTER TABLE `orders` ADD COLUMN `paytm_txn_id` varchar(64) DEFAULT NULL", 'SELECT 1');
PREPARE pg_stmt FROM @pg_sql; EXECUTE pg_stmt; DEALLOCATE PREPARE pg_stmt;
SET @pg_sql = IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'orders' AND COLUMN_NAME = 'paid_at') = 0, "ALTER TABLE `orders` ADD COLUMN `paid_at` timestamp NULL DEFAULT NULL", 'SELECT 1');
PREPARE pg_stmt FROM @pg_sql; EXECUTE pg_stmt; DEALLOCATE PREPARE pg_stmt;

-- One-time backfill (only when payment_status was just added) so existing orders show a sensible payment status.
UPDATE `orders` SET `payment_status` = 'success' WHERE @pg_first_run = 1 AND `status` IN ('confirmed','processing','completed');
UPDATE `orders` SET `payment_status` = 'failed' WHERE @pg_first_run = 1 AND `status` = 'failed';

INSERT INTO `payment_gateway_settings` (`setting_key`, `setting_value`) VALUES ('schema_version', '1')
  ON DUPLICATE KEY UPDATE `setting_value` = '1';

COMMIT;

-- Default admin password: admin123
-- Change it immediately from Admin → Security after the first login.
