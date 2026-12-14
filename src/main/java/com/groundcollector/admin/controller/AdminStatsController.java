package com.groundcollector.admin.controller;

import com.groundcollector.admin.model.UserStats;
import com.groundcollector.admin.repository.AdminStatsRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;

import java.util.List;

@Controller
@RequestMapping("/admin/stats")
public class AdminStatsController {

    @Autowired
    private AdminStatsRepository adminStatsRepository;

    @GetMapping
    public String viewUserStats(Model model) {
        List<UserStats> userStats = adminStatsRepository.findAllUserStats();

        int totalUsers = userStats.size();
        int activeUsers = 0;
        int activeContributors = 0;
        int totalEntries = 0;
        int entriesLast30Days = 0;

        for (UserStats u : userStats) {
            if (u.getEnabled() == 1) {
                activeUsers++;
            }
            if (u.getTotalEntries() > 0) {
                activeContributors++;
            }
            totalEntries += u.getTotalEntries();
            entriesLast30Days += u.getEntriesLast30Days();
        }

        model.addAttribute("userStats", userStats);
        model.addAttribute("totalUsers", totalUsers);
        model.addAttribute("activeUsers", activeUsers);
        model.addAttribute("activeContributors", activeContributors);
        model.addAttribute("totalEntries", totalEntries);
        model.addAttribute("entriesLast30Days", entriesLast30Days);

        return "admin/userStats";
    }
}
