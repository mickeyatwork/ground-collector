package com.groundcollector.admin.controller;

import com.groundcollector.admin.repository.GroundRepository;
import com.groundcollector.admin.repository.TeamGroundHistoryRepository;
import com.groundcollector.admin.repository.TeamRepository;
import com.groundcollector.model.Competition;
import com.groundcollector.model.Grounds;
import com.groundcollector.model.TeamGroundHistory;
import com.groundcollector.model.Teams;
import com.groundcollector.service.CompetitionService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.*;

import java.util.*;

@Controller
@RequestMapping("/admin/dashboard")
public class AdminDashboardController {

    @Autowired
    private TeamRepository teamRepository;

    @Autowired
    private GroundRepository groundRepository;

    @Autowired
    private TeamGroundHistoryRepository teamGroundHistoryRepository;

    @Autowired
    private CompetitionService competitionService;

    private List<Teams> getAllTeamsSorted() {
        List<Teams> teams = new ArrayList<>();
        teamRepository.findAll().forEach(teams::add);
        teams.sort(Comparator.comparing(t -> t.getName() == null ? "" : t.getName().toLowerCase()));
        return teams;
    }

    private List<Grounds> getAllGroundsSorted() {
        List<Grounds> grounds = new ArrayList<>();
        groundRepository.findAll().forEach(grounds::add);
        grounds.sort(Comparator.comparing(g -> g.getName() == null ? "" : g.getName().toLowerCase()));
        return grounds;
    }

    private String emptyToNull(String value) {
        if (value == null || value.trim().isEmpty()) {
            return null;
        }
        return value.trim();
    }

    @GetMapping
    public String getDashboard(Model model) {
        model.addAttribute("teams", teamRepository.findAll());
        model.addAttribute("grounds", groundRepository.findAll());

        ArrayList<Competition> competitionList = new ArrayList<>();
        competitionService.populateDropdownLeaguesOnly(competitionList);
        model.addAttribute("competitionNames", competitionList);

        return "admin/dashboard";
    }

    @GetMapping("/addGround")
    public String addGroundForm(@RequestParam(value = "former", required = false) Boolean former, Model model) {
        Grounds ground = new Grounds();
        ground.setActive(!Boolean.TRUE.equals(former));
        model.addAttribute("ground", ground);
        model.addAttribute("isFormerMode", Boolean.TRUE.equals(former));
        model.addAttribute("teams", getAllTeamsSorted());
        return "admin/addGround";
    }

    @PostMapping("/addGround")
    public String createGround(
            @ModelAttribute("ground") Grounds newGround,
            @RequestParam(value = "previousTeamId", required = false) Integer previousTeamId,
            @RequestParam(value = "startYear", required = false) Integer startYear,
            @RequestParam(value = "endYear", required = false) Integer endYear,
            @RequestParam(value = "reason", required = false) String reason) {

        if (newGround.getActive() == null) {
            newGround.setActive(false);
        }
        Grounds savedGround = groundRepository.save(newGround);

        if (previousTeamId != null) {
            TeamGroundHistory history = new TeamGroundHistory(
                    previousTeamId,
                    savedGround.getId(),
                    startYear,
                    endYear,
                    emptyToNull(reason)
            );
            teamGroundHistoryRepository.save(history);
        }

        return "redirect:/admin/dashboard";
    }

    @GetMapping("/editTeam/{id}")
    public String editTeam(@PathVariable("id") int id, Model model) {
        Optional<Teams> teamOpt = teamRepository.findById(id);
        if (teamOpt.isPresent()) {
            model.addAttribute("team", teamOpt.get());

            List<Grounds> allGrounds = getAllGroundsSorted();
            Map<Integer, String> groundNamesById = new HashMap<>();
            for (Grounds g : allGrounds) {
                groundNamesById.put(g.getId(), g.getName());
            }

            List<TeamGroundHistory> historyList = teamGroundHistoryRepository.findByTeamId(id);
            model.addAttribute("historyList", historyList);
            model.addAttribute("groundNamesById", groundNamesById);
            model.addAttribute("grounds", allGrounds);
            return "admin/editTeam";
        }
        return "redirect:/admin/dashboard";
    }

    @PostMapping("/editTeam")
    public String saveTeam(@ModelAttribute("team") Teams updatedTeam) {
        Optional<Teams> existingTeamOpt = teamRepository.findById(updatedTeam.getId());
        if (existingTeamOpt.isPresent()) {
            Teams existingTeam = existingTeamOpt.get();
            existingTeam.setName(updatedTeam.getName());
            existingTeam.setCountry(updatedTeam.getCountry());
            existingTeam.setFounded(updatedTeam.getFounded());
            existingTeam.setLeagueId(updatedTeam.getLeagueId());
            existingTeam.setGroundId(updatedTeam.getGroundId());
            existingTeam.setLogo(updatedTeam.getLogo());

            teamRepository.save(existingTeam);
        }
        return "redirect:/admin/dashboard";
    }

    @PostMapping("/editTeam/{id}/addHistory")
    public String addTeamGroundHistory(
            @PathVariable("id") int teamId,
            @RequestParam("groundId") Integer groundId,
            @RequestParam(value = "startYear", required = false) Integer startYear,
            @RequestParam(value = "endYear", required = false) Integer endYear,
            @RequestParam(value = "reason", required = false) String reason) {

        if (groundId != null) {
            TeamGroundHistory history = new TeamGroundHistory(
                    teamId,
                    groundId,
                    startYear,
                    endYear,
                    emptyToNull(reason)
            );
            teamGroundHistoryRepository.save(history);
        }
        return "redirect:/admin/dashboard/editTeam/" + teamId;
    }

    @PostMapping("/editTeam/{id}/deleteHistory/{historyId}")
    public String deleteTeamGroundHistory(
            @PathVariable("id") int teamId,
            @PathVariable("historyId") int historyId) {
        teamGroundHistoryRepository.deleteById(historyId);
        return "redirect:/admin/dashboard/editTeam/" + teamId;
    }

    @GetMapping("/editGround/{id}")
    public String editGround(@PathVariable("id") int id, Model model) {
        Optional<Grounds> groundOpt = groundRepository.findById(id);
        if (groundOpt.isPresent()) {
            model.addAttribute("ground", groundOpt.get());

            List<Teams> allTeams = getAllTeamsSorted();
            Map<Integer, String> teamNamesById = new HashMap<>();
            for (Teams t : allTeams) {
                teamNamesById.put(t.getId(), t.getName());
            }

            List<TeamGroundHistory> historyList = teamGroundHistoryRepository.findByGroundId(id);
            model.addAttribute("historyList", historyList);
            model.addAttribute("teamNamesById", teamNamesById);
            model.addAttribute("teams", allTeams);
            return "admin/editGround";
        }
        return "redirect:/admin/dashboard";
    }

    @PostMapping("/editGround")
    public String saveGround(@ModelAttribute("ground") Grounds updatedGround) {
        Optional<Grounds> existingGroundOpt = groundRepository.findById(updatedGround.getId());
        if (existingGroundOpt.isPresent()) {
            Grounds existingGround = existingGroundOpt.get();
            existingGround.setName(updatedGround.getName());
            existingGround.setAliases(updatedGround.getAliases());
            existingGround.setCapacity(updatedGround.getCapacity());
            existingGround.setCity(updatedGround.getCity());
            existingGround.setBuilt(updatedGround.getBuilt());
            existingGround.setImage(updatedGround.getImage());
            existingGround.setActive(updatedGround.getActive() != null && updatedGround.getActive());
            existingGround.setLat(updatedGround.getLat());
            existingGround.setLng(updatedGround.getLng());

            groundRepository.save(existingGround);
        }
        return "redirect:/admin/dashboard";
    }

    @PostMapping("/editGround/{id}/addHistory")
    public String addGroundTeamHistory(
            @PathVariable("id") int groundId,
            @RequestParam("teamId") Integer teamId,
            @RequestParam(value = "startYear", required = false) Integer startYear,
            @RequestParam(value = "endYear", required = false) Integer endYear,
            @RequestParam(value = "reason", required = false) String reason) {

        if (teamId != null) {
            TeamGroundHistory history = new TeamGroundHistory(
                    teamId,
                    groundId,
                    startYear,
                    endYear,
                    emptyToNull(reason)
            );
            teamGroundHistoryRepository.save(history);
        }
        return "redirect:/admin/dashboard/editGround/" + groundId;
    }

    @PostMapping("/editGround/{id}/deleteHistory/{historyId}")
    public String deleteGroundTeamHistory(
            @PathVariable("id") int groundId,
            @PathVariable("historyId") int historyId) {
        teamGroundHistoryRepository.deleteById(historyId);
        return "redirect:/admin/dashboard/editGround/" + groundId;
    }
}
