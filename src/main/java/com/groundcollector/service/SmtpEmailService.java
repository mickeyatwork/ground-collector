package com.groundcollector.service;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.boot.autoconfigure.condition.ConditionalOnProperty;
import org.springframework.mail.javamail.JavaMailSender;
import org.springframework.mail.javamail.MimeMessageHelper;
import org.springframework.stereotype.Service;
import org.springframework.web.util.HtmlUtils;

import javax.mail.MessagingException;
import javax.mail.internet.MimeMessage;

@Service
@ConditionalOnProperty(name = "app.mail.enabled", havingValue = "true")
public class SmtpEmailService implements EmailService {

    private static final Logger logger = LoggerFactory.getLogger(SmtpEmailService.class);

    private final JavaMailSender mailSender;
    private final String fromAddress;

    public SmtpEmailService(JavaMailSender mailSender,
            @Value("${app.mail.from:noreply@groundcollector.local}") String fromAddress) {
        this.mailSender = mailSender;
        this.fromAddress = fromAddress;
    }

    @Override
    public void sendPasswordResetEmail(String toEmail, String firstName, String resetUrl) {
        String greetingName = (firstName != null && !firstName.trim().isEmpty())
                ? firstName.trim()
                : "there";
        String safeName = HtmlUtils.htmlEscape(greetingName);
        String safeUrl = HtmlUtils.htmlEscape(resetUrl);

        String subject = "Reset your Ground Collector password";

        String plainText = "Hi " + greetingName + ",\n\n"
                + "We received a request to reset your Ground Collector password.\n"
                + "Use the link below to choose a new password (this link expires in 1 hour):\n\n"
                + resetUrl + "\n\n"
                + "If you didn't request a password reset, you can safely ignore this email.\n\n"
                + "— Ground Collector";

        String htmlContent = "<div style=\"font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, Arial, sans-serif; "
                + "max-width: 560px; margin: 0 auto; color: #0F172A; line-height: 1.5;\">"
                + "<h2 style=\"margin-bottom: 12px;\">Reset your password</h2>"
                + "<p>Hi " + safeName + ",</p>"
                + "<p>We received a request to reset your Ground Collector password. "
                + "Click the button below to set a new password. This link expires in <strong>1 hour</strong>.</p>"
                + "<p style=\"margin: 24px 0;\">"
                + "<a href=\"" + safeUrl + "\" style=\"display: inline-block; padding: 12px 20px; "
                + "background-color: #F59E0B; color: #0F172A; text-decoration: none; font-weight: 600; "
                + "border-radius: 6px;\">Reset Password</a>"
                + "</p>"
                + "<p style=\"font-size: 13px; color: #475569;\">Or copy and paste this link into your browser:<br>"
                + "<a href=\"" + safeUrl + "\">" + safeUrl + "</a></p>"
                + "<p style=\"font-size: 13px; color: #64748B;\">If you didn't request a password reset, you can ignore this email.</p>"
                + "</div>";

        try {
            MimeMessage message = mailSender.createMimeMessage();
            MimeMessageHelper helper = new MimeMessageHelper(message, true, "UTF-8");
            helper.setFrom(fromAddress);
            helper.setTo(toEmail);
            helper.setSubject(subject);
            helper.setText(plainText, htmlContent);
            mailSender.send(message);
        } catch (MessagingException e) {
            logger.error("Failed to build/send password reset email to {}", toEmail, e);
            throw new IllegalStateException("Unable to send password reset email.", e);
        }
    }
}
