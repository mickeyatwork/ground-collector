package com.groundcollector.repository;

import com.groundcollector.model.Feedback;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.core.RowMapper;
import org.springframework.stereotype.Repository;

import javax.sql.DataSource;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.List;

@Repository
public class FeedbackRepository {

    @Autowired
    private DataSource dataSource;

    private static final RowMapper<Feedback> FEEDBACK_ROW_MAPPER = new RowMapper<Feedback>() {
        @Override
        public Feedback mapRow(ResultSet rs, int rowNum) throws SQLException {
            Feedback fb = new Feedback();
            fb.setId(rs.getInt("id"));
            fb.setUserId(rs.getInt("user_id"));
            fb.setUsername(rs.getString("username"));
            fb.setCategory(rs.getString("category"));
            fb.setTitle(rs.getString("title"));
            fb.setDescription(rs.getString("description"));
            fb.setArea(rs.getString("area"));
            fb.setStatus(rs.getString("status"));
            fb.setAdminNotes(rs.getString("admin_notes"));
            fb.setLocked(rs.getBoolean("locked"));
            fb.setCommentCount(rs.getInt("comment_count"));
            fb.setCreatedAt(rs.getString("created_at_formatted"));
            fb.setCreatedSortKey(rs.getString("created_sort_key"));
            return fb;
        }
    };

    private static final String BASE_SELECT =
            "SELECT f.id, f.user_id, u.username, f.category, f.title, f.description, f.area, " +
            "f.status, f.admin_notes, COALESCE(f.locked, FALSE) AS locked, " +
            "(SELECT COUNT(*) FROM feedback_activity a WHERE a.feedback_id = f.id AND a.event_type = 'COMMENT') AS comment_count, " +
            "to_char(f.created_at, 'dd/MM/yyyy HH24:MI') AS created_at_formatted, " +
            "to_char(f.created_at, 'yyyy-MM-dd HH24:MI:SS') AS created_sort_key " +
            "FROM feedback f " +
            "JOIN users u ON u.id = f.user_id ";

    public int create(Feedback feedback) {
        JdbcTemplate template = new JdbcTemplate(dataSource);
        Integer id = template.queryForObject(
                "INSERT INTO feedback (user_id, category, title, description, area, status, locked, created_at, updated_at) " +
                "VALUES (?, ?, ?, ?, ?, 'NEW', FALSE, NOW(), NOW()) RETURNING id",
                Integer.class,
                feedback.getUserId(),
                feedback.getCategory(),
                feedback.getTitle(),
                feedback.getDescription(),
                feedback.getArea()
        );
        return id != null ? id : 0;
    }

    public Feedback findById(int id) {
        JdbcTemplate template = new JdbcTemplate(dataSource);
        List<Feedback> results = template.query(
                BASE_SELECT + "WHERE f.id = ?",
                FEEDBACK_ROW_MAPPER,
                id
        );
        return results.isEmpty() ? null : results.get(0);
    }

    public List<Feedback> findByUserId(int userId) {
        JdbcTemplate template = new JdbcTemplate(dataSource);
        return template.query(
                BASE_SELECT + "WHERE f.user_id = ? ORDER BY f.created_at DESC, f.id DESC",
                FEEDBACK_ROW_MAPPER,
                userId
        );
    }

    public List<Feedback> findAll() {
        JdbcTemplate template = new JdbcTemplate(dataSource);
        return template.query(
                BASE_SELECT + "ORDER BY f.created_at DESC, f.id DESC",
                FEEDBACK_ROW_MAPPER
        );
    }

    public void updateStatusAndNotes(int id, String status, String adminNotes) {
        JdbcTemplate template = new JdbcTemplate(dataSource);
        template.update(
                "UPDATE feedback SET status = ?, admin_notes = ?, updated_at = NOW() WHERE id = ?",
                status,
                adminNotes,
                id
        );
    }

    public void updateStatus(int id, String status) {
        JdbcTemplate template = new JdbcTemplate(dataSource);
        template.update(
                "UPDATE feedback SET status = ?, updated_at = NOW() WHERE id = ?",
                status,
                id
        );
    }

    public void updateDetails(int id, String category, String area, String title) {
        JdbcTemplate template = new JdbcTemplate(dataSource);
        template.update(
                "UPDATE feedback SET category = ?, area = ?, title = ?, updated_at = NOW() WHERE id = ?",
                category,
                area,
                title,
                id
        );
    }

    public void updateLocked(int id, boolean locked) {
        JdbcTemplate template = new JdbcTemplate(dataSource);
        template.update(
                "UPDATE feedback SET locked = ?, updated_at = NOW() WHERE id = ?",
                locked,
                id
        );
    }

    public void deleteById(int id) {
        JdbcTemplate template = new JdbcTemplate(dataSource);
        template.update("DELETE FROM feedback WHERE id = ?", id);
    }
}
