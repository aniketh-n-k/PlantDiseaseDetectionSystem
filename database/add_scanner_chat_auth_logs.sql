-- ====================================================================
-- Migration Script: Mobile Scanner, AI Chatbot Logs, Auth Logs & Guest Scans
-- Safe for existing MySQL 5.7+ / 8.0+ databases (preserves all existing data)
-- Usage: mysql -u root -p < database/add_scanner_chat_auth_logs.sql
-- ====================================================================

USE plant_disease_db;

-- 1. Allow NULL user_id in detection_history so guest visitors' scans are stored too
ALTER TABLE detection_history MODIFY COLUMN user_id INT NULL;

-- 2. Conditionally add visitor_name, scan_source, and ip_address to detection_history
DROP PROCEDURE IF EXISTS sp_upgrade_detection_history;
DELIMITER //
CREATE PROCEDURE sp_upgrade_detection_history()
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM information_schema.COLUMNS
        WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'detection_history' AND COLUMN_NAME = 'visitor_name'
    ) THEN
        ALTER TABLE detection_history ADD COLUMN visitor_name VARCHAR(100) DEFAULT 'Registered User' AFTER user_id;
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM information_schema.COLUMNS
        WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'detection_history' AND COLUMN_NAME = 'scan_source'
    ) THEN
        ALTER TABLE detection_history ADD COLUMN scan_source VARCHAR(30) DEFAULT 'FILE_UPLOAD' AFTER visitor_name;
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM information_schema.COLUMNS
        WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'detection_history' AND COLUMN_NAME = 'ip_address'
    ) THEN
        ALTER TABLE detection_history ADD COLUMN ip_address VARCHAR(45) AFTER scan_source;
    END IF;
END //
DELIMITER ;
CALL sp_upgrade_detection_history();
DROP PROCEDURE IF EXISTS sp_upgrade_detection_history;

-- 3. Create auth_logs table for LOGIN, LOGOUT, and REGISTER tracking
CREATE TABLE IF NOT EXISTS auth_logs (
    log_id INT PRIMARY KEY AUTO_INCREMENT,
    user_id INT NULL,
    user_name VARCHAR(100),
    email VARCHAR(100) NOT NULL,
    role VARCHAR(20),
    event_type VARCHAR(20) NOT NULL,
    ip_address VARCHAR(45),
    user_agent VARCHAR(255),
    event_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 4. Create chat_logs table for AI Support Chatbot query history
CREATE TABLE IF NOT EXISTS chat_logs (
    chat_id INT PRIMARY KEY AUTO_INCREMENT,
    user_id INT NULL,
    visitor_label VARCHAR(100) DEFAULT 'Guest Visitor',
    user_message TEXT NOT NULL,
    bot_reply TEXT NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
