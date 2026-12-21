package com.plantdisease.daoimplementation;

import com.plantdisease.dao.AuthLogDAO;
import com.plantdisease.model.AuthLog;
import com.plantdisease.util.DBConnection;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class AuthLogDAOImpl implements AuthLogDAO {

    private static volatile boolean tableVerified = false;

    private void ensureTableExists(Connection conn) {
        if (tableVerified) {
            return;
        }
        String ddl = "CREATE TABLE IF NOT EXISTS auth_logs ("
                + "log_id INT PRIMARY KEY AUTO_INCREMENT, "
                + "user_id INT NULL, "
                + "user_name VARCHAR(100), "
                + "email VARCHAR(100) NOT NULL, "
                + "role VARCHAR(20), "
                + "event_type VARCHAR(20) NOT NULL, "
                + "ip_address VARCHAR(45), "
                + "user_agent VARCHAR(255), "
                + "event_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP, "
                + "FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE SET NULL"
                + ") ENGINE=InnoDB DEFAULT CHARSET=utf8mb4";
        try (Statement st = conn.createStatement()) {
            st.executeUpdate(ddl);
            tableVerified = true;
        } catch (SQLException e) {
            System.err.println("[AuthLogDAOImpl] ensureTableExists warning: " + e.getMessage());
        }
    }

    @Override
    public boolean logAuthEvent(AuthLog log) {
        String sql = "INSERT INTO auth_logs (user_id, user_name, email, role, event_type, ip_address, user_agent) "
                + "VALUES (?, ?, ?, ?, ?, ?, ?)";
        try (Connection conn = DBConnection.getConnection()) {
            ensureTableExists(conn);
            try (PreparedStatement ps = conn.prepareStatement(sql)) {
                if (log.getUserId() != null && log.getUserId() > 0) {
                    ps.setInt(1, log.getUserId());
                } else {
                    ps.setNull(1, Types.INTEGER);
                }
                ps.setString(2, truncate(log.getUserName(), 100));
                ps.setString(3, truncate(log.getEmail(), 100));
                ps.setString(4, truncate(log.getRole(), 20));
                ps.setString(5, truncate(log.getEventType(), 20));
                ps.setString(6, truncate(log.getIpAddress(), 45));
                ps.setString(7, truncate(log.getUserAgent(), 255));
                return ps.executeUpdate() > 0;
            }
        } catch (SQLException e) {
            System.err.println("[AuthLogDAOImpl] logAuthEvent error: " + e.getMessage());
            return false;
        }
    }

    @Override
    public List<AuthLog> getRecentAuthLogs(int limit) {
        List<AuthLog> list = new ArrayList<>();
        String sql = "SELECT * FROM auth_logs ORDER BY event_time DESC LIMIT ?";
        try (Connection conn = DBConnection.getConnection()) {
            ensureTableExists(conn);
            try (PreparedStatement ps = conn.prepareStatement(sql)) {
                ps.setInt(1, limit);
                try (ResultSet rs = ps.executeQuery()) {
                    while (rs.next()) {
                        list.add(mapRow(rs));
                    }
                }
            }
        } catch (SQLException e) {
            System.err.println("[AuthLogDAOImpl] getRecentAuthLogs error: " + e.getMessage());
        }
        return list;
    }

    @Override
    public List<AuthLog> getAuthLogsByUserId(int userId) {
        List<AuthLog> list = new ArrayList<>();
        String sql = "SELECT * FROM auth_logs WHERE user_id = ? ORDER BY event_time DESC LIMIT 20";
        try (Connection conn = DBConnection.getConnection()) {
            ensureTableExists(conn);
            try (PreparedStatement ps = conn.prepareStatement(sql)) {
                ps.setInt(1, userId);
                try (ResultSet rs = ps.executeQuery()) {
                    while (rs.next()) {
                        list.add(mapRow(rs));
                    }
                }
            }
        } catch (SQLException e) {
            System.err.println("[AuthLogDAOImpl] getAuthLogsByUserId error: " + e.getMessage());
        }
        return list;
    }

    private AuthLog mapRow(ResultSet rs) throws SQLException {
        AuthLog log = new AuthLog();
        log.setLogId(rs.getInt("log_id"));
        int uid = rs.getInt("user_id");
        log.setUserId(rs.wasNull() ? null : uid);
        log.setUserName(rs.getString("user_name"));
        log.setEmail(rs.getString("email"));
        log.setRole(rs.getString("role"));
        log.setEventType(rs.getString("event_type"));
        log.setIpAddress(rs.getString("ip_address"));
        log.setUserAgent(rs.getString("user_agent"));
        log.setEventTime(rs.getTimestamp("event_time"));
        return log;
    }

    private String truncate(String val, int maxLen) {
        if (val == null) return "";
        return val.length() > maxLen ? val.substring(0, maxLen) : val;
    }
}
