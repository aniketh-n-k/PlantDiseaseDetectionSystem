package com.plantdisease.util;

import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.security.NoSuchAlgorithmException;

/**
 * Utility for password hashing and validation using SHA-256.
 * Beginner-friendly, robust, and requires zero external JAR dependencies.
 */
public class PasswordUtil {

    /**
     * Hashes a plain-text password using SHA-256.
     * @param password Plain-text password
     * @return Hexadecimal SHA-256 hash string
     */
    public static String hashPassword(String password) {
        if (password == null || password.trim().isEmpty()) {
            return "";
        }
        try {
            MessageDigest md = MessageDigest.getInstance("SHA-256");
            byte[] hashBytes = md.digest(password.getBytes(StandardCharsets.UTF_8));
            StringBuilder sb = new StringBuilder();
            for (byte b : hashBytes) {
                sb.append(String.format("%02x", b));
            }
            return sb.toString();
        } catch (NoSuchAlgorithmException e) {
            throw new RuntimeException("SHA-256 algorithm not available in current JRE", e);
        }
    }

    /**
     * Checks if a plain password matches the stored SHA-256 hash.
     * @param plainPassword Raw password entered by user
     * @param storedHash Hashed password stored in database
     * @return true if matches, false otherwise
     */
    public static boolean checkPassword(String plainPassword, String storedHash) {
        if (plainPassword == null || storedHash == null) {
            return false;
        }
        String calculated = hashPassword(plainPassword);
        return calculated.equalsIgnoreCase(storedHash);
    }
}
