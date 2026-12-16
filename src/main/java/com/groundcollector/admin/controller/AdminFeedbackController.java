package com.groundcollector.admin.controller;

import com.groundcollector.model.Feedback;
import com.groundcollector.model.Users;
import com.groundcollector.repository.FeedbackActivityRepository;
import com.groundcollector.repository.FeedbackRepository;
import com.groundcollector.service.UserService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;

import java.util.Arrays;
import java.util.HashSet;
import java.util.List;
import java.util.Set;

@Controller
@RequestMapping("/admin/feedback")
public class AdminFeedbackController {

    private static final Set<String> VALID_STATUSES =
            new HashSet<>(Arrays.asList("NEW", "IN_REVIEW", "RESOLVED", "DISMISSED"));

    private static final Set<String> VALID_CATEGORIES =
            new HashSet<>(Arrays.asList("BUG", "IMPROVEMENT", "FEEDBACK"));

    @Autowired
    private FeedbackRepository feedbackRepository;

    @Autowired
    private FeedbackActivityRepository feedbackActivityRepository;

    @Autowired
    private UserService userService;

    @GetMapping
    public String listFeedback(Model model) {
        List<Feedback> items = feedbackRepository.findAll();

        int totalCount = items.size();
        int newCount = 0;
        int bugCount = 0;
        int improvementCount = 0;

        for (Feedback item : items) {
            if ("NEW".equals(item.getStatus())) {
                newCount++;
            }
            if ("BUG".equals(item.getCategory())) {
                bugCount++;
            } else if ("IMPROVEMENT".equals(item.getCategory())) {
                improvementCount++;
            }
        }

        model.addAttribute("feedbackItems", items);
        model.addAttribute("totalCount", totalCount);
        model.addAttribute("newCount", newCount);
        model.addAttribute("bugCount", bugCount);
        model.addAttribute("improvementCount", improvementCount);

        return "admin/feedbackManagement";
    }

    @PostMapping("/update")
    public String updateFeedback(
            @RequestParam("id") int id,
            @RequestParam("status") String status,
            @RequestParam(value = "adminNotes", required = false) String adminNotes,
            @RequestParam(value = "returnTo", required = false) String returnTo,
            RedirectAttributes redirectAttributes) {

        String redirectTarget = "detail".equals(returnTo) ? "redirect:/feedback/" + id : "redirect:/admin/feedback";

        String cleanStatus = (status != null) ? status.trim().toUpperCase() : "";
        if (!VALID_STATUSES.contains(cleanStatus)) {
            redirectAttributes.addFlashAttribute("errorMessage", "Invalid status selected.");
            return redirectTarget;
        }

        Feedback existing = feedbackRepository.findById(id);
        if (existing == null) {
            redirectAttributes.addFlashAttribute("errorMessage", "Feedback item #" + id + " not found.");
            return "redirect:/admin/feedback";
        }

        String oldStatus = existing.getStatus();
        if ("detail".equals(returnTo)) {
            feedbackRepository.updateStatus(id, cleanStatus);
        } else {
            String cleanNotes = (adminNotes != null && !adminNotes.trim().isEmpty()) ? adminNotes.trim() : null;
            feedbackRepository.updateStatusAndNotes(id, cleanStatus, cleanNotes);
        }

        if (oldStatus == null || !oldStatus.equals(cleanStatus)) {
            int currentUserId = userService.findUserId(new Users()).getId();
            feedbackActivityRepository.logEvent(id, currentUserId, "STATUS_CHANGE", oldStatus, cleanStatus, null, false);
        }

        redirectAttributes.addFlashAttribute("successMessage", "Ticket #" + id + " updated.");
        return redirectTarget;
    }

    @PostMapping("/editDetails")
    public String editDetails(
            @RequestParam("id") int id,
            @RequestParam("category") String category,
            @RequestParam(value = "area", required = false) String area,
            @RequestParam("title") String title,
            RedirectAttributes redirectAttributes) {

        String redirectTarget = "redirect:/feedback/" + id;

        String cleanCategory = (category != null) ? category.trim().toUpperCase() : "";
        String cleanTitle = (title != null) ? title.trim() : "";
        String cleanArea = (area != null && !area.trim().isEmpty()) ? area.trim() : null;

        if (!VALID_CATEGORIES.contains(cleanCategory)) {
            redirectAttributes.addFlashAttribute("errorMessage", "Invalid ticket type selected.");
            return redirectTarget;
        }
        if (cleanTitle.isEmpty() || cleanTitle.length() > 150) {
            redirectAttributes.addFlashAttribute("errorMessage", "Summary must be 1-150 characters.");
            return redirectTarget;
        }
        if (cleanArea != null && cleanArea.length() > 64) {
            cleanArea = cleanArea.substring(0, 64);
        }

        Feedback existing = feedbackRepository.findById(id);
        if (existing == null) {
            redirectAttributes.addFlashAttribute("errorMessage", "Ticket #" + id + " not found.");
            return "redirect:/admin/feedback";
        }

        String oldCategory = existing.getCategory();
        String oldAreaDisplay = (existing.getArea() != null && !existing.getArea().trim().isEmpty())
                ? existing.getArea().trim() : "General";
        String newAreaDisplay = (cleanArea != null) ? cleanArea : "General";
        String oldTitle = existing.getTitle() != null ? existing.getTitle() : "";

        boolean changed = false;
        int currentUserId = userService.findUserId(new Users()).getId();

        if (!cleanCategory.equals(oldCategory) || !newAreaDisplay.equals(oldAreaDisplay) || !cleanTitle.equals(oldTitle)) {
            feedbackRepository.updateDetails(id, cleanCategory, cleanArea, cleanTitle);
        }

        if (oldCategory == null || !oldCategory.equals(cleanCategory)) {
            feedbackActivityRepository.logEvent(id, currentUserId, "CATEGORY_CHANGE", oldCategory, cleanCategory, null, false);
            changed = true;
        }
        if (!oldAreaDisplay.equals(newAreaDisplay)) {
            feedbackActivityRepository.logEvent(id, currentUserId, "AREA_CHANGE", oldAreaDisplay, newAreaDisplay, null, false);
            changed = true;
        }
        if (!oldTitle.equals(cleanTitle)) {
            feedbackActivityRepository.logEvent(id, currentUserId, "TITLE_CHANGE", null, null,
                    "\"" + oldTitle + "\" \u2192 \"" + cleanTitle + "\"", false);
            changed = true;
        }

        redirectAttributes.addFlashAttribute("successMessage",
                changed ? "Ticket #" + id + " details updated." : "No changes were made.");
        return redirectTarget;
    }

    @PostMapping("/lock")
    public String toggleLock(
            @RequestParam("id") int id,
            @RequestParam("locked") boolean locked,
            @RequestParam(value = "returnTo", required = false) String returnTo,
            RedirectAttributes redirectAttributes) {

        String redirectTarget = "detail".equals(returnTo) ? "redirect:/feedback/" + id : "redirect:/admin/feedback";
        Feedback existing = feedbackRepository.findById(id);
        if (existing == null) {
            redirectAttributes.addFlashAttribute("errorMessage", "Feedback item #" + id + " not found.");
            return "redirect:/admin/feedback";
        }

        if (existing.isLocked() != locked) {
            feedbackRepository.updateLocked(id, locked);
            int currentUserId = userService.findUserId(new Users()).getId();
            feedbackActivityRepository.logEvent(
                    id,
                    currentUserId,
                    locked ? "LOCKED" : "UNLOCKED",
                    null,
                    null,
                    null,
                    false
            );
        }

        redirectAttributes.addFlashAttribute("successMessage",
                locked ? "Comments locked on ticket #" + id + "." : "Comments unlocked on ticket #" + id + ".");
        return redirectTarget;
    }

    @PostMapping("/delete")
    public String deleteFeedback(
            @RequestParam("id") int id,
            RedirectAttributes redirectAttributes) {
        feedbackRepository.deleteById(id);
        redirectAttributes.addFlashAttribute("successMessage", "Ticket #" + id + " deleted.");
        return "redirect:/admin/feedback";
    }
}
