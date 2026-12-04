package com.groundcollector.account.repository;


import com.groundcollector.account.model.Account;
import com.groundcollector.account.model.UserDetails;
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
}
