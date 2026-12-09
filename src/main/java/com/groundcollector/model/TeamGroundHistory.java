package com.groundcollector.model;

import javax.persistence.*;

@Entity
@Table(name = "team_ground_history")
public class TeamGroundHistory {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Integer id;

    @Column(name = "team_id", nullable = false)
    private Integer teamId;

    @Column(name = "ground_id", nullable = false)
    private Integer groundId;

    @Column(name = "start_year")
    private Integer startYear;

    @Column(name = "end_year")
    private Integer endYear;

    @Column(name = "reason")
    private String reason; // e.g. 'DEMOLISHED', 'RELOCATION', 'GROUND_SHARE', 'TEMPORARY', 'NAME_CHANGE'

    public TeamGroundHistory() {
    }

    public TeamGroundHistory(Integer teamId, Integer groundId, Integer startYear, Integer endYear, String reason) {
        this.teamId = teamId;
        this.groundId = groundId;
        this.startYear = startYear;
        this.endYear = endYear;
        this.reason = reason;
    }

    public Integer getId() {
        return id;
    }

    public void setId(Integer id) {
        this.id = id;
    }

    public Integer getTeamId() {
        return teamId;
    }

    public void setTeamId(Integer teamId) {
        this.teamId = teamId;
    }

    public Integer getGroundId() {
        return groundId;
    }

    public void setGroundId(Integer groundId) {
        this.groundId = groundId;
    }

    public Integer getStartYear() {
        return startYear;
    }

    public void setStartYear(Integer startYear) {
        this.startYear = startYear;
    }

    public Integer getEndYear() {
        return endYear;
    }

    public void setEndYear(Integer endYear) {
        this.endYear = endYear;
    }

    public String getReason() {
        return reason;
    }

    public void setReason(String reason) {
        this.reason = reason;
    }

    @Transient
    public String getFormattedYears() {
        return formatYears(this.startYear, this.endYear);
    }

    public static String formatYears(Integer startYear, Integer endYear) {
        if (startYear != null && endYear != null) {
            return startYear + "\u2013" + endYear;
        } else if (startYear != null) {
            return "From " + startYear;
        } else if (endYear != null) {
            return "Until " + endYear;
        }
        return "";
    }

    public static String formatReasonLabel(String reason) {
        if (reason == null || reason.trim().isEmpty()) {
            return "";
        }
        switch (reason.trim().toUpperCase()) {
            case "DEMOLISHED":
                return "Demolished";
            case "RELOCATION":
                return "Relocation";
            case "GROUND_SHARE":
                return "Ground Share";
            case "TEMPORARY":
                return "Temporary";
            case "NAME_CHANGE":
                return "Name Change";
            default:
                return reason.trim();
        }
    }
}
