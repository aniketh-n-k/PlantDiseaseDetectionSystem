package com.plantdisease.daoimplementation;

import com.plantdisease.model.VisitLog;
import com.plantdisease.util.DBConnection;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class VisitLogDAOImpl {

    private static volatile boolean tableVerified = false;

    private void ensureTableExists(Connection conn) {
        if (tableVerified) {
            return;
        }
        String ddl = "CREATE TABLE IF NOT EXISTS visit_logs ("
                + "visit_id INT PRIMARY KEY AUTO_INCREMENT, "
                + "user_id INT NULL, "
                + "visitor_name VARCHAR(100) DEFAULT 'Guest Visitor', "
                + "visitor_email VARCHAR(100) NULL, "
                + "page_name VARCHAR(60) NOT NULL, "
                + "viewed_topic VARCHAR(150) NULL, "
                + "ip_address VARCHAR(45), "
                + "viewed_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP, "
                + "FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE SET NULL"
                + ") ENGINE=InnoDB DEFAULT CHARSET=utf8mb4";
        try (Statement st = conn.createStatement()) {
            st.executeUpdate(ddl);
            tableVerified = true;
        } catch (SQLException e) {
            System.err.println("[VisitLogDAOImpl] ensureTableExists warning: " + e.getMessage());
        }
    }

    public boolean logVisit(VisitLog visit) {
        String sql = "INSERT INTO visit_logs (user_id, visitor_name, visitor_email, page_name, viewed_topic, ip_address) "
                + "VALUES (?, ?, ?, ?, ?, ?)";
        try (Connection conn = DBConnection.getConnection()) {
            ensureTableExists(conn);
            try (PreparedStatement ps = conn.prepareStatement(sql)) {
                if (visit.getUserId() != null && visit.getUserId() > 0) {
                    ps.setInt(1, visit.getUserId());
                } else {
                    ps.setNull(1, Types.INTEGER);
                }
                ps.setString(2, truncate(visit.getVisitorName(), 100));
                ps.setString(3, truncate(visit.getVisitorEmail(), 100));
                ps.setString(4, truncate(visit.getPageName(), 60));
                ps.setString(5, truncate(visit.getViewedTopic(), 150));
                ps.setString(6, truncate(visit.getIpAddress(), 45));
                return ps.executeUpdate() > 0;
            }
        } catch (SQLException e) {
            System.err.println("[VisitLogDAOImpl] logVisit error: " + e.getMessage());
            return false;
        }
    }

    public List<VisitLog> getRecentVisits(int limit) {
        List<VisitLog> list = new ArrayList<>();
        String sql = "SELECT * FROM visit_logs ORDER BY viewed_at DESC LIMIT ?";
        try (Connection conn = DBConnection.getConnection()) {
            ensureTableExists(conn);
            try (PreparedStatement ps = conn.prepareStatement(sql)) {
                ps.setInt(1, limit);
                try (ResultSet rs = ps.executeQuery()) {
                    while (rs.next()) {
                        VisitLog v = new VisitLog();
                        v.setVisitId(rs.getInt("visit_id"));
                        int uid = rs.getInt("user_id");
                        v.setUserId(rs.wasNull() ? null : uid);
                        v.setVisitorName(rs.getString("visitor_name"));
                        v.setVisitorEmail(rs.getString("visitor_email"));
                        v.setPageName(rs.getString("page_name"));
                        v.setViewedTopic(rs.getString("viewed_topic"));
                        v.setIpAddress(rs.getString("ip_address"));
                        v.setViewedAt(rs.getTimestamp("viewed_at"));
                        list.add(v);
                    }
                }
            }
        } catch (SQLException e) {
            System.err.println("[VisitLogDAOImpl] getRecentVisits error: " + e.getMessage());
        }
        return list;
    }

    private String truncate(String val, int maxLen) {
        if (val == null) return "";
        return val.length() > maxLen ? val.substring(0, maxLen) : val;
    }
}
