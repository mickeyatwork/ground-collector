package com.groundcollector.account.repository;


import com.groundcollector.account.model.Account;
import com.groundcollector.account.model.UserDetails;
import com.groundcollector.account.model.UserProfile;
import com.groundcollector.account.model.VerificationToken;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.core.RowMapper;
import org.springframework.security.core.GrantedAuthority;
import org.springframework.stereotype.Repository;

import javax.sql.DataSource;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.Iterator;
import java.util.List;

@Repository
public class AccountRepositoryImpl implements AccountRepository {

    @Autowired
    private DataSource dataSource;

    @Override
    public Account create(Account account) {
        JdbcTemplate template = new JdbcTemplate(dataSource);
        template.update("INSERT INTO users (username, password, email, first_name, last_name, team_id, enabled) VALUES " +
                // New accounts start disabled (0) until approved by an admin in /admin/users
                        "(?,?,?,?,?,?,0)",
                account.getUsername(),
                account.getPassword(),
                account.getEmail(),
                account.getFirstName(),
                account.getLastName(),
                account.getFavouriteTeam());

        return account;
    }

    @Override
    public void saveToken(VerificationToken verificationToken) {
        JdbcTemplate template = new JdbcTemplate(dataSource);
        template.update("INSERT INTO verification_tokens (username, token, expiry_date) VALUES " +
                        "(?,?,?)",
                verificationToken.getUsername(),
                verificationToken.getToken(),
                verificationToken.calculateExpiryDate(verificationToken.EXPIRATION));

    }

    @Override
    public VerificationToken findByToken(String token) {
        JdbcTemplate template = new JdbcTemplate(dataSource);
        VerificationToken verificationToken =
                template.queryForObject("select username, token, expiry_date from verification_tokens where token = ?",
                        new RowMapper<VerificationToken>() {
                            @Override
                            public VerificationToken mapRow(ResultSet resultSet, int i) throws SQLException {
                                VerificationToken rsToken = new VerificationToken();
                                rsToken.setUsername(resultSet.getString("username"));
                                rsToken.setToken(resultSet.getString("token"));
                                rsToken.setExpiryDate(resultSet.getTimestamp("expiry_date"));
                                return rsToken;
                            }
                        },
                        token);
        return verificationToken;

    }

    @Override
    public Account findByUsername(String username) {
        JdbcTemplate template = new JdbcTemplate(dataSource);
        Account account =
                template.queryForObject("select username, firstname, lastname, password from accounts where username = ?",
                        new RowMapper<Account>() {
                            @Override
                            public Account mapRow(ResultSet resultSet, int i) throws SQLException {
                                Account account = new Account();
                                account.setUsername(resultSet.getString("username"));
                                account.setFirstName(resultSet.getString("firstname"));
                                account.setLastName(resultSet.getString("lastname"));
                                account.setPassword(resultSet.getString("password"));
                                return account;
                            }
                        },
                        username);
        return account;
    }
/*
    @Override
    public void createUserDetails(UserDetails userDetails) {
        JdbcTemplate template = new JdbcTemplate(dataSource);
        template.update("INSERT INTO users (username, password, enabled) VALUES " +
                        "(?,?,?)",
                userDetails.getUsername(),
                userDetails.getPassword(),
                1);
    }

 */

    @Override
    public void createAuthorities(UserDetails userDetails) {
        JdbcTemplate template = new JdbcTemplate(dataSource);
        Iterator<GrantedAuthority> itr = userDetails.getAuthorities().iterator();
        while(itr.hasNext()) {
            template.update("INSERT INTO authorities (username, authority) VALUES " +
                            "(?,?)",
                    userDetails.getUsername(),
                    itr.next().getAuthority());
        }
    }


    @Override
    public void delete(Account account) {
        JdbcTemplate template = new JdbcTemplate(dataSource);
        template.update("DELETE FROM users where username = ?",
                account.getUsername());
    }

    @Override
    public void deleteToken(String token) {
        JdbcTemplate template = new JdbcTemplate(dataSource);
        template.update("DELETE FROM verification_tokens where username = ?",
                token);
    }

    @Override
    public java.util.List<Account> findAll() {
        JdbcTemplate template = new JdbcTemplate(dataSource);
        return template.query("SELECT username, email, first_name, last_name, enabled FROM users",
                new RowMapper<Account>() {
                    @Override
                    public Account mapRow(ResultSet rs, int rowNum) throws SQLException {
                        Account account = new Account();
                        account.setUsername(rs.getString("username"));
                        account.setEmail(rs.getString("email"));
                        account.setFirstName(rs.getString("first_name"));
                        account.setLastName(rs.getString("last_name"));
                        account.setEnabled(rs.getInt("enabled"));
                        return account;
                    }
                });
    }

    @Override
    public void toggleEnabled(String username, int enabled) {
        JdbcTemplate template = new JdbcTemplate(dataSource);
        template.update("UPDATE users SET enabled = ? WHERE username = ?", enabled, username);
    }

    @Override
    public boolean existsByUsername(String username) {
        JdbcTemplate template = new JdbcTemplate(dataSource);
        Integer count = template.queryForObject(
                "SELECT COUNT(*) FROM users WHERE LOWER(username) = LOWER(?)",
                Integer.class,
                username);
        return count != null && count > 0;
    }

    @Override
    public boolean existsByEmail(String email) {
        JdbcTemplate template = new JdbcTemplate(dataSource);
        Integer count = template.queryForObject(
                "SELECT COUNT(*) FROM users WHERE LOWER(email) = LOWER(?)",
                Integer.class,
                email);
        return count != null && count > 0;
    }

    private static final RowMapper<UserProfile> USER_PROFILE_ROW_MAPPER = new RowMapper<UserProfile>() {
        @Override
        public UserProfile mapRow(ResultSet rs, int rowNum) throws SQLException {
            UserProfile profile = new UserProfile();
            profile.setId(rs.getInt("id"));
            profile.setUsername(rs.getString("username"));
            profile.setEmail(rs.getString("email"));
            profile.setFirstName(rs.getString("first_name"));
            profile.setLastName(rs.getString("last_name"));
            profile.setFavouriteTeam(rs.getInt("team_id"));
            return profile;
        }
    };

    @Override
    public UserProfile findProfileByUsername(String username) {
        JdbcTemplate template = new JdbcTemplate(dataSource);
        List<UserProfile> results = template.query(
                "SELECT id, username, email, first_name, last_name, team_id FROM users WHERE username = ?",
                USER_PROFILE_ROW_MAPPER,
                username);
        return results.isEmpty() ? null : results.get(0);
    }

    @Override
    public UserProfile findProfileById(int userId) {
        JdbcTemplate template = new JdbcTemplate(dataSource);
        List<UserProfile> results = template.query(
                "SELECT id, username, email, first_name, last_name, team_id FROM users WHERE id = ?",
                USER_PROFILE_ROW_MAPPER,
                userId);
        return results.isEmpty() ? null : results.get(0);
    }

    @Override
    public UserProfile findProfileByEmail(String email) {
        JdbcTemplate template = new JdbcTemplate(dataSource);
        List<UserProfile> results = template.query(
                "SELECT id, username, email, first_name, last_name, team_id FROM users WHERE LOWER(email) = LOWER(?)",
                USER_PROFILE_ROW_MAPPER,
                email);
        return results.isEmpty() ? null : results.get(0);
    }

    @Override
    public boolean existsByUsernameExcludingUser(String username, int userId) {
        JdbcTemplate template = new JdbcTemplate(dataSource);
        Integer count = template.queryForObject(
                "SELECT COUNT(*) FROM users WHERE LOWER(username) = LOWER(?) AND id <> ?",
                Integer.class,
                username,
                userId);
        return count != null && count > 0;
    }

    @Override
    public void updateProfileDetails(int userId, String firstName, String lastName, int teamId) {
        JdbcTemplate template = new JdbcTemplate(dataSource);
        template.update(
                "UPDATE users SET first_name = ?, last_name = ?, team_id = ? WHERE id = ?",
                firstName,
                lastName,
                teamId,
                userId);
    }

    @Override
    public List<String> findAuthoritiesByUsername(String username) {
        JdbcTemplate template = new JdbcTemplate(dataSource);
        return template.queryForList(
                "SELECT authority FROM authorities WHERE username = ?",
                String.class,
                username);
    }

    @Override
    public void deleteAuthoritiesByUsername(String username) {
        JdbcTemplate template = new JdbcTemplate(dataSource);
        template.update("DELETE FROM authorities WHERE username = ?", username);
    }

    @Override
    public void insertAuthorities(String username, List<String> authorities) {
        JdbcTemplate template = new JdbcTemplate(dataSource);
        for (String authority : authorities) {
            template.update(
                    "INSERT INTO authorities (username, authority) VALUES (?, ?)",
                    username,
                    authority);
        }
    }

    @Override
    public void updateUsernameInUsers(int userId, String newUsername) {
        JdbcTemplate template = new JdbcTemplate(dataSource);
        template.update("UPDATE users SET username = ? WHERE id = ?", newUsername, userId);
    }

    @Override
    public String findPasswordHashByUserId(int userId) {
        JdbcTemplate template = new JdbcTemplate(dataSource);
        List<String> results = template.queryForList(
                "SELECT password FROM users WHERE id = ?",
                String.class,
                userId);
        return results.isEmpty() ? null : results.get(0);
    }

    @Override
    public void updatePasswordByUserId(int userId, String encodedPassword) {
        JdbcTemplate template = new JdbcTemplate(dataSource);
        template.update("UPDATE users SET password = ? WHERE id = ?", encodedPassword, userId);
    }

    @Override
    public void deletePersistentLogins(String username) {
        JdbcTemplate template = new JdbcTemplate(dataSource);
        template.update("DELETE FROM persistent_logins WHERE username = ?", username);
    }
}
