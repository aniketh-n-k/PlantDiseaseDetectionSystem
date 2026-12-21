package com.plantdisease.daoimplementation;

import com.plantdisease.dao.DetectionDAO;
import com.plantdisease.model.DetectionHistory;
import com.plantdisease.util.DBConnection;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class DetectionDAOImpl implements DetectionDAO {

    private static volatile boolean schemaChecked = false;

    private void ensureSchemaSupportsGuestScans(Connection conn) {
        if (schemaChecked) {
            return;
        }
        try (Statement st = conn.createStatement()) {
            try {
                st.executeUpdate("ALTER TABLE detection_history MODIFY COLUMN user_id INT NULL");
            } catch (SQLException ignored) {
            }
            addColumnIfMissing(conn, st, "visitor_name", "VARCHAR(100) DEFAULT 'Registered User' AFTER user_id");
            addColumnIfMissing(conn, st, "scan_source", "VARCHAR(30) DEFAULT 'FILE_UPLOAD' AFTER visitor_name");
            addColumnIfMissing(conn, st, "ip_address", "VARCHAR(45) AFTER scan_source");
            schemaChecked = true;
        } catch (SQLException e) {
            System.err.println("[DetectionDAOImpl] schema check warning: " + e.getMessage());
        }
    }

    private void addColumnIfMissing(Connection conn, Statement st, String colName, String colDef) {
        String checkSql = "SELECT 1 FROM information_schema.COLUMNS "
                + "WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'detection_history' AND COLUMN_NAME = ?";
        try (PreparedStatement ps = conn.prepareStatement(checkSql)) {
            ps.setString(1, colName);
            try (ResultSet rs = ps.executeQuery()) {
                if (!rs.next()) {
                    st.executeUpdate("ALTER TABLE detection_history ADD COLUMN " + colName + " " + colDef);
                }
            }
        } catch (SQLException ignored) {
        }
    }

    @Override
    public boolean saveDetection(DetectionHistory history) {
        String sql = "INSERT INTO detection_history (user_id, visitor_name, scan_source, ip_address, crop_name, disease_name, confidence, image_path) "
                   + "VALUES (?, ?, ?, ?, ?, ?, ?, ?)";
        try (Connection conn = DBConnection.getConnection()) {
            ensureSchemaSupportsGuestScans(conn);
            try (PreparedStatement ps = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
                if (history.getUserId() > 0) {
                    ps.setInt(1, history.getUserId());
                } else {
                    ps.setNull(1, Types.INTEGER);
                }
                String vName = history.getVisitorName();
                if (vName == null || vName.trim().isEmpty()) {
                    vName = history.getUserId() > 0 ? "Registered User" : "Guest Visitor";
                }
                ps.setString(2, vName);
                ps.setString(3, history.getScanSource() != null ? history.getScanSource() : "FILE_UPLOAD");
                ps.setString(4, history.getIpAddress() != null ? history.getIpAddress() : "");
                ps.setString(5, history.getCropName());
                ps.setString(6, history.getDiseaseName());
                ps.setDouble(7, history.getConfidence());
                ps.setString(8, history.getImagePath());

                int rows = ps.executeUpdate();
                if (rows > 0) {
                    try (ResultSet generatedKeys = ps.getGeneratedKeys()) {
                        if (generatedKeys.next()) {
                            history.setDetectionId(generatedKeys.getInt(1));
                        }
                    }
                    return true;
                }
            }
        } catch (SQLException e) {
            System.err.println("[DetectionDAOImpl] saveDetection error: " + e.getMessage());
        }
        return false;
    }

    @Override
    public List<DetectionHistory> getHistoryByUserId(int userId) {
        List<DetectionHistory> list = new ArrayList<>();
        String sql = "SELECT * FROM detection_history WHERE user_id = ? ORDER BY detected_at DESC";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setInt(1, userId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    list.add(mapRowToHistory(rs));
                }
            }
        } catch (SQLException e) {
            System.err.println("[DetectionDAOImpl] getHistoryByUserId error: " + e.getMessage());
        }
        return list;
    }

    @Override
    public List<DetectionHistory> getAllDetections() {
        List<DetectionHistory> list = new ArrayList<>();
        String sql = "SELECT d.*, u.name AS user_name FROM detection_history d "
                   + "LEFT JOIN users u ON d.user_id = u.user_id "
                   + "ORDER BY d.detected_at DESC";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {

            while (rs.next()) {
                DetectionHistory h = mapRowToHistory(rs);
                h.setUserName(rs.getString("user_name"));
                list.add(h);
            }
        } catch (SQLException e) {
            System.err.println("[DetectionDAOImpl] getAllDetections error: " + e.getMessage());
        }
        return list;
    }

    @Override
    public List<DetectionHistory> getRecentDetections(int limit) {
        List<DetectionHistory> list = new ArrayList<>();
        String sql = "SELECT d.*, u.name AS user_name FROM detection_history d "
                   + "LEFT JOIN users u ON d.user_id = u.user_id "
                   + "ORDER BY d.detected_at DESC LIMIT ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setInt(1, limit);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    DetectionHistory h = mapRowToHistory(rs);
                    h.setUserName(rs.getString("user_name"));
                    list.add(h);
                }
            }
        } catch (SQLException e) {
            System.err.println("[DetectionDAOImpl] getRecentDetections error: " + e.getMessage());
        }
        return list;
    }

    @Override
    public DetectionHistory getDetectionById(int detectionId) {
        String sql = "SELECT d.*, u.name AS user_name FROM detection_history d "
                   + "LEFT JOIN users u ON d.user_id = u.user_id "
                   + "WHERE d.detection_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setInt(1, detectionId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    DetectionHistory h = mapRowToHistory(rs);
                    h.setUserName(rs.getString("user_name"));
                    return h;
                }
            }
        } catch (SQLException e) {
            System.err.println("[DetectionDAOImpl] getDetectionById error: " + e.getMessage());
        }
        return null;
    }

    @Override
    public int getTotalDetectionsCount() {
        String sql = "SELECT COUNT(*) FROM detection_history";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {

            if (rs.next()) {
                return rs.getInt(1);
            }
        } catch (SQLException e) {
            System.err.println("[DetectionDAOImpl] getTotalDetectionsCount error: " + e.getMessage());
        }
        return 0;
    }

    @Override
    public int getUserDetectionsCount(int userId) {
        String sql = "SELECT COUNT(*) FROM detection_history WHERE user_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setInt(1, userId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return rs.getInt(1);
                }
            }
        } catch (SQLException e) {
            System.err.println("[DetectionDAOImpl] getUserDetectionsCount error: " + e.getMessage());
        }
        return 0;
    }

    @Override
    public boolean deleteDetection(int detectionId) {
        String sql = "DELETE FROM detection_history WHERE detection_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setInt(1, detectionId);
            int rows = ps.executeUpdate();
            return rows > 0;
        } catch (SQLException e) {
            System.err.println("[DetectionDAOImpl] deleteDetection error: " + e.getMessage());
            return false;
        }
    }

    private DetectionHistory mapRowToHistory(ResultSet rs) throws SQLException {
        DetectionHistory h = new DetectionHistory();
        h.setDetectionId(rs.getInt("detection_id"));
        int uid = rs.getInt("user_id");
        h.setUserId(rs.wasNull() ? 0 : uid);
        try {
            h.setVisitorName(rs.getString("visitor_name"));
        } catch (SQLException ignored) {
        }
        try {
            h.setScanSource(rs.getString("scan_source"));
        } catch (SQLException ignored) {
        }
        try {
            h.setIpAddress(rs.getString("ip_address"));
        } catch (SQLException ignored) {
        }
        h.setCropName(rs.getString("crop_name"));
        h.setDiseaseName(rs.getString("disease_name"));
        h.setConfidence(rs.getDouble("confidence"));
        h.setImagePath(rs.getString("image_path"));
        h.setDetectedAt(rs.getTimestamp("detected_at"));
        return h;
    }
}
