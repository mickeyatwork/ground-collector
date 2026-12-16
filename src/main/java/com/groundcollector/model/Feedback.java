package com.groundcollector.model;

public class Feedback {

    private Integer id;
    private Integer userId;
    private String username;
    private String category;
    private String title;
    private String description;
    private String area;
    private String status;
    private String adminNotes;
    private boolean locked;
    private int commentCount;
    private String createdAt;
    private String createdSortKey;

    public Integer getId() {
        return id;
    }

    public void setId(Integer id) {
        this.id = id;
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

    public String getCategory() {
        return category;
    }

    public void setCategory(String category) {
        this.category = category;
    }

    public String getTitle() {
        return title;
    }

    public void setTitle(String title) {
        this.title = title;
    }

    public String getDescription() {
        return description;
    }

    public void setDescription(String description) {
        this.description = description;
    }

    public String getArea() {
        return area;
    }

    public void setArea(String area) {
        this.area = area;
    }

    public String getStatus() {
        return status;
    }

    public void setStatus(String status) {
        this.status = status;
    }

    public String getAdminNotes() {
        return adminNotes;
    }

    public void setAdminNotes(String adminNotes) {
        this.adminNotes = adminNotes;
    }

    public boolean isLocked() {
        return locked;
    }

    public void setLocked(boolean locked) {
        this.locked = locked;
    }

    public int getCommentCount() {
        return commentCount;
    }

    public void setCommentCount(int commentCount) {
        this.commentCount = commentCount;
    }

    public String getCreatedAt() {
        return createdAt;
    }

    public void setCreatedAt(String createdAt) {
        this.createdAt = createdAt;
    }

    public String getCreatedSortKey() {
        return createdSortKey;
    }

    public void setCreatedSortKey(String createdSortKey) {
        this.createdSortKey = createdSortKey;
    }

    public String getStatusLabel() {
        return formatStatusLabel(this.status);
    }

    public String getStatusCssClass() {
        return formatStatusCssClass(this.status);
    }

    public static String formatStatusLabel(String status) {
        if (status == null) {
            return "New";
        }
        switch (status.trim().toUpperCase()) {
            case "IN_REVIEW":
                return "In Review";
            case "RESOLVED":
                return "Resolved";
            case "DISMISSED":
                return "Not Planned";
            case "NEW":
            default:
                return "New";
        }
    }

    public static String formatStatusCssClass(String status) {
        if (status == null) {
            return "status-new";
        }
        switch (status.trim().toUpperCase()) {
            case "IN_REVIEW":
                return "status-in-review";
            case "RESOLVED":
                return "status-resolved";
            case "DISMISSED":
                return "status-dismissed";
            case "NEW":
            default:
                return "status-new";
        }
    }

    public static String formatCategoryLabel(String category) {
        if (category == null) {
            return "Feedback";
        }
        switch (category.trim().toUpperCase()) {
            case "BUG":
                return "Bug";
            case "IMPROVEMENT":
                return "Improvement";
            case "FEEDBACK":
            default:
                return "Feedback";
        }
    }
}
