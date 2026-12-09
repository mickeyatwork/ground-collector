package com.groundcollector.admin.repository;

import com.groundcollector.model.TeamGroundHistory;
import org.springframework.data.repository.CrudRepository;

import java.util.List;

public interface TeamGroundHistoryRepository extends CrudRepository<TeamGroundHistory, Integer> {
    List<TeamGroundHistory> findByGroundId(Integer groundId);

    List<TeamGroundHistory> findByTeamId(Integer teamId);
}
