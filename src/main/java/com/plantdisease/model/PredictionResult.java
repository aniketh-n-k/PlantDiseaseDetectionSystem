package com.plantdisease.model;

public class PredictionResult {
    private boolean success;
    private String crop;
    private String disease;
    private double confidence;
    private String errorMessage;

    public PredictionResult() {
    }

    public PredictionResult(boolean success, String crop, String disease, double confidence, String errorMessage) {
        this.success = success;
        this.crop = crop;
        this.disease = disease;
        this.confidence = confidence;
        this.errorMessage = errorMessage;
    }

    public boolean isSuccess() {
        return success;
    }

    public void setSuccess(boolean success) {
        this.success = success;
    }

    public String getCrop() {
        return crop;
    }

    public void setCrop(String crop) {
        this.crop = crop;
    }

    public String getDisease() {
        return disease;
    }

    public void setDisease(String disease) {
        this.disease = disease;
    }

    public double getConfidence() {
        return confidence;
    }

    public void setConfidence(double confidence) {
        this.confidence = confidence;
    }

    public String getErrorMessage() {
        return errorMessage;
    }

    public void setErrorMessage(String errorMessage) {
        this.errorMessage = errorMessage;
    }

    public String getFormattedConfidence() {
        return String.format("%.2f", confidence);
    }
}
