package com.groundcollector.account.repository;

import com.groundcollector.account.model.ResetToken;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.core.RowMapper;
import org.springframework.stereotype.Repository;

import javax.sql.DataSource;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Timestamp;
import java.util.List;

@Repository
public class PasswordRepositoryImpl implements PasswordRepository {

    @Autowired
    private DataSource dataSource;

    private static final RowMapper<ResetToken> RESET_TOKEN_ROW_MAPPER = new RowMapper<ResetToken>() {
        @Override
        public ResetToken mapRow(ResultSet rs, int rowNum) throws SQLException {
            ResetToken token = new ResetToken();
            token.setId(rs.getLong("id"));
            token.setUserId(rs.getInt("user_id"));
            token.setTokenHash(rs.getString("token_hash"));
            token.setExpiresAt(rs.getTimestamp("expires_at"));
            token.setUsedAt(rs.getTimestamp("used_at"));
            return token;
        }
    };

    @Override
    public void deleteUnusedTokensForUser(int userId) {
        JdbcTemplate template = new JdbcTemplate(dataSource);
        template.update("DELETE FROM password_reset_tokens WHERE user_id = ? AND used_at IS NULL", userId);
    }

    @Override
    public void saveToken(int userId, String tokenHash, Timestamp expiresAt) {
        JdbcTemplate template = new JdbcTemplate(dataSource);
        template.update(
                "INSERT INTO password_reset_tokens (user_id, token_hash, expires_at) VALUES (?, ?, ?)",
                userId,
                tokenHash,
                expiresAt);
    }

    @Override
    public ResetToken findValidTokenByHash(String tokenHash) {
        JdbcTemplate template = new JdbcTemplate(dataSource);
        List<ResetToken> results = template.query(
                "SELECT id, user_id, token_hash, expires_at, used_at "
                        + "FROM password_reset_tokens "
                        + "WHERE token_hash = ? AND used_at IS NULL AND expires_at > NOW()",
                RESET_TOKEN_ROW_MAPPER,
                tokenHash);
        return results.isEmpty() ? null : results.get(0);
    }

    @Override
    public void markTokenUsed(long tokenId) {
        JdbcTemplate template = new JdbcTemplate(dataSource);
        template.update("UPDATE password_reset_tokens SET used_at = NOW() WHERE id = ?", tokenId);
    }
}
