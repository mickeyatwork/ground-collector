package com.groundcollector.admin.model;

public class UserStats {

    private int userId;
    private String username;
    private String firstName;
    private String lastName;
    private int enabled;
    private int totalEntries;
    private int uniqueGrounds;
    private int entriesLast30Days;
    private String lastEntryDate;
    private String lastEntrySortKey;

    public int getUserId() {
        return userId;
    }

    public void setUserId(int userId) {
        this.userId = userId;
    }

    public String getUsername() {
        return username;
    }

    public void setUsername(String username) {
        this.username = username;
    }

    public String getFirstName() {
        return firstName;
    }

    public void setFirstName(String firstName) {
        this.firstName = firstName;
    }

    public String getLastName() {
        return lastName;
    }

    public void setLastName(String lastName) {
        this.lastName = lastName;
    }

    public int getEnabled() {
        return enabled;
    }

    public void setEnabled(int enabled) {
        this.enabled = enabled;
    }

    public int getTotalEntries() {
        return totalEntries;
    }

    public void setTotalEntries(int totalEntries) {
        this.totalEntries = totalEntries;
    }

    public int getUniqueGrounds() {
        return uniqueGrounds;
    }

    public void setUniqueGrounds(int uniqueGrounds) {
        this.uniqueGrounds = uniqueGrounds;
    }

    public int getEntriesLast30Days() {
        return entriesLast30Days;
    }

    public void setEntriesLast30Days(int entriesLast30Days) {
        this.entriesLast30Days = entriesLast30Days;
    }

    public String getLastEntryDate() {
        return lastEntryDate;
    }

    public void setLastEntryDate(String lastEntryDate) {
        this.lastEntryDate = lastEntryDate;
    }

    public String getLastEntrySortKey() {
        return lastEntrySortKey;
    }

    public void setLastEntrySortKey(String lastEntrySortKey) {
        this.lastEntrySortKey = lastEntrySortKey;
    }
}
