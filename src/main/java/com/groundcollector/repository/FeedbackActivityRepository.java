package com.groundcollector.repository;

import com.groundcollector.model.FeedbackActivity;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.core.RowMapper;
import org.springframework.stereotype.Repository;

import javax.sql.DataSource;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.List;

@Repository
public class FeedbackActivityRepository {

    @Autowired
    private DataSource dataSource;

    private static final RowMapper<FeedbackActivity> ACTIVITY_ROW_MAPPER = new RowMapper<FeedbackActivity>() {
        @Override
        public FeedbackActivity mapRow(ResultSet rs, int rowNum) throws SQLException {
            FeedbackActivity activity = new FeedbackActivity();
            activity.setId(rs.getInt("id"));
            activity.setFeedbackId(rs.getInt("feedback_id"));
            activity.setUserId(rs.getInt("user_id"));
            activity.setUsername(rs.getString("username"));
            activity.setAdminAuthor(rs.getBoolean("is_admin"));
            activity.setEventType(rs.getString("event_type"));
            activity.setOldValue(rs.getString("old_value"));
            activity.setNewValue(rs.getString("new_value"));
            activity.setComment(rs.getString("comment"));
            activity.setInternal(rs.getBoolean("is_internal"));
            activity.setCreatedAt(rs.getString("created_at_formatted"));
            return activity;
        }
    };

    public void logEvent(int feedbackId, int userId, String eventType, String oldValue, String newValue,
                         String comment, boolean isInternal) {
        JdbcTemplate template = new JdbcTemplate(dataSource);
        template.update(
                "INSERT INTO feedback_activity (feedback_id, user_id, event_type, old_value, new_value, comment, is_internal, created_at) " +
                "VALUES (?, ?, ?, ?, ?, ?, ?, NOW())",
                feedbackId,
                userId,
                eventType,
                oldValue,
                newValue,
                comment,
                isInternal
        );
    }

    public List<FeedbackActivity> findByFeedbackId(int feedbackId, boolean includeInternal) {
        JdbcTemplate template = new JdbcTemplate(dataSource);
        String sql = "SELECT a.id, a.feedback_id, a.user_id, u.username, " +
                "EXISTS (SELECT 1 FROM authorities auth WHERE auth.username = u.username AND auth.authority IN ('ADMIN', 'ROLE_ADMIN')) AS is_admin, " +
                "a.event_type, a.old_value, a.new_value, a.comment, a.is_internal, " +
                "to_char(a.created_at, 'dd/MM/yyyy HH24:MI') AS created_at_formatted " +
                "FROM feedback_activity a " +
                "JOIN users u ON u.id = a.user_id " +
                "WHERE a.feedback_id = ? " +
                (includeInternal ? "" : "AND a.is_internal = FALSE ") +
                "ORDER BY a.created_at ASC, a.id ASC";
        return template.query(sql, ACTIVITY_ROW_MAPPER, feedbackId);
    }
}
