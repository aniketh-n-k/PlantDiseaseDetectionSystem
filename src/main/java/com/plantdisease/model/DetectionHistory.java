package com.plantdisease.model;

import java.sql.Timestamp;

public class DetectionHistory {
    private int detectionId;
    private int userId;
    private String userName; // Optional join field for admin view
    private String visitorName; // Name for guest visitors or registered user
    private String scanSource;  // FILE_UPLOAD or MOBILE_SCANNER
    private String ipAddress;
    private String cropName;
    private String diseaseName;
    private double confidence;
    private String imagePath;
    private Timestamp detectedAt;

    public DetectionHistory() {
    }

    public DetectionHistory(int detectionId, int userId, String cropName, String diseaseName, double confidence, String imagePath, Timestamp detectedAt) {
        this.detectionId = detectionId;
        this.userId = userId;
        this.cropName = cropName;
        this.diseaseName = diseaseName;
        this.confidence = confidence;
        this.imagePath = imagePath;
        this.detectedAt = detectedAt;
    }

    public int getDetectionId() {
        return detectionId;
    }

    public void setDetectionId(int detectionId) {
        this.detectionId = detectionId;
    }

    public int getUserId() {
        return userId;
    }

    public void setUserId(int userId) {
        this.userId = userId;
    }

    public String getUserName() {
        return userName;
    }

    public void setUserName(String userName) {
        this.userName = userName;
    }

    public String getVisitorName() {
        return visitorName;
    }

    public void setVisitorName(String visitorName) {
        this.visitorName = visitorName;
    }

    public String getScanSource() {
        return scanSource;
    }

    public void setScanSource(String scanSource) {
        this.scanSource = scanSource;
    }

    public String getIpAddress() {
        return ipAddress;
    }

    public void setIpAddress(String ipAddress) {
        this.ipAddress = ipAddress;
    }

    public String getCropName() {
        return cropName;
    }

    public void setCropName(String cropName) {
        this.cropName = cropName;
    }

    public String getDiseaseName() {
        return diseaseName;
    }

    public void setDiseaseName(String diseaseName) {
        this.diseaseName = diseaseName;
    }

    public double getConfidence() {
        return confidence;
    }

    public void setConfidence(double confidence) {
        this.confidence = confidence;
    }

    public String getImagePath() {
        return imagePath;
    }

    public void setImagePath(String imagePath) {
        this.imagePath = imagePath;
    }

    public Timestamp getDetectedAt() {
        return detectedAt;
    }

    public void setDetectedAt(Timestamp detectedAt) {
        this.detectedAt = detectedAt;
    }

    public String getFormattedConfidence() {
        return String.format("%.2f", confidence);
    }
}
