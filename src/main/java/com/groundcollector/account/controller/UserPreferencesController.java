package com.groundcollector.account.controller;

import com.groundcollector.account.model.UserProfile;
import com.groundcollector.account.service.UserPreferencesService;
import com.groundcollector.model.Teams;
import com.groundcollector.service.TeamsService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.security.authentication.UsernamePasswordAuthenticationToken;
import org.springframework.security.core.Authentication;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;

import java.util.ArrayList;

@Controller
@RequestMapping("/preferences")
public class UserPreferencesController {

    @Autowired
    private UserPreferencesService userPreferencesService;

    @Autowired
    private TeamsService teamsService;

    @GetMapping
    public String showPreferences(Authentication authentication, Model model) {
        UserProfile profile = userPreferencesService.getProfileByUsername(authentication.getName());
        ArrayList<Teams> teamsList = new ArrayList<>();
        teamsService.populateDropdown(teamsList);

        model.addAttribute("profile", profile);
        model.addAttribute("teamName", teamsList);
        return "preferences";
    }

    @PostMapping("/profile")
    public String updateProfile(Authentication authentication,
                                @RequestParam("firstName") String firstName,
                                @RequestParam("lastName") String lastName,
                                @RequestParam("favouriteTeam") int favouriteTeam,
                                RedirectAttributes redirectAttributes) {
        UserProfile profile = userPreferencesService.getProfileByUsername(authentication.getName());
        try {
            userPreferencesService.updateProfile(profile.getId(), firstName, lastName, favouriteTeam);
            redirectAttributes.addFlashAttribute("profileSuccess", "Your profile details have been updated.");
        } catch (IllegalArgumentException ex) {
            redirectAttributes.addFlashAttribute("profileError", ex.getMessage());
        }
        return "redirect:/preferences";
    }

    @PostMapping("/username")
    public String updateUsername(Authentication authentication,
                                 @RequestParam("newUsername") String newUsername,
                                 RedirectAttributes redirectAttributes) {
        String currentUsername = authentication.getName();
        UserProfile profile = userPreferencesService.getProfileByUsername(currentUsername);
        try {
            String updatedUsername = userPreferencesService.updateUsername(profile.getId(), currentUsername, newUsername);

            // Refresh the active SecurityContext so subsequent requests use the new username
            Authentication updatedAuth = new UsernamePasswordAuthenticationToken(
                    updatedUsername,
                    authentication.getCredentials(),
                    authentication.getAuthorities()
            );
            SecurityContextHolder.getContext().setAuthentication(updatedAuth);

            redirectAttributes.addFlashAttribute("usernameSuccess",
                    "Your username has been updated to " + updatedUsername + ". Please use it next time you log in.");
        } catch (IllegalArgumentException ex) {
            redirectAttributes.addFlashAttribute("usernameError", ex.getMessage());
        }
        return "redirect:/preferences";
    }

    @PostMapping("/password")
    public String changePassword(Authentication authentication,
                                 @RequestParam("currentPassword") String currentPassword,
                                 @RequestParam("newPassword") String newPassword,
                                 @RequestParam("confirmPassword") String confirmPassword,
                                 RedirectAttributes redirectAttributes) {
        String currentUsername = authentication.getName();
        UserProfile profile = userPreferencesService.getProfileByUsername(currentUsername);
        try {
            userPreferencesService.changePassword(
                    profile.getId(), currentUsername, currentPassword, newPassword, confirmPassword);
            redirectAttributes.addFlashAttribute("passwordSuccess", "Your password has been changed.");
        } catch (IllegalArgumentException ex) {
            redirectAttributes.addFlashAttribute("passwordError", ex.getMessage());
        }
        return "redirect:/preferences";
    }
}
