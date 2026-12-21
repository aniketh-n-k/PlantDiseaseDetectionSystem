package com.plantdisease.daoimplementation;

import com.plantdisease.model.MedicineSuggestion;
import com.plantdisease.util.DBConnection;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

/**
 * DAO for user-submitted disease-related medicine suggestions (Admin-only visibility).
 */
public class MedicineSuggestionDAOImpl {

    private static volatile boolean tableVerified = false;

    private void ensureTableExists(Connection conn) {
        if (tableVerified) {
            return;
        }
        String ddl = "CREATE TABLE IF NOT EXISTS medicine_suggestions ("
                + "suggestion_id INT PRIMARY KEY AUTO_INCREMENT, "
                + "user_id INT NULL, "
                + "submitter_name VARCHAR(100) DEFAULT 'Guest Farmer', "
                + "submitter_email VARCHAR(100) NULL, "
                + "disease_name VARCHAR(120) NOT NULL, "
                + "medicine_name VARCHAR(150) NOT NULL, "
                + "opinion_text TEXT NOT NULL, "
                + "status VARCHAR(20) DEFAULT 'NEW', "
                + "admin_note TEXT NULL, "
                + "created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP, "
                + "FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE SET NULL"
                + ") ENGINE=InnoDB DEFAULT CHARSET=utf8mb4";
        try (Statement st = conn.createStatement()) {
            st.executeUpdate(ddl);
            tableVerified = true;
        } catch (SQLException e) {
            System.err.println("[MedicineSuggestionDAOImpl] ensureTableExists warning: " + e.getMessage());
        }
    }

    public boolean saveSuggestion(MedicineSuggestion s) {
        String sql = "INSERT INTO medicine_suggestions "
                + "(user_id, submitter_name, submitter_email, disease_name, medicine_name, opinion_text, status) "
                + "VALUES (?, ?, ?, ?, ?, ?, 'NEW')";
        try (Connection conn = DBConnection.getConnection()) {
            ensureTableExists(conn);
            try (PreparedStatement ps = conn.prepareStatement(sql)) {
                if (s.getUserId() != null && s.getUserId() > 0) {
                    ps.setInt(1, s.getUserId());
                } else {
                    ps.setNull(1, Types.INTEGER);
                }
                ps.setString(2, trimOrDefault(s.getSubmitterName(), "Guest Farmer", 100));
                ps.setString(3, trimOrDefault(s.getSubmitterEmail(), null, 100));
                ps.setString(4, trimOrDefault(s.getDiseaseName(), "General Crop Disease", 120));
                ps.setString(5, trimOrDefault(s.getMedicineName(), "", 150));
                ps.setString(6, s.getOpinionText());
                return ps.executeUpdate() > 0;
            }
        } catch (SQLException e) {
            System.err.println("[MedicineSuggestionDAOImpl] saveSuggestion error: " + e.getMessage());
            return false;
        }
    }

    public List<MedicineSuggestion> getAllSuggestions(int limit) {
        List<MedicineSuggestion> list = new ArrayList<>();
        String sql = "SELECT * FROM medicine_suggestions ORDER BY created_at DESC LIMIT ?";
        try (Connection conn = DBConnection.getConnection()) {
            ensureTableExists(conn);
            try (PreparedStatement ps = conn.prepareStatement(sql)) {
                ps.setInt(1, limit);
                try (ResultSet rs = ps.executeQuery()) {
                    while (rs.next()) {
                        MedicineSuggestion m = new MedicineSuggestion();
                        m.setSuggestionId(rs.getInt("suggestion_id"));
                        int uid = rs.getInt("user_id");
                        m.setUserId(rs.wasNull() ? null : uid);
                        m.setSubmitterName(rs.getString("submitter_name"));
                        m.setSubmitterEmail(rs.getString("submitter_email"));
                        m.setDiseaseName(rs.getString("disease_name"));
                        m.setMedicineName(rs.getString("medicine_name"));
                        m.setOpinionText(rs.getString("opinion_text"));
                        m.setStatus(rs.getString("status"));
                        m.setAdminNote(rs.getString("admin_note"));
                        m.setCreatedAt(rs.getTimestamp("created_at"));
                        list.add(m);
                    }
                }
            }
        } catch (SQLException e) {
            System.err.println("[MedicineSuggestionDAOImpl] getAllSuggestions error: " + e.getMessage());
        }
        return list;
    }

    public boolean updateAdminReview(int suggestionId, String status, String adminNote) {
        String sql = "UPDATE medicine_suggestions SET status = ?, admin_note = ? WHERE suggestion_id = ?";
        try (Connection conn = DBConnection.getConnection()) {
            ensureTableExists(conn);
            try (PreparedStatement ps = conn.prepareStatement(sql)) {
                ps.setString(1, trimOrDefault(status, "REVIEWED", 20));
                ps.setString(2, adminNote != null ? adminNote.trim() : "");
                ps.setInt(3, suggestionId);
                return ps.executeUpdate() > 0;
            }
        } catch (SQLException e) {
            System.err.println("[MedicineSuggestionDAOImpl] updateAdminReview error: " + e.getMessage());
            return false;
        }
    }

    private String trimOrDefault(String val, String fallback, int maxLen) {
        if (val == null || val.trim().isEmpty()) {
            return fallback;
        }
        String t = val.trim();
        return t.length() <= maxLen ? t : t.substring(0, maxLen);
    }
}
