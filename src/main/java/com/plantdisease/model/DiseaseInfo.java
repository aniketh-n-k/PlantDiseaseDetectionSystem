package com.plantdisease.model;

import java.sql.Timestamp;

public class DiseaseInfo {
    private int diseaseId;
    private String cropName;
    private String diseaseName;
    private String symptoms;
    private String prevention;
    private String management;
    private Timestamp createdAt;

    public DiseaseInfo() {
    }

    public DiseaseInfo(int diseaseId, String cropName, String diseaseName, String symptoms, String prevention, String management, Timestamp createdAt) {
        this.diseaseId = diseaseId;
        this.cropName = cropName;
        this.diseaseName = diseaseName;
        this.symptoms = symptoms;
        this.prevention = prevention;
        this.management = management;
        this.createdAt = createdAt;
    }

    public int getDiseaseId() {
        return diseaseId;
    }

    public void setDiseaseId(int diseaseId) {
        this.diseaseId = diseaseId;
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

    public String getSymptoms() {
        return symptoms;
    }

    public void setSymptoms(String symptoms) {
        this.symptoms = symptoms;
    }

    public String getPrevention() {
        return prevention;
    }

    public void setPrevention(String prevention) {
        this.prevention = prevention;
    }

    public String getManagement() {
        return management;
    }

    public void setManagement(String management) {
        this.management = management;
    }

    public Timestamp getCreatedAt() {
        return createdAt;
    }

    public void setCreatedAt(Timestamp createdAt) {
        this.createdAt = createdAt;
    }
}
