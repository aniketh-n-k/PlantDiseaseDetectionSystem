package com.plantdisease.util;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;

/**
 * Utility class for establishing and managing MySQL database connections.
 * Implements the Singleton pattern for JDBC connectivity.
 */
public class DBConnection {

    // Database Configuration Parameters (supports JVM -D properties and cloud env vars including Railway MYSQL*)
    private static final String DB_HOST = resolveConfig("db.host", "DB_HOST", "MYSQLHOST", "localhost");
    private static final String DB_PORT = resolveConfig("db.port", "DB_PORT", "MYSQLPORT", "3306");
    private static final String DB_NAME = resolveConfig("db.name", "DB_NAME", "MYSQLDATABASE", "plant_disease_db");
    private static final String DB_USER = resolveConfig("db.user", "DB_USER", "MYSQLUSER", "root");
    private static final String DB_PASS = resolveConfig("db.pass", "DB_PASS", "MYSQLPASSWORD", "password");
    private static final String DB_SSL  = resolveConfig("db.ssl", "DB_SSL", "MYSQL_SSL", "false");

    private static final String DB_URL = "jdbc:mysql://" + DB_HOST + ":" + DB_PORT + "/" + DB_NAME
            + "?useSSL=" + ("true".equalsIgnoreCase(DB_SSL) ? "true" : "false")
            + "&allowPublicKeyRetrieval=true&serverTimezone=UTC&characterEncoding=UTF-8";

    private static String resolveConfig(String propKey, String envKey1, String envKey2, String fallback) {
        String prop = System.getProperty(propKey);
        if (prop != null && !prop.trim().isEmpty()) {
            return prop.trim();
        }
        String env1 = System.getenv(envKey1);
        if (env1 != null && !env1.trim().isEmpty()) {
            return env1.trim();
        }
        String env2 = System.getenv(envKey2);
        if (env2 != null && !env2.trim().isEmpty()) {
            return env2.trim();
        }
        return fallback;
    }

    static {
        try {
            // Load MySQL JDBC Driver
            Class.forName("com.mysql.cj.jdbc.Driver");
        } catch (ClassNotFoundException e) {
            System.err.println("[DBConnection] MySQL JDBC Driver not found: " + e.getMessage());
        }
    }

    /**
     * Obtains a new active connection to the database.
     * @return Connection object
     * @throws SQLException if a database access error occurs
     */
    public static Connection getConnection() throws SQLException {
        try {
            return DriverManager.getConnection(DB_URL, DB_USER, DB_PASS);
        } catch (SQLException e) {
            // Provide informative troubleshooting advice for students
            System.err.println("[DBConnection] Connection failed. URL=" + DB_URL + ", USER=" + DB_USER);
            System.err.println("[DBConnection] Error: " + e.getMessage());
            throw e;
        }
    }

    /**
     * Safely closes a Connection object.
     * @param conn Connection to close
     */
    public static void closeConnection(Connection conn) {
        if (conn != null) {
            try {
                conn.close();
            } catch (SQLException e) {
                System.err.println("[DBConnection] Error closing connection: " + e.getMessage());
            }
        }
    }
}
