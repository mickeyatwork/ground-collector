package com.groundcollector.service;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.boot.autoconfigure.condition.ConditionalOnProperty;
import org.springframework.stereotype.Service;

/**
 * Local development fallback that logs outbound emails to the application console
 * when {@code app.mail.enabled} is {@code false} (or unset).
 * Can be deleted cleanly before a production-only build if desired.
 */
@Service
@ConditionalOnProperty(name = "app.mail.enabled", havingValue = "false", matchIfMissing = true)
public class ConsoleEmailService implements EmailService {

    private static final Logger logger = LoggerFactory.getLogger(ConsoleEmailService.class);

    @Override
    public void sendPasswordResetEmail(String toEmail, String firstName, String resetUrl) {
        logger.info("\n============================================================\n"
                + "[LOCAL EMAIL FALLBACK - app.mail.enabled=false]\n"
                + "To:      {}\n"
                + "Name:    {}\n"
                + "Subject: Reset your Ground Collector password\n"
                + "Link:    {}\n"
                + "============================================================",
                toEmail, firstName, resetUrl);
    }
}
