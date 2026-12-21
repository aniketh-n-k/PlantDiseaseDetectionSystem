package com.plantdisease.model;

import java.sql.Timestamp;

public class VisitLog {
    private int visitId;
    private Integer userId;
    private String visitorName;
    private String visitorEmail;
    private String pageName;
    private String viewedTopic;
    private String ipAddress;
    private Timestamp viewedAt;

    public VisitLog() {
    }

    public VisitLog(Integer userId, String visitorName, String visitorEmail,
                    String pageName, String viewedTopic, String ipAddress) {
        this.userId = userId;
        this.visitorName = visitorName;
        this.visitorEmail = visitorEmail;
        this.pageName = pageName;
        this.viewedTopic = viewedTopic;
        this.ipAddress = ipAddress;
    }

    public int getVisitId() {
        return visitId;
    }

    public void setVisitId(int visitId) {
        this.visitId = visitId;
    }

    public Integer getUserId() {
        return userId;
    }

    public void setUserId(Integer userId) {
        this.userId = userId;
    }

    public String getVisitorName() {
        return visitorName;
    }

    public void setVisitorName(String visitorName) {
        this.visitorName = visitorName;
    }

    public String getVisitorEmail() {
        return visitorEmail;
    }

    public void setVisitorEmail(String visitorEmail) {
        this.visitorEmail = visitorEmail;
    }

    public String getPageName() {
        return pageName;
    }

    public void setPageName(String pageName) {
        this.pageName = pageName;
    }

    public String getViewedTopic() {
        return viewedTopic;
    }

    public void setViewedTopic(String viewedTopic) {
        this.viewedTopic = viewedTopic;
    }

    public String getIpAddress() {
        return ipAddress;
    }

    public void setIpAddress(String ipAddress) {
        this.ipAddress = ipAddress;
    }

    public Timestamp getViewedAt() {
        return viewedAt;
    }

    public void setViewedAt(Timestamp viewedAt) {
        this.viewedAt = viewedAt;
    }
}
