package com.groundcollector.model;

public class FeedbackActivity {

    private Integer id;
    private Integer feedbackId;
    private Integer userId;
    private String username;
    private boolean adminAuthor;
    private String eventType;
    private String oldValue;
    private String newValue;
    private String comment;
    private boolean internal;
    private String createdAt;

    public Integer getId() {
        return id;
    }

    public void setId(Integer id) {
        this.id = id;
    }

    public Integer getFeedbackId() {
        return feedbackId;
    }

    public void setFeedbackId(Integer feedbackId) {
        this.feedbackId = feedbackId;
    }

    public Integer getUserId() {
        return userId;
    }

    public void setUserId(Integer userId) {
        this.userId = userId;
    }

    public String getUsername() {
        return username;
    }

    public void setUsername(String username) {
        this.username = username;
    }

    public boolean isAdminAuthor() {
        return adminAuthor;
    }

    public void setAdminAuthor(boolean adminAuthor) {
        this.adminAuthor = adminAuthor;
    }

    public String getEventType() {
        return eventType;
    }

    public void setEventType(String eventType) {
        this.eventType = eventType;
    }

    public String getOldValue() {
        return oldValue;
    }

    public void setOldValue(String oldValue) {
        this.oldValue = oldValue;
    }

    public String getNewValue() {
        return newValue;
    }

    public void setNewValue(String newValue) {
        this.newValue = newValue;
    }

    public String getComment() {
        return comment;
    }

    public void setComment(String comment) {
        this.comment = comment;
    }

    public boolean isInternal() {
        return internal;
    }

    public void setInternal(boolean internal) {
        this.internal = internal;
    }

    public String getCreatedAt() {
        return createdAt;
    }

    public void setCreatedAt(String createdAt) {
        this.createdAt = createdAt;
    }

    public String getOldStatusLabel() {
        return Feedback.formatStatusLabel(this.oldValue);
    }

    public String getOldStatusCssClass() {
        return Feedback.formatStatusCssClass(this.oldValue);
    }

    public String getNewStatusLabel() {
        return Feedback.formatStatusLabel(this.newValue);
    }

    public String getNewStatusCssClass() {
        return Feedback.formatStatusCssClass(this.newValue);
    }

    public String getOldCategoryLabel() {
        return Feedback.formatCategoryLabel(this.oldValue);
    }

    public String getNewCategoryLabel() {
        return Feedback.formatCategoryLabel(this.newValue);
    }
}
