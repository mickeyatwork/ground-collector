package com.groundcollector.account.service;

import com.groundcollector.account.model.ResetToken;
import com.groundcollector.account.model.UserProfile;
import com.groundcollector.account.repository.AccountRepository;
import com.groundcollector.account.repository.PasswordRepository;
import com.groundcollector.service.EmailService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.servlet.support.ServletUriComponentsBuilder;

import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.security.NoSuchAlgorithmException;
import java.security.SecureRandom;
import java.sql.Timestamp;
import java.time.Instant;
import java.time.temporal.ChronoUnit;
import java.util.Base64;

@Service
public class PasswordServiceImpl implements PasswordService {

    private static final int MIN_PASSWORD_LENGTH = 8;
    private static final int TOKEN_BYTE_LENGTH = 32;

    private final PasswordRepository passwordRepository;
    private final AccountRepository accountRepository;
    private final PasswordEncoder passwordEncoder;
    private final EmailService emailService;
    private final String baseUrl;
    private final SecureRandom secureRandom = new SecureRandom();

    @Autowired
    public PasswordServiceImpl(PasswordRepository passwordRepository,
                               AccountRepository accountRepository,
                               PasswordEncoder passwordEncoder,
                               EmailService emailService,
                               @Value("${app.base-url:}") String baseUrl) {
        this.passwordRepository = passwordRepository;
        this.accountRepository = accountRepository;
        this.passwordEncoder = passwordEncoder;
        this.emailService = emailService;
        this.baseUrl = baseUrl != null ? baseUrl.trim().replaceAll("/+$", "") : "";
    }

    @Override
    @Transactional
    public void requestPasswordReset(String email) {
        if (email == null || email.trim().isEmpty()) {
            return;
        }

        UserProfile user = accountRepository.findProfileByEmail(email.trim());
        if (user == null) {
            // Silently ignore unknown emails to prevent account enumeration
            return;
        }

        String rawToken = generateRawToken();
        String tokenHash = hashToken(rawToken);
        Timestamp expiresAt = Timestamp.from(Instant.now().plus(ResetToken.EXPIRATION_MINUTES, ChronoUnit.MINUTES));

        passwordRepository.deleteUnusedTokensForUser(user.getId());
        passwordRepository.saveToken(user.getId(), tokenHash, expiresAt);

        String resetUrl = resolveBaseUrl() + "/reset-password?token=" + rawToken;
        emailService.sendPasswordResetEmail(user.getEmail(), user.getFirstName(), resetUrl);
    }

    private String resolveBaseUrl() {
        if (!baseUrl.isEmpty()) {
            return baseUrl;
        }
        return ServletUriComponentsBuilder.fromCurrentContextPath()
                .build()
                .toUriString()
                .replaceAll("/+$", "");
    }

    @Override
    public boolean isTokenValid(String rawToken) {
        if (rawToken == null || rawToken.trim().isEmpty()) {
            return false;
        }
        return passwordRepository.findValidTokenByHash(hashToken(rawToken.trim())) != null;
    }

    @Override
    @Transactional
    public void resetPassword(String rawToken, String newPassword, String confirmPassword) {
        if (rawToken == null || rawToken.trim().isEmpty()) {
            throw new IllegalArgumentException("This password reset link is invalid or has expired.");
        }

        ResetToken resetToken = passwordRepository.findValidTokenByHash(hashToken(rawToken.trim()));
        if (resetToken == null) {
            throw new IllegalArgumentException("This password reset link is invalid or has expired.");
        }

        if (newPassword == null || newPassword.length() < MIN_PASSWORD_LENGTH) {
            throw new IllegalArgumentException(
                    "Password must be at least " + MIN_PASSWORD_LENGTH + " characters long.");
        }
        if (!newPassword.equals(confirmPassword)) {
            throw new IllegalArgumentException("Passwords do not match.");
        }

        accountRepository.updatePasswordByUserId(resetToken.getUserId(), passwordEncoder.encode(newPassword));
        passwordRepository.markTokenUsed(resetToken.getId());

        UserProfile user = accountRepository.findProfileById(resetToken.getUserId());
        if (user != null && user.getUsername() != null) {
            accountRepository.deletePersistentLogins(user.getUsername());
        }
    }

    private String generateRawToken() {
        byte[] bytes = new byte[TOKEN_BYTE_LENGTH];
        secureRandom.nextBytes(bytes);
        return Base64.getUrlEncoder().withoutPadding().encodeToString(bytes);
    }

    public static String hashToken(String rawToken) {
        try {
            MessageDigest digest = MessageDigest.getInstance("SHA-256");
            byte[] hash = digest.digest(rawToken.getBytes(StandardCharsets.UTF_8));
            StringBuilder hex = new StringBuilder(hash.length * 2);
            for (byte b : hash) {
                hex.append(String.format("%02x", b));
            }
            return hex.toString();
        } catch (NoSuchAlgorithmException e) {
            throw new IllegalStateException("SHA-256 algorithm not available", e);
        }
    }
}
