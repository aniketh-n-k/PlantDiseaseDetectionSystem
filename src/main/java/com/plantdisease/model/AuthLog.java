package com.plantdisease.model;

import java.sql.Timestamp;

public class AuthLog {
    private int logId;
    private Integer userId;
    private String userName;
    private String email;
    private String role;
    private String eventType;
    private String ipAddress;
    private String userAgent;
    private Timestamp eventTime;

    public AuthLog() {
    }

    public AuthLog(Integer userId, String userName, String email, String role,
                   String eventType, String ipAddress, String userAgent) {
        this.userId = userId;
        this.userName = userName;
        this.email = email;
        this.role = role;
        this.eventType = eventType;
        this.ipAddress = ipAddress;
        this.userAgent = userAgent;
    }

    public int getLogId() {
        return logId;
    }

    public void setLogId(int logId) {
        this.logId = logId;
    }

    public Integer getUserId() {
        return userId;
    }

    public void setUserId(Integer userId) {
        this.userId = userId;
    }

    public String getUserName() {
        return userName;
    }

    public void setUserName(String userName) {
        this.userName = userName;
    }

    public String getEmail() {
        return email;
    }

    public void setEmail(String email) {
        this.email = email;
    }

    public String getRole() {
        return role;
    }

    public void setRole(String role) {
        this.role = role;
    }

    public String getEventType() {
        return eventType;
    }

    public void setEventType(String eventType) {
        this.eventType = eventType;
    }

    public String getIpAddress() {
        return ipAddress;
    }

    public void setIpAddress(String ipAddress) {
        this.ipAddress = ipAddress;
    }

    public String getUserAgent() {
        return userAgent;
    }

    public void setUserAgent(String userAgent) {
        this.userAgent = userAgent;
    }

    public Timestamp getEventTime() {
        return eventTime;
    }

    public void setEventTime(Timestamp eventTime) {
        this.eventTime = eventTime;
    }
}
