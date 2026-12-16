package com.groundcollector.controller;

import com.groundcollector.model.Feedback;
import com.groundcollector.model.FeedbackActivity;
import com.groundcollector.model.Users;
import com.groundcollector.repository.FeedbackActivityRepository;
import com.groundcollector.repository.FeedbackRepository;
import com.groundcollector.service.UserService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.security.core.Authentication;
import org.springframework.security.core.GrantedAuthority;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;

import java.util.Arrays;
import java.util.HashSet;
import java.util.List;
import java.util.Set;

@Controller
@RequestMapping("/feedback")
public class FeedbackController {

    private static final Set<String> VALID_CATEGORIES =
            new HashSet<>(Arrays.asList("BUG", "IMPROVEMENT", "FEEDBACK"));

    @Autowired
    private FeedbackRepository feedbackRepository;

    @Autowired
    private FeedbackActivityRepository feedbackActivityRepository;

    @Autowired
    private UserService userService;

    private boolean isAdmin(Authentication authentication) {
        if (authentication == null) {
            return false;
        }
        for (GrantedAuthority authority : authentication.getAuthorities()) {
            String role = authority.getAuthority();
            if ("ADMIN".equals(role) || "ROLE_ADMIN".equals(role)) {
                return true;
            }
        }
        return false;
    }

    @GetMapping
    public String showFeedbackForm(Model model) {
        int currentUserId = userService.findUserId(new Users()).getId();
        List<Feedback> mySubmissions = feedbackRepository.findByUserId(currentUserId);
        model.addAttribute("mySubmissions", mySubmissions);
        return "feedback";
    }

    @PostMapping
    public String submitFeedback(
            @RequestParam("category") String category,
            @RequestParam("title") String title,
            @RequestParam("description") String description,
            @RequestParam(value = "area", required = false) String area,
            RedirectAttributes redirectAttributes) {

        String cleanCategory = (category != null) ? category.trim().toUpperCase() : "";
        String cleanTitle = (title != null) ? title.trim() : "";
        String cleanDescription = (description != null) ? description.trim() : "";
        String cleanArea = (area != null && !area.trim().isEmpty()) ? area.trim() : null;

        if (!VALID_CATEGORIES.contains(cleanCategory)) {
            redirectAttributes.addFlashAttribute("errorMessage", "Please select a valid feedback type.");
            return "redirect:/feedback";
        }
        if (cleanTitle.isEmpty() || cleanTitle.length() > 150) {
            redirectAttributes.addFlashAttribute("errorMessage", "Please provide a summary (1-150 characters).");
            return "redirect:/feedback";
        }
        if (cleanDescription.isEmpty() || cleanDescription.length() > 2000) {
            redirectAttributes.addFlashAttribute("errorMessage", "Please provide details (1-2000 characters).");
            return "redirect:/feedback";
        }
        if (cleanArea != null && cleanArea.length() > 64) {
            cleanArea = cleanArea.substring(0, 64);
        }

        int currentUserId = userService.findUserId(new Users()).getId();

        Feedback feedback = new Feedback();
        feedback.setUserId(currentUserId);
        feedback.setCategory(cleanCategory);
        feedback.setTitle(cleanTitle);
        feedback.setDescription(cleanDescription);
        feedback.setArea(cleanArea);

        int newId = feedbackRepository.create(feedback);
        if (newId > 0) {
            feedbackActivityRepository.logEvent(newId, currentUserId, "CREATED", null, "NEW", null, false);
            redirectAttributes.addFlashAttribute("successMessage", "Thanks! Ticket #" + newId + " has been submitted.");
            return "redirect:/feedback/" + newId;
        }

        redirectAttributes.addFlashAttribute("successMessage", "Thanks! Your feedback has been submitted.");
        return "redirect:/feedback";
    }

    @GetMapping("/{id}")
    public String viewTicket(
            @PathVariable("id") int id,
            Authentication authentication,
            Model model,
            RedirectAttributes redirectAttributes) {

        boolean admin = isAdmin(authentication);
        Feedback ticket = feedbackRepository.findById(id);
        if (ticket == null) {
            redirectAttributes.addFlashAttribute("errorMessage", "Ticket #" + id + " was not found.");
            return admin ? "redirect:/admin/feedback" : "redirect:/feedback";
        }

        int currentUserId = userService.findUserId(new Users()).getId();
        if (!admin && !Integer.valueOf(currentUserId).equals(ticket.getUserId())) {
            redirectAttributes.addFlashAttribute("errorMessage", "You do not have permission to view that ticket.");
            return "redirect:/feedback";
        }

        List<FeedbackActivity> activities = feedbackActivityRepository.findByFeedbackId(id, admin);
        model.addAttribute("ticket", ticket);
        model.addAttribute("activities", activities);
        model.addAttribute("isAdmin", admin);
        return "feedbackDetail";
    }

    @PostMapping("/{id}/comment")
    public String addComment(
            @PathVariable("id") int id,
            @RequestParam("comment") String comment,
            @RequestParam(value = "internalNote", required = false, defaultValue = "false") boolean internalNote,
            Authentication authentication,
            RedirectAttributes redirectAttributes) {

        boolean admin = isAdmin(authentication);
        Feedback ticket = feedbackRepository.findById(id);
        if (ticket == null) {
            redirectAttributes.addFlashAttribute("errorMessage", "Ticket #" + id + " was not found.");
            return admin ? "redirect:/admin/feedback" : "redirect:/feedback";
        }

        int currentUserId = userService.findUserId(new Users()).getId();
        if (!admin && !Integer.valueOf(currentUserId).equals(ticket.getUserId())) {
            redirectAttributes.addFlashAttribute("errorMessage", "You do not have permission to comment on that ticket.");
            return "redirect:/feedback";
        }

        if (!admin && ticket.isLocked()) {
            redirectAttributes.addFlashAttribute("errorMessage", "Comments on this ticket have been locked by an admin.");
            return "redirect:/feedback/" + id;
        }

        String cleanComment = (comment != null) ? comment.trim() : "";
        if (cleanComment.isEmpty() || cleanComment.length() > 2000) {
            redirectAttributes.addFlashAttribute("errorMessage", "Please enter a comment (1-2000 characters).");
            return "redirect:/feedback/" + id;
        }

        boolean isInternal = admin && internalNote;
        String eventType = isInternal ? "INTERNAL_NOTE" : "COMMENT";
        feedbackActivityRepository.logEvent(id, currentUserId, eventType, null, null, cleanComment, isInternal);

        redirectAttributes.addFlashAttribute("successMessage", isInternal ? "Internal note added." : "Comment added.");
        return "redirect:/feedback/" + id;
    }
}
