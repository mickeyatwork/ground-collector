package com.groundcollector.admin.controller;

import com.groundcollector.admin.api.FieldUpdateParser;
import com.groundcollector.admin.api.GroundToTeamMapper;
import com.groundcollector.admin.api.GroundsApiJsonParser;
import com.groundcollector.admin.api.IndividualTeamUpdateParser;
import com.groundcollector.admin.api.TeamsApiJsonParser;
import com.groundcollector.admin.model.Admin;
import com.groundcollector.admin.repository.AdminRepository;
import com.groundcollector.admin.repository.GroundRepository;
import com.groundcollector.admin.repository.TeamRepository;
import com.groundcollector.admin.repository.UpdatesRepository;
import com.groundcollector.model.Competition;
import com.groundcollector.model.Grounds;
import com.groundcollector.service.CompetitionService;
import com.groundcollector.service.GroundsService;
import com.groundcollector.utils.ApiConfig;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.validation.BindingResult;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.ModelAttribute;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;

import javax.sql.DataSource;
import javax.validation.Valid;
import java.util.ArrayList;

@Controller
public class AdminController {

    @Autowired
    private TeamRepository teamRepository;

    @Autowired
    private GroundRepository groundRepository;

    @Autowired
    private AdminRepository adminRepository;

    @Autowired
    private UpdatesRepository updatesRepository;

    @Autowired
    private GroundsService groundsService;

    @Autowired
    private CompetitionService competitionService;

    @Autowired
    public DataSource dataSource;

    @Autowired
    public ApiConfig apiConfig;

    @GetMapping("admin")
    public String getAdmin(@ModelAttribute("admin") Admin admin) {
        return "admin/admin";
    }

    @GetMapping("teamsUpdate")
    public String getTeamsMenu(@ModelAttribute("adminTeams") Admin admin, Model model) {
        ArrayList<Competition> competitionList = new ArrayList<>();
        competitionService.populateDropdownLeaguesOnly(competitionList);
        model.addAttribute("competitionNames", competitionList);
        return "admin/teamsUpdate";
    }

    @GetMapping("groundsUpdate")
    public String getGroundsMenu(@ModelAttribute("adminGrounds") Admin admin, Model model) {
        ArrayList<Competition> competitionList = new ArrayList<>();
        competitionService.populateDropdownLeaguesOnly(competitionList);
        model.addAttribute("competitionNames", competitionList);
        return "admin/groundsUpdate";
    }

    @GetMapping("mapGrounds")
    public String getGroundMappingMenu(@ModelAttribute("mapGrounds") Admin admin, Model model) {
        ArrayList<Competition> competitionList = new ArrayList<>();
        competitionService.populateDropdownLeaguesOnly(competitionList);
        model.addAttribute("competitionNames", competitionList);
        return "admin/mapGrounds";
    }

    @GetMapping("individualTeamUpdate")
    public String getTeamUpdateMenu(@ModelAttribute("teamUpdate") Admin admin, Model model) {
        ArrayList<Competition> competitionList = new ArrayList<>();
        competitionService.populateDropdownLeaguesOnly(competitionList);
        model.addAttribute("competitionNames", competitionList);

        ArrayList<Grounds> groundsList = new ArrayList<>();
        groundsService.populateDropdown(groundsList);
        model.addAttribute("groundsName", groundsList);

        return "admin/individualTeamUpdate";
    }

    @GetMapping("fieldUpdate")
    public String getFieldMenu(@ModelAttribute("adminField") Admin admin, Model model) {
        ArrayList<Competition> competitionList = new ArrayList<>();
        competitionService.populateDropdownLeaguesOnly(competitionList);
        model.addAttribute("competitionNames", competitionList);
        return "admin/fieldUpdate";
    }

    @PostMapping("teamsUpdate")
    public String addTeams(@Valid @ModelAttribute("adminTeams") Admin admin,
                           BindingResult result,
                           RedirectAttributes redirectAttributes) {
        if (result.hasErrors()) {
            return "redirect:/teamsUpdate";
        }

        admin = adminRepository.getLeagueId(admin);

        try {
            if (admin.getLeagueId() == 0) {
                int[] allLeagues = {39, 40, 41, 42, 43};
                for (int league : allLeagues) {
                    TeamsApiJsonParser parser = new TeamsApiJsonParser();
                    parser.setLeagueIdForApi(league);
                    parser.setSeason(admin.getSeason());
                    parser.insertTeam(teamRepository, apiConfig);
                }
            } else {
                TeamsApiJsonParser parser = new TeamsApiJsonParser();
                parser.setLeagueIdForApi(admin.getLeagueId());
                parser.setSeason(admin.getSeason());
                parser.insertTeam(teamRepository, apiConfig);
            }
            redirectAttributes.addFlashAttribute("successMessage", "Teams updated successfully!");
        } catch (Exception e) {
            redirectAttributes.addFlashAttribute("errorMessage", "Failed to update teams: " + e.getMessage());
        }

        return "redirect:/teamsUpdate";
    }

    @PostMapping("groundsUpdate")
    public String addGrounds(@Valid @ModelAttribute("adminGrounds") Admin admin,
                             BindingResult result,
                             RedirectAttributes redirectAttributes) {
        if (result.hasErrors()) {
            return "redirect:/groundsUpdate";
        }

        try {
            GroundsApiJsonParser parser = new GroundsApiJsonParser();
            parser.setLeagueIdForApi(admin.getLeagueId());
            JdbcTemplate template = new JdbcTemplate(dataSource);
            parser.insertGround(groundRepository, template, apiConfig);
            redirectAttributes.addFlashAttribute("successMessage", "Grounds updated successfully!");
        } catch (Exception e) {
            redirectAttributes.addFlashAttribute("errorMessage", "Failed to update grounds: " + e.getMessage());
        }

        return "redirect:/groundsUpdate";
    }

    @PostMapping("mapGrounds")
    public String mapGrounds(@Valid @ModelAttribute("mapGrounds") Admin admin,
                             BindingResult result,
                             RedirectAttributes redirectAttributes) {
        if (result.hasErrors()) {
            return "redirect:/mapGrounds";
        }

        admin = adminRepository.getLeagueId(admin);

        try {
            GroundToTeamMapper parser = new GroundToTeamMapper();
            parser.setLeagueIdForApi(admin.getLeagueId());
            parser.matchGroundsToTeams(updatesRepository, apiConfig);
            redirectAttributes.addFlashAttribute("successMessage", "Teams and Grounds mapped successfully!");
        } catch (Exception e) {
            redirectAttributes.addFlashAttribute("errorMessage", "Failed to map grounds: " + e.getMessage());
        }

        return "redirect:/mapGrounds";
    }

    @PostMapping("individualTeamUpdate")
    public String updateTeam(@Valid @ModelAttribute("teamUpdate") Admin admin,
                             BindingResult result) {
        if (result.hasErrors()) {
            return "admin/teamsUpdate";
        }

        admin = adminRepository.getTeamName(admin);
        admin.setTeamName(admin.getTeamName().replaceAll("\\s+", "%20"));

        IndividualTeamUpdateParser parser = new IndividualTeamUpdateParser();
        parser.setTeamNameForApi(admin.getTeamName());
        parser.setLeagueId(admin.getLeagueId());
        parser.setGroundId(admin.getGroundId());
        parser.updateTeam(updatesRepository, apiConfig);

        return "admin/admin";
    }

    @PostMapping("fieldUpdate")
    public String addField(@Valid @ModelAttribute("adminField") Admin admin,
                           BindingResult result) {
        if (result.hasErrors()) {
            return "admin/teamsUpdate";
        }

        FieldUpdateParser parser = new FieldUpdateParser();
        admin = adminRepository.getLeagueId(admin);
        parser.setLeagueIdForApi(admin.getLeagueId());
        parser.setUpdateFieldName(admin.getUpdateFieldName());

        JdbcTemplate template = new JdbcTemplate(dataSource);
        parser.insertTeam(teamRepository, template, apiConfig);

        return "admin/admin";
    }
}
