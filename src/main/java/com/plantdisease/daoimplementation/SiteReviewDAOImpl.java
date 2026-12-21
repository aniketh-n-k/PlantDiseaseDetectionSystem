package com.plantdisease.daoimplementation;

import com.plantdisease.model.SiteReview;
import com.plantdisease.util.DBConnection;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

/**
 * DAO for public website reviews shown on both User and Admin pages.
 */
public class SiteReviewDAOImpl {

    private static volatile boolean tableVerified = false;

    private void ensureTableExists(Connection conn) {
        if (tableVerified) {
            return;
        }
        String ddl = "CREATE TABLE IF NOT EXISTS site_reviews ("
                + "review_id INT PRIMARY KEY AUTO_INCREMENT, "
                + "user_id INT NULL, "
                + "reviewer_name VARCHAR(100) DEFAULT 'Farmer Visitor', "
                + "reviewer_email VARCHAR(100) NULL, "
                + "rating INT NOT NULL, "
                + "review_text TEXT NOT NULL, "
                + "created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP, "
                + "FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE SET NULL"
                + ") ENGINE=InnoDB DEFAULT CHARSET=utf8mb4";
        try (Statement st = conn.createStatement()) {
            st.executeUpdate(ddl);
            tableVerified = true;
        } catch (SQLException e) {
            System.err.println("[SiteReviewDAOImpl] ensureTableExists warning: " + e.getMessage());
        }
    }

    public boolean saveReview(SiteReview r) {
        String sql = "INSERT INTO site_reviews (user_id, reviewer_name, reviewer_email, rating, review_text) "
                + "VALUES (?, ?, ?, ?, ?)";
        try (Connection conn = DBConnection.getConnection()) {
            ensureTableExists(conn);
            try (PreparedStatement ps = conn.prepareStatement(sql)) {
                if (r.getUserId() != null && r.getUserId() > 0) {
                    ps.setInt(1, r.getUserId());
                } else {
                    ps.setNull(1, Types.INTEGER);
                }
                String name = r.getReviewerName() != null && !r.getReviewerName().trim().isEmpty()
                        ? r.getReviewerName().trim() : "Farmer Visitor";
                if (name.length() > 100) {
                    name = name.substring(0, 100);
                }
                ps.setString(2, name);
                ps.setString(3, r.getReviewerEmail());
                int rating = Math.max(1, Math.min(5, r.getRating()));
                ps.setInt(4, rating);
                ps.setString(5, r.getReviewText().trim());
                return ps.executeUpdate() > 0;
            }
        } catch (SQLException e) {
            System.err.println("[SiteReviewDAOImpl] saveReview error: " + e.getMessage());
            return false;
        }
    }

    public List<SiteReview> getRecentReviews(int limit) {
        List<SiteReview> list = new ArrayList<>();
        String sql = "SELECT * FROM site_reviews ORDER BY created_at DESC LIMIT ?";
        try (Connection conn = DBConnection.getConnection()) {
            ensureTableExists(conn);
            try (PreparedStatement ps = conn.prepareStatement(sql)) {
                ps.setInt(1, limit);
                try (ResultSet rs = ps.executeQuery()) {
                    while (rs.next()) {
                        SiteReview r = new SiteReview();
                        r.setReviewId(rs.getInt("review_id"));
                        int uid = rs.getInt("user_id");
                        r.setUserId(rs.wasNull() ? null : uid);
                        r.setReviewerName(rs.getString("reviewer_name"));
                        r.setReviewerEmail(rs.getString("reviewer_email"));
                        r.setRating(rs.getInt("rating"));
                        r.setReviewText(rs.getString("review_text"));
                        r.setCreatedAt(rs.getTimestamp("created_at"));
                        list.add(r);
                    }
                }
            }
        } catch (SQLException e) {
            System.err.println("[SiteReviewDAOImpl] getRecentReviews error: " + e.getMessage());
        }
        return list;
    }

    public double getAverageRating() {
        String sql = "SELECT COALESCE(AVG(rating), 0) FROM site_reviews";
        try (Connection conn = DBConnection.getConnection()) {
            ensureTableExists(conn);
            try (PreparedStatement ps = conn.prepareStatement(sql);
                 ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return rs.getDouble(1);
                }
            }
        } catch (SQLException ignored) {
        }
        return 0.0;
    }

    public int getTotalReviewCount() {
        String sql = "SELECT COUNT(*) FROM site_reviews";
        try (Connection conn = DBConnection.getConnection()) {
            ensureTableExists(conn);
            try (PreparedStatement ps = conn.prepareStatement(sql);
                 ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return rs.getInt(1);
                }
            }
        } catch (SQLException ignored) {
        }
        return 0;
    }

    public boolean deleteReview(int reviewId) {
        String sql = "DELETE FROM site_reviews WHERE review_id = ?";
        try (Connection conn = DBConnection.getConnection()) {
            ensureTableExists(conn);
            try (PreparedStatement ps = conn.prepareStatement(sql)) {
                ps.setInt(1, reviewId);
                return ps.executeUpdate() > 0;
            }
        } catch (SQLException e) {
            System.err.println("[SiteReviewDAOImpl] deleteReview error: " + e.getMessage());
            return false;
        }
    }
}
