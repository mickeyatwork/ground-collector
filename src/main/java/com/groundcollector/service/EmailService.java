package com.groundcollector.service;

public interface EmailService {

    /**
     * Sends a password reset email containing the single-use reset link.
     *
     * @param toEmail   recipient email address
     * @param firstName recipient first name (optional, used for greeting)
     * @param resetUrl  full URL to the password reset page including token
     */
    void sendPasswordResetEmail(String toEmail, String firstName, String resetUrl);

    // Future: void sendVerificationEmail(String toEmail, String firstName, String verifyUrl);
}
