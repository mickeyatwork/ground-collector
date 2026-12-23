package com.groundcollector.controller;

import com.fasterxml.jackson.core.JsonProcessingException;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.groundcollector.model.ChecklistEntry;
import com.groundcollector.model.Competition;
import com.groundcollector.model.Grounds;
import com.groundcollector.service.CompetitionService;
import com.groundcollector.service.GroundsService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;

import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

@Controller
public class ChecklistController {

    private static final ObjectMapper OBJECT_MAPPER = new ObjectMapper();

    @Autowired
    private GroundsService groundsService;

    @Autowired
    private CompetitionService competitionService;

    @GetMapping("groundChecklist")
    public String getGroundChecklist(Model model) throws JsonProcessingException {
        List<Grounds> allGrounds = groundsService.findAllChecklistGrounds();
        List<ChecklistEntry> userEntries = groundsService.findChecklistEntriesForCurrentUser();

        ArrayList<Competition> leagues = new ArrayList<>();
        competitionService.populateDropdownLeaguesOnly(leagues);

        List<Map<String, Object>> groundsPayload = new ArrayList<>(allGrounds.size());
        boolean hasNationalGrounds = false;
        for (Grounds g : allGrounds) {
            boolean isNational = Boolean.TRUE.equals(g.getNational());
            if (isNational) {
                hasNationalGrounds = true;
            }
            Map<String, Object> item = new HashMap<>();
            item.put("id", g.getId());
            item.put("name", g.getName() != null ? g.getName() : "");
            item.put("homeTeam", g.getHomeTeam() != null ? g.getHomeTeam() : "");
            item.put("active", !Boolean.FALSE.equals(g.getActive()));
            item.put("leagueId", g.getLeagueId());
            item.put("national", isNational);
            groundsPayload.add(item);
        }

        String groundsJson = OBJECT_MAPPER.writeValueAsString(groundsPayload).replace("</", "<\\/");
        String entriesJson = OBJECT_MAPPER.writeValueAsString(userEntries).replace("</", "<\\/");

        model.addAttribute("leagues", leagues);
        model.addAttribute("hasNationalGrounds", hasNationalGrounds);
        model.addAttribute("groundsJson", groundsJson);
        model.addAttribute("entriesJson", entriesJson);

        return "groundChecklist";
    }
}
