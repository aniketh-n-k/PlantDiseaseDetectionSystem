package com.plantdisease.daoimplementation;

import com.plantdisease.model.ChatLog;
import com.plantdisease.util.DBConnection;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class ChatLogDAOImpl {

    private static volatile boolean tableVerified = false;

    private void ensureTableExists(Connection conn) {
        if (tableVerified) {
            return;
        }
        String ddl = "CREATE TABLE IF NOT EXISTS chat_logs ("
                + "chat_id INT PRIMARY KEY AUTO_INCREMENT, "
                + "user_id INT NULL, "
                + "visitor_label VARCHAR(100) DEFAULT 'Guest Visitor', "
                + "user_message TEXT NOT NULL, "
                + "bot_reply TEXT NOT NULL, "
                + "admin_suggestion TEXT NULL, "
                + "suggestion_by VARCHAR(100) NULL, "
                + "suggested_at TIMESTAMP NULL, "
                + "status VARCHAR(20) DEFAULT 'OPEN', "
                + "created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP, "
                + "FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE SET NULL"
                + ") ENGINE=InnoDB DEFAULT CHARSET=utf8mb4";
        try (Statement st = conn.createStatement()) {
            st.executeUpdate(ddl);
            addColumnIfMissing(conn, st, "admin_suggestion", "TEXT NULL AFTER bot_reply");
            addColumnIfMissing(conn, st, "suggestion_by", "VARCHAR(100) NULL AFTER admin_suggestion");
            addColumnIfMissing(conn, st, "suggested_at", "TIMESTAMP NULL AFTER suggestion_by");
            addColumnIfMissing(conn, st, "status", "VARCHAR(20) DEFAULT 'OPEN' AFTER suggested_at");
            tableVerified = true;
        } catch (SQLException e) {
            System.err.println("[ChatLogDAOImpl] ensureTableExists warning: " + e.getMessage());
        }
    }

    private void addColumnIfMissing(Connection conn, Statement st, String colName, String colDef) {
        String checkSql = "SELECT 1 FROM information_schema.COLUMNS "
                + "WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'chat_logs' AND COLUMN_NAME = ?";
        try (PreparedStatement ps = conn.prepareStatement(checkSql)) {
            ps.setString(1, colName);
            try (ResultSet rs = ps.executeQuery()) {
                if (!rs.next()) {
                    st.executeUpdate("ALTER TABLE chat_logs ADD COLUMN " + colName + " " + colDef);
                }
            }
        } catch (SQLException ignored) {
        }
    }

    public boolean saveChatLog(Integer userId, String visitorLabel, String userMessage, String botReply) {
        String sql = "INSERT INTO chat_logs (user_id, visitor_label, user_message, bot_reply, status) VALUES (?, ?, ?, ?, 'OPEN')";
        try (Connection conn = DBConnection.getConnection()) {
            ensureTableExists(conn);
            try (PreparedStatement ps = conn.prepareStatement(sql)) {
                if (userId != null && userId > 0) {
                    ps.setInt(1, userId);
                } else {
                    ps.setNull(1, Types.INTEGER);
                }
                ps.setString(2, visitorLabel != null ? visitorLabel : "Guest Visitor");
                ps.setString(3, userMessage);
                ps.setString(4, botReply);
                return ps.executeUpdate() > 0;
            }
        } catch (SQLException e) {
            System.err.println("[ChatLogDAOImpl] saveChatLog error: " + e.getMessage());
            return false;
        }
    }

    public List<ChatLog> getRecentChatLogs(int limit) {
        List<ChatLog> list = new ArrayList<>();
        String sql = "SELECT c.*, u.email AS user_email FROM chat_logs c "
                + "LEFT JOIN users u ON c.user_id = u.user_id "
                + "ORDER BY c.created_at DESC LIMIT ?";
        try (Connection conn = DBConnection.getConnection()) {
            ensureTableExists(conn);
            try (PreparedStatement ps = conn.prepareStatement(sql)) {
                ps.setInt(1, limit);
                try (ResultSet rs = ps.executeQuery()) {
                    while (rs.next()) {
                        ChatLog log = new ChatLog();
                        log.setChatId(rs.getInt("chat_id"));
                        int uid = rs.getInt("user_id");
                        log.setUserId(rs.wasNull() ? null : uid);
                        log.setVisitorLabel(rs.getString("visitor_label"));
                        log.setUserEmail(rs.getString("user_email"));
                        log.setUserMessage(rs.getString("user_message"));
                        log.setBotReply(rs.getString("bot_reply"));
                        log.setAdminSuggestion(rs.getString("admin_suggestion"));
                        log.setSuggestionBy(rs.getString("suggestion_by"));
                        log.setSuggestedAt(rs.getTimestamp("suggested_at"));
                        log.setStatus(rs.getString("status"));
                        log.setCreatedAt(rs.getTimestamp("created_at"));
                        list.add(log);
                    }
                }
            }
        } catch (SQLException e) {
            System.err.println("[ChatLogDAOImpl] getRecentChatLogs error: " + e.getMessage());
        }
        return list;
    }

    public boolean saveAdminSuggestion(int chatId, String suggestion, String adminName) {
        String sql = "UPDATE chat_logs SET admin_suggestion = ?, suggestion_by = ?, suggested_at = CURRENT_TIMESTAMP, status = 'SUGGESTED' WHERE chat_id = ?";
        try (Connection conn = DBConnection.getConnection()) {
            ensureTableExists(conn);
            try (PreparedStatement ps = conn.prepareStatement(sql)) {
                ps.setString(1, suggestion);
                ps.setString(2, adminName != null ? adminName : "System Administrator");
                ps.setInt(3, chatId);
                return ps.executeUpdate() > 0;
            }
        } catch (SQLException e) {
            System.err.println("[ChatLogDAOImpl] saveAdminSuggestion error: " + e.getMessage());
            return false;
        }
    }
}
