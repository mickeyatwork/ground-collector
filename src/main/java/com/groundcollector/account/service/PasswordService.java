package com.groundcollector.account.service;

public interface PasswordService {

    void requestPasswordReset(String email);

    boolean isTokenValid(String rawToken);

    void resetPassword(String rawToken, String newPassword, String confirmPassword);
}
