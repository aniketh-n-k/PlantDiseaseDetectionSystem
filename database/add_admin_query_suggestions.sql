-- ====================================================================
-- Migration Script: Admin Query Suggestions & Disease View/Visit Logs
-- Safe for existing MySQL 5.7+ / 8.0+ databases
-- ====================================================================

USE plant_disease_db;

DROP PROCEDURE IF EXISTS sp_upgrade_chat_logs;
DELIMITER //
CREATE PROCEDURE sp_upgrade_chat_logs()
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM information_schema.COLUMNS
        WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'chat_logs' AND COLUMN_NAME = 'admin_suggestion'
    ) THEN
        ALTER TABLE chat_logs ADD COLUMN admin_suggestion TEXT NULL AFTER bot_reply;
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM information_schema.COLUMNS
        WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'chat_logs' AND COLUMN_NAME = 'suggestion_by'
    ) THEN
        ALTER TABLE chat_logs ADD COLUMN suggestion_by VARCHAR(100) NULL AFTER admin_suggestion;
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM information_schema.COLUMNS
        WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'chat_logs' AND COLUMN_NAME = 'suggested_at'
    ) THEN
        ALTER TABLE chat_logs ADD COLUMN suggested_at TIMESTAMP NULL AFTER suggestion_by;
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM information_schema.COLUMNS
        WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'chat_logs' AND COLUMN_NAME = 'status'
    ) THEN
        ALTER TABLE chat_logs ADD COLUMN status VARCHAR(20) DEFAULT 'OPEN' AFTER suggested_at;
    END IF;
END //
DELIMITER ;
CALL sp_upgrade_chat_logs();
DROP PROCEDURE IF EXISTS sp_upgrade_chat_logs;

CREATE TABLE IF NOT EXISTS visit_logs (
    visit_id INT PRIMARY KEY AUTO_INCREMENT,
    user_id INT NULL,
    visitor_name VARCHAR(100) DEFAULT 'Guest Visitor',
    visitor_email VARCHAR(100) NULL,
    page_name VARCHAR(60) NOT NULL,
    viewed_topic VARCHAR(150) NULL,
    ip_address VARCHAR(45),
    viewed_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
