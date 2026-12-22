package com.groundcollector.account.repository;

import com.groundcollector.account.model.Account;
import com.groundcollector.account.model.UserDetails;
import com.groundcollector.account.model.UserProfile;
import com.groundcollector.account.model.VerificationToken;
import java.util.List;

public interface AccountRepository {

    public Account create (Account account);

    void saveToken(VerificationToken verificationToken);

    VerificationToken findByToken(String token);

    Account findByUsername(String username);

    // void createUserDetails(UserDetails userDetails);

    void createAuthorities(UserDetails userDetails);
    // TODO When email verification goes live, this can be added back in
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

    void delete(Account account);

    void deleteToken(String token);

    List<Account> findAll();

    void toggleEnabled(String username, int enabled);

    boolean existsByUsername(String username);

    boolean existsByEmail(String email);

    UserProfile findProfileByUsername(String username);

    UserProfile findProfileById(int userId);

    UserProfile findProfileByEmail(String email);

    boolean existsByUsernameExcludingUser(String username, int userId);

    void updateProfileDetails(int userId, String firstName, String lastName, int teamId);

    List<String> findAuthoritiesByUsername(String username);

    void deleteAuthoritiesByUsername(String username);

    void insertAuthorities(String username, List<String> authorities);

    void updateUsernameInUsers(int userId, String newUsername);

    String findPasswordHashByUserId(int userId);

    void updatePasswordByUserId(int userId, String encodedPassword);

    void deletePersistentLogins(String username);
}
