package com.groundcollector.admin.repository;

import com.groundcollector.admin.model.UserStats;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;

import javax.sql.DataSource;
import java.util.List;

@Repository
public class AdminStatsRepository {

    @Autowired
    private DataSource dataSource;

    public List<UserStats> findAllUserStats() {
        JdbcTemplate template = new JdbcTemplate(dataSource);
        String sql = "SELECT " +
                "u.id, " +
                "u.username, " +
                "u.first_name, " +
                "u.last_name, " +
                "u.enabled, " +
                "COUNT(e.id) AS total_entries, " +
                "COUNT(DISTINCT e.ground_id) AS unique_grounds, " +
                "COALESCE(SUM(CASE WHEN e.created >= NOW() - INTERVAL '30 days' THEN 1 ELSE 0 END), 0) AS entries_last_30_days, " +
                "to_char(MAX(e.created), 'dd/MM/yyyy HH24:MI') AS last_entry_date, " +
                "to_char(MAX(e.created), 'yyyy-MM-dd HH24:MI:SS') AS last_entry_sort_key " +
                "FROM users u " +
                "LEFT JOIN entries e ON e.user_id = u.id " +
                "GROUP BY u.id, u.username, u.first_name, u.last_name, u.enabled " +
                "ORDER BY total_entries DESC, u.username ASC";

        return template.query(sql, (rs, rowNum) -> {
            UserStats stats = new UserStats();
            stats.setUserId(rs.getInt("id"));
            stats.setUsername(rs.getString("username"));
            stats.setFirstName(rs.getString("first_name"));
            stats.setLastName(rs.getString("last_name"));
            stats.setEnabled(rs.getInt("enabled"));
            stats.setTotalEntries(rs.getInt("total_entries"));
            stats.setUniqueGrounds(rs.getInt("unique_grounds"));
            stats.setEntriesLast30Days(rs.getInt("entries_last_30_days"));
            stats.setLastEntryDate(rs.getString("last_entry_date"));
            stats.setLastEntrySortKey(rs.getString("last_entry_sort_key"));
            return stats;
        });
    }
}
