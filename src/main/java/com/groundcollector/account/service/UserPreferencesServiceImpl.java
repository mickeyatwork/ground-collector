package com.groundcollector.account.service;

import com.groundcollector.account.model.UserProfile;
import com.groundcollector.account.repository.AccountRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;

@Service
public class UserPreferencesServiceImpl implements UserPreferencesService {

    private static final int MIN_USERNAME_LENGTH = 3;
    private static final int MAX_USERNAME_LENGTH = 50;
    private static final int MIN_PASSWORD_LENGTH = 8;

    private final AccountRepository accountRepository;
    private final PasswordEncoder passwordEncoder;

    @Autowired
    public UserPreferencesServiceImpl(AccountRepository accountRepository, PasswordEncoder passwordEncoder) {
        this.accountRepository = accountRepository;
        this.passwordEncoder = passwordEncoder;
    }

    @Override
    public UserProfile getProfileByUsername(String username) {
        return accountRepository.findProfileByUsername(username);
    }

    @Override
    @Transactional
    public void updateProfile(int userId, String firstName, String lastName, int favouriteTeam) {
        String cleanFirst = firstName != null ? firstName.trim() : "";
        String cleanLast = lastName != null ? lastName.trim() : "";

        if (cleanFirst.isEmpty()) {
            throw new IllegalArgumentException("First name is required.");
        }
        if (cleanLast.isEmpty()) {
            throw new IllegalArgumentException("Last name is required.");
        }
        if (favouriteTeam <= 0) {
            throw new IllegalArgumentException("Please select a favourite team.");
        }

        accountRepository.updateProfileDetails(userId, cleanFirst, cleanLast, favouriteTeam);
    }

    @Override
    @Transactional
    public String updateUsername(int userId, String currentUsername, String newUsername) {
        String cleanNewUsername = newUsername != null ? newUsername.trim() : "";

        if (cleanNewUsername.length() < MIN_USERNAME_LENGTH || cleanNewUsername.length() > MAX_USERNAME_LENGTH) {
            throw new IllegalArgumentException(
                    "Username must be between " + MIN_USERNAME_LENGTH + " and " + MAX_USERNAME_LENGTH + " characters.");
        }
        if (!cleanNewUsername.matches("^\\S+$")) {
            throw new IllegalArgumentException("Username cannot contain spaces.");
        }
        if (cleanNewUsername.equals(currentUsername)) {
            throw new IllegalArgumentException("Please enter a different username.");
        }
        if (accountRepository.existsByUsernameExcludingUser(cleanNewUsername, userId)) {
            throw new IllegalArgumentException("That username is already taken.");
        }

        // Read existing roles, clear FK-dependent rows, update users.username, then restore roles atomically
        List<String> authorities = accountRepository.findAuthoritiesByUsername(currentUsername);
        accountRepository.deleteAuthoritiesByUsername(currentUsername);
        accountRepository.deletePersistentLogins(currentUsername);
        accountRepository.updateUsernameInUsers(userId, cleanNewUsername);
        accountRepository.insertAuthorities(cleanNewUsername, authorities);

        return cleanNewUsername;
    }

    @Override
    @Transactional
    public void changePassword(int userId,
                               String username,
                               String currentPassword,
                               String newPassword,
                               String confirmPassword) {
        if (currentPassword == null || currentPassword.isEmpty()) {
            throw new IllegalArgumentException("Please enter your current password.");
        }
        if (newPassword == null || newPassword.length() < MIN_PASSWORD_LENGTH) {
            throw new IllegalArgumentException(
                    "New password must be at least " + MIN_PASSWORD_LENGTH + " characters long.");
        }
        if (!newPassword.equals(confirmPassword)) {
            throw new IllegalArgumentException("New passwords do not match.");
        }

        String storedHash = accountRepository.findPasswordHashByUserId(userId);
        if (storedHash == null || !passwordEncoder.matches(currentPassword, storedHash)) {
            throw new IllegalArgumentException("Current password is incorrect.");
        }

        accountRepository.updatePasswordByUserId(userId, passwordEncoder.encode(newPassword));
        accountRepository.deletePersistentLogins(username);
    }
}
