package com.groundcollector.repository;

import com.groundcollector.model.ChecklistEntry;
import com.groundcollector.model.Grounds;
import com.groundcollector.model.TeamGroundHistory;
import com.groundcollector.model.Teams;
import com.groundcollector.model.Users;
import com.groundcollector.service.UserService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.core.RowMapper;
import org.springframework.stereotype.Repository;

import javax.sql.DataSource;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;
import java.util.Map;

@Repository
public class GroundsRepositoryImpl implements GroundsRepository {

    @Autowired
    public DataSource dataSource;

    @Autowired
    public UserService userService;

    Users users = new Users();

    String groundName = "";

    @Override
    public Grounds findIdByName(Teams teams, String str) {

        TeamsRepositoryImpl teamsRepositoryImpl = new TeamsRepositoryImpl();

        Grounds grounds = new Grounds();
        groundName = str;
        JdbcTemplate template = new JdbcTemplate(dataSource);
        for (Map<String, Object> groundList : template.queryForList("SELECT id,name FROM grounds WHERE name = ?",
                groundName)) {

            grounds.setId((Integer) groundList.get("id"));
            grounds.setName((String) groundList.get("name"));

            teamsRepositoryImpl.updateGround(teams, (Integer) groundList.get("id"));

            System.out.println("Team: " + teams.getName());
            System.out.println("Ground ID: " + groundList.get("id"));
            System.out.println("Ground Name: " + groundList.get("name"));

        }

        return grounds;
    }

    @Override
    public Grounds findGroundsByName(String groundName) {

        Grounds ground = new Grounds();

        System.out.println("Is ground name set here already?: " + ground.getName());
        ground.setName(groundName);

        JdbcTemplate template = new JdbcTemplate(dataSource);
        for (Map<String, Object> groundList : template.queryForList("SELECT id,capacity,built,image FROM grounds WHERE name = ?",
                ground.getName())) {

            ground.setId((Integer) groundList.get("id"));
            ground.setCapacity((String) groundList.get("capacity"));
            ground.setBuilt((Integer) groundList.get("built"));
            ground.setImage((String) groundList.get("image"));

            System.out.println("Ground ID: " + groundList.get("id"));
            System.out.println("Ground Name: " + groundList.get("name"));

        }

        return ground;
    }

    @Override
    public List<Grounds> populateDropdown(List<Grounds> dropdown) {
        JdbcTemplate template = new JdbcTemplate(dataSource);

        String sql = "SELECT g.id, g.name, COALESCE(g.active, true) AS active, " +
                "COALESCE(t.league_id, prev.league_id, 0) AS league_id, " +
                "COALESCE(t.name, prev.team_name) AS teamName " +
                "FROM grounds g " +
                "LEFT JOIN teams t ON t.ground_id = g.id " +
                "LEFT JOIN LATERAL (" +
                "    SELECT pt.name AS team_name, pt.league_id " +
                "    FROM team_ground_history tgh " +
                "    JOIN teams pt ON pt.id = tgh.team_id " +
                "    WHERE tgh.ground_id = g.id " +
                "    ORDER BY tgh.end_year DESC NULLS LAST, tgh.id DESC " +
                "    LIMIT 1" +
                ") prev ON true " +
                "ORDER BY teamName, g.name ASC";

        template.query(sql, new RowMapper<List<Grounds>>() {

                    public List<Grounds> mapRow(ResultSet result, int rowNum) throws SQLException {
                        boolean active = result.getBoolean("active");
                        String teamName = result.getString("teamName");
                        if (!active) {
                            teamName = (teamName != null && !teamName.isEmpty()) ? teamName + " - Former" : "Former";
                        }
                        dropdown.add(new Grounds(result.getInt("id"), result.getString("name"), teamName));
                        return dropdown;
                    }

                }
        );
        return dropdown;
    }

    @Override
    public ArrayList<Grounds> geoLocationData(ArrayList<Grounds> geoLoc) {
        JdbcTemplate template = new JdbcTemplate(dataSource);

        String sql = "SELECT g.id, g.name, g.lat, g.lng, g.capacity, g.city, " +
                "COALESCE(g.active, true) AS active, " +
                "COALESCE(t.name, prev.team_name) AS homeTeam, " +
                "COALESCE(t.logo, prev.team_logo) AS logo, " +
                "COALESCE(t.league_id, prev.league_id, 0) AS league_id, " +
                "COALESCE(t.nation, prev.nation, false) AS is_national, " +
                "prev.start_year, prev.end_year, prev.reason AS history_reason " +
                "FROM grounds g " +
                "LEFT JOIN teams t ON t.ground_id = g.id " +
                "LEFT JOIN LATERAL (" +
                "    SELECT tgh.start_year, tgh.end_year, tgh.reason, " +
                "           pt.name AS team_name, pt.logo AS team_logo, pt.league_id, pt.nation " +
                "    FROM team_ground_history tgh " +
                "    JOIN teams pt ON pt.id = tgh.team_id " +
                "    WHERE tgh.ground_id = g.id " +
                "    ORDER BY tgh.end_year DESC NULLS LAST, tgh.id DESC " +
                "    LIMIT 1" +
                ") prev ON true " +
                "WHERE g.lat IS NOT NULL AND g.lat != '' AND g.lng IS NOT NULL AND g.lng != ''";

        template.query(sql, new RowMapper<List<Grounds>>() {

                    public List<Grounds> mapRow(ResultSet result, int rowNum) throws SQLException {
                        boolean active = result.getBoolean("active");
                        Integer startYear = (Integer) result.getObject("start_year");
                        Integer endYear = (Integer) result.getObject("end_year");
                        String formerYears = !active ? TeamGroundHistory.formatYears(startYear, endYear) : "";
                        String historyReason = !active ? TeamGroundHistory.formatReasonLabel(result.getString("history_reason")) : "";

                        geoLoc.add(new Grounds(
                                result.getInt("id"),
                                result.getString("name"),
                                result.getString("lat"),
                                result.getString("lng"),
                                result.getString("capacity"),
                                result.getString("city"),
                                result.getString("homeTeam"),
                                result.getString("logo"),
                                result.getInt("league_id"),
                                active,
                                formerYears,
                                historyReason,
                                result.getBoolean("is_national")
                        ));
                        return geoLoc;
                    }

                }
        );
        return geoLoc;
    }

    @Override
    public List<Grounds> geoLocationVisited(List<Grounds> geoLocVisited) {

        int currentUserId = userService.findUserId(users).getId();
        JdbcTemplate template = new JdbcTemplate(dataSource);

        String sql = "SELECT g.id, g.name, g.lat, g.lng, g.capacity, g.city, " +
                "COALESCE(g.active, true) AS active, " +
                "COALESCE(t.name, prev.team_name) AS homeTeam, " +
                "COALESCE(t.logo, prev.team_logo) AS logo, " +
                "COALESCE(t.league_id, prev.league_id, 0) AS league_id, " +
                "COALESCE(t.nation, prev.nation, false) AS is_national, " +
                "prev.start_year, prev.end_year, prev.reason AS history_reason " +
                "FROM grounds g " +
                "LEFT JOIN teams t ON t.ground_id = g.id " +
                "LEFT JOIN LATERAL (" +
                "    SELECT tgh.start_year, tgh.end_year, tgh.reason, " +
                "           pt.name AS team_name, pt.logo AS team_logo, pt.league_id, pt.nation " +
                "    FROM team_ground_history tgh " +
                "    JOIN teams pt ON pt.id = tgh.team_id " +
                "    WHERE tgh.ground_id = g.id " +
                "    ORDER BY tgh.end_year DESC NULLS LAST, tgh.id DESC " +
                "    LIMIT 1" +
                ") prev ON true " +
                "WHERE g.lat IS NOT NULL AND g.lat != '' AND g.lng IS NOT NULL AND g.lng != '' " +
                "AND g.id IN (SELECT DISTINCT ground_id FROM entries WHERE user_id = ?)";

        template.query(sql, new RowMapper<List<Grounds>>() {

                    public List<Grounds> mapRow(ResultSet result, int rowNum) throws SQLException {
                        boolean active = result.getBoolean("active");
                        Integer startYear = (Integer) result.getObject("start_year");
                        Integer endYear = (Integer) result.getObject("end_year");
                        String formerYears = !active ? TeamGroundHistory.formatYears(startYear, endYear) : "";
                        String historyReason = !active ? TeamGroundHistory.formatReasonLabel(result.getString("history_reason")) : "";

                        geoLocVisited.add(new Grounds(
                                result.getInt("id"),
                                result.getString("name"),
                                result.getString("lat"),
                                result.getString("lng"),
                                result.getString("capacity"),
                                result.getString("city"),
                                result.getString("homeTeam"),
                                result.getString("logo"),
                                result.getInt("league_id"),
                                active,
                                formerYears,
                                historyReason,
                                result.getBoolean("is_national")
                        ));
                        return geoLocVisited;
                    }

                }, currentUserId
        );
        return geoLocVisited;
    }

    @Override
    public Grounds findGroundById(Grounds ground, Integer groundId) {

        JdbcTemplate template = new JdbcTemplate(dataSource);

        for (Map<String, Object> groundsList : template.queryForList("SELECT id,name FROM grounds WHERE id = ?",
                groundId)) {

            ground.setName((String) groundsList.get("name"));
            ground.setId((Integer) groundsList.get("ground_id"));

        }

        return ground;
    }

    @Override
    public Grounds findGroundDetailsByName(Grounds ground, String groundName, JdbcTemplate template) {

        for (Map<String, Object> individualGround : template.queryForList("SELECT id, name,capacity, image, built, active, lat, lng FROM grounds WHERE name = ?",
                groundName)) {

            ground.setId((Integer) individualGround.get("id"));
            ground.setName((String) individualGround.get("name"));
            ground.setImage((String) individualGround.get("image"));
            ground.setCapacity((String) individualGround.get("capacity"));
            ground.setBuilt((Integer) individualGround.get("built"));
            ground.setActive((Boolean) individualGround.get("active"));
            ground.setLng((String) individualGround.get("lng"));
            ground.setLat((String) individualGround.get("lat"));

        }

        return ground;
    }

    @Override
    public boolean existsByName(String name) {

        return false;
    }

    @Override
    public Grounds updateGroundDetails(Grounds ground, Integer groundId, JdbcTemplate template) {

        template.update("UPDATE grounds SET capacity = ?, image = ? WHERE id = ? ",
                ground.getCapacity(),
                ground.getImage(),
                groundId);

        return ground;
    }

    @Override
    public Boolean groundDetailsAllMatch(Grounds ground, String groundName, JdbcTemplate template) {

        Integer groundId = 0;

        System.out.println("Check ground details before querying against them: " + ground.toString());

        for (Map<String, Object> groundList : template.queryForList("SELECT id FROM grounds " +
                        "WHERE capacity = ? AND city = ?",
                ground.getCapacity(),
                ground.getCity())) {

            ground.setId((Integer) groundList.get("id"));

        }

        groundId = ground.getId();
        System.out.println("Checking ground ID before boolean check: " + groundId);
        if(!groundId.equals(0)){
            return true;
        }

        return false;
    }

    @Override
    public Grounds findGroundNameByDetails(Grounds ground, JdbcTemplate template) {

        System.out.println("ground details just before executing query: " + ground.getCapacity() + ", " + ground.getCity() + ", " + ground.getLat() + ", " + ground.getLng());

        String sql;

        // TODO this first IF will always be true currently as there's no way to pull the lat and lng from the db, meaning they're always null
        if (ground.getLat() == null || ground.getLng() == null){

            sql = "SELECT id, name, aliases, lat, lng  FROM grounds WHERE capacity = ? AND city = ?";

            System.out.println("Searching using capacity and city");

            for (Map<String, Object> groundList : template.queryForList(sql, ground.getCapacity(), ground.getCity())) {

                ground.setId((Integer) groundList.get("id"));
                ground.setName((String) groundList.get("name"));
                ground.setAliases((String) groundList.get("aliases"));
                ground.setLat((String) groundList.get("lat"));
                ground.setLng((String) groundList.get("lng"));

            }
        }
        else {
            sql = "SELECT id, name, aliases  FROM grounds WHERE lat = ? AND lng = ?";

            System.out.println("Searching using lat and lng");

            for (Map<String, Object> groundList : template.queryForList(sql, ground.getLat(), ground.getLng())) {

                ground.setId((Integer) groundList.get("id"));
                ground.setName((String) groundList.get("name"));
                ground.setAliases((String) groundList.get("aliases"));
            }
        }
        System.out.println("ground details after executing query: " + ground.getName() + ", " + ground.getId());

        return ground;
    }

    @Override
    public Grounds updateGroundName(Grounds ground, String newGroundName, JdbcTemplate template) {

        if (ground.getAliases() == null) {
        /*template.update("UPDATE grounds SET name = ?, aliases = ? WHERE id = ? ",
                newGroundName,
                ground.getName(),
                ground.getId());
         */

            System.out.println("IF statement is true - update here would be new Name: " + newGroundName + ", new Aliases: " + ground.getName());

        } else {
             /*template.update("UPDATE grounds SET name = ?, aliases = ? WHERE id = ? ",
                newGroundName,
                ground.getName() + "," + ground.getAliases(),
                ground.getId());
         */

            System.out.println("ELSE - update here would be new Name: " + newGroundName + ", new Aliases: " + ground.getName() + "," + ground.getAliases());

        }

        System.out.println("update here would be new Name: " + newGroundName + ", new Aliases: " + ground.getName() + "," + ground.getAliases());
        return ground;
    }


    @Override
    public List<Grounds> populateChecklist(List<Grounds> checklist, List<Grounds> visitedChecklist) {
        JdbcTemplate template = new JdbcTemplate(dataSource);

        java.util.Set<Integer> visitedIds = new java.util.HashSet<>();
        if (visitedChecklist != null) {
            for (Grounds ground : visitedChecklist) {
                if (ground != null && ground.getId() != null) {
                    visitedIds.add(ground.getId());
                }
            }
        }

        String sql = "SELECT g.id, g.name, " +
                "STRING_AGG(DISTINCT t.name, ' / ') AS teamName " +
                "FROM grounds g " +
                "LEFT JOIN teams t ON t.ground_id = g.id " +
                "WHERE COALESCE(g.active, true) = true " +
                "GROUP BY g.id, g.name " +
                "ORDER BY teamName ASC NULLS LAST, g.name ASC";

        for (Map<String, Object> row : template.queryForList(sql)) {
            Integer id = (Integer) row.get("id");
            if (id != null && visitedIds.contains(id)) {
                continue;
            }
            Grounds remaining = new Grounds(id, (String) row.get("name"), (String) row.get("teamName"));
            remaining.setActive(true);
            checklist.add(remaining);
        }
        return checklist;
    }

    @Override
    public List<Grounds> populateVisitedChecklist(List<Grounds> visitedChecklist) {
        JdbcTemplate template = new JdbcTemplate(dataSource);

        int currentUserId = userService.findUserId(users).getId();

        String sql = "SELECT g.id, g.name, COALESCE(g.active, true) AS active, " +
                "COALESCE(STRING_AGG(DISTINCT t.name, ' / '), prev.team_name) AS teamName " +
                "FROM entries e " +
                "JOIN grounds g ON g.id = e.ground_id " +
                "LEFT JOIN teams t ON g.id = t.ground_id " +
                "LEFT JOIN LATERAL (" +
                "    SELECT pt.name AS team_name " +
                "    FROM team_ground_history tgh " +
                "    JOIN teams pt ON pt.id = tgh.team_id " +
                "    WHERE tgh.ground_id = g.id " +
                "    ORDER BY tgh.end_year DESC NULLS LAST, tgh.id DESC " +
                "    LIMIT 1" +
                ") prev ON true " +
                "WHERE e.user_id = ? " +
                "GROUP BY g.id, g.name, COALESCE(g.active, true), prev.team_name " +
                "ORDER BY g.name ASC";

        for (Map<String, Object> groundList : template.queryForList(sql, currentUserId)) {
            Grounds visitedGround = new Grounds();
            visitedGround.setId((Integer) groundList.get("id"));
            visitedGround.setName((String) groundList.get("name"));
            Boolean active = (Boolean) groundList.get("active");
            visitedGround.setActive(active);
            String teamName = (String) groundList.get("teamName");
            if (Boolean.FALSE.equals(active)) {
                teamName = (teamName != null && !teamName.isEmpty()) ? teamName + " - Former" : "Former";
            }
            visitedGround.setHomeTeam(teamName);
            visitedChecklist.add(visitedGround);
        }

        return visitedChecklist;
    }

    @Override
    public List<Grounds> findAllChecklistGrounds() {
        JdbcTemplate template = new JdbcTemplate(dataSource);
        List<Grounds> grounds = new ArrayList<>();

        String sql = "SELECT g.id, g.name, COALESCE(g.active, true) AS active, " +
                "COALESCE(STRING_AGG(DISTINCT t.name, ' / '), prev.team_name) AS teamName, " +
                "COALESCE(MIN(t.league_id), prev.league_id) AS league_id, " +
                "COALESCE(BOOL_OR(t.nation), prev.nation, false) AS is_national " +
                "FROM grounds g " +
                "LEFT JOIN teams t ON t.ground_id = g.id " +
                "LEFT JOIN LATERAL (" +
                "    SELECT pt.name AS team_name, pt.league_id, pt.nation " +
                "    FROM team_ground_history tgh " +
                "    JOIN teams pt ON pt.id = tgh.team_id " +
                "    WHERE tgh.ground_id = g.id " +
                "    ORDER BY tgh.end_year DESC NULLS LAST, tgh.id DESC " +
                "    LIMIT 1" +
                ") prev ON true " +
                "GROUP BY g.id, g.name, COALESCE(g.active, true), prev.team_name, prev.league_id, prev.nation " +
                "ORDER BY g.name ASC";

        for (Map<String, Object> row : template.queryForList(sql)) {
            Grounds g = new Grounds();
            g.setId(((Number) row.get("id")).intValue());
            g.setName((String) row.get("name"));
            Boolean active = (Boolean) row.get("active");
            g.setActive(active != null ? active : Boolean.TRUE);
            g.setHomeTeam((String) row.get("teamName"));
            Object leagueObj = row.get("league_id");
            if (leagueObj instanceof Number) {
                g.setLeagueId(((Number) leagueObj).intValue());
            }
            g.setNational(Boolean.TRUE.equals(row.get("is_national")));
            grounds.add(g);
        }
        return grounds;
    }

    @Override
    public List<ChecklistEntry> findChecklistEntriesForCurrentUser() {
        JdbcTemplate template = new JdbcTemplate(dataSource);
        int currentUserId = userService.findUserId(users).getId();
        List<ChecklistEntry> entries = new ArrayList<>();

        String sql = "SELECT e.ground_id, " +
                "to_char(e.date_visited, 'yyyy-MM-dd') AS date_iso, " +
                "to_char(e.date_visited, 'dd/MM/yyyy') AS date_display, " +
                "ht.name AS home_team, " +
                "at.name AS away_team, " +
                "e.score, " +
                "c.name AS competition " +
                "FROM entries e " +
                "LEFT JOIN teams ht ON ht.id = e.home_team_id " +
                "LEFT JOIN teams at ON at.id = e.away_team_id " +
                "LEFT JOIN competition c ON c.id = e.competition_id " +
                "WHERE e.user_id = ? AND e.ground_id IS NOT NULL " +
                "ORDER BY e.date_visited DESC, e.id DESC";

        for (Map<String, Object> row : template.queryForList(sql, currentUserId)) {
            ChecklistEntry entry = new ChecklistEntry();
            entry.setGroundId(((Number) row.get("ground_id")).intValue());
            entry.setDateIso((String) row.get("date_iso"));
            entry.setDateDisplay((String) row.get("date_display"));
            entry.setHomeTeam((String) row.get("home_team"));
            entry.setAwayTeam((String) row.get("away_team"));
            entry.setScore((String) row.get("score"));
            entry.setCompetition((String) row.get("competition"));
            entries.add(entry);
        }
        return entries;
    }
}
