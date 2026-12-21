package com.plantdisease.model;

import java.sql.Timestamp;

public class ChatLog {
    private int chatId;
    private Integer userId;
    private String visitorLabel;
    private String userEmail;
    private String userMessage;
    private String botReply;
    private String adminSuggestion;
    private String suggestionBy;
    private Timestamp suggestedAt;
    private String status;
    private Timestamp createdAt;

    public ChatLog() {
    }

    public int getChatId() {
        return chatId;
    }

    public void setChatId(int chatId) {
        this.chatId = chatId;
    }

    public Integer getUserId() {
        return userId;
    }

    public void setUserId(Integer userId) {
        this.userId = userId;
    }

    public String getVisitorLabel() {
        return visitorLabel;
    }

    public void setVisitorLabel(String visitorLabel) {
        this.visitorLabel = visitorLabel;
    }

    public String getUserEmail() {
        return userEmail;
    }

    public void setUserEmail(String userEmail) {
        this.userEmail = userEmail;
    }

    public String getUserMessage() {
        return userMessage;
    }

    public void setUserMessage(String userMessage) {
        this.userMessage = userMessage;
    }

    public String getBotReply() {
        return botReply;
    }

    public void setBotReply(String botReply) {
        this.botReply = botReply;
    }

    public String getAdminSuggestion() {
        return adminSuggestion;
    }

    public void setAdminSuggestion(String adminSuggestion) {
        this.adminSuggestion = adminSuggestion;
    }

    public String getSuggestionBy() {
        return suggestionBy;
    }

    public void setSuggestionBy(String suggestionBy) {
        this.suggestionBy = suggestionBy;
    }

    public Timestamp getSuggestedAt() {
        return suggestedAt;
    }

    public void setSuggestedAt(Timestamp suggestedAt) {
        this.suggestedAt = suggestedAt;
    }

    public String getStatus() {
        return status;
    }

    public void setStatus(String status) {
        this.status = status;
    }

    public Timestamp getCreatedAt() {
        return createdAt;
    }

    public void setCreatedAt(Timestamp createdAt) {
        this.createdAt = createdAt;
    }
}
