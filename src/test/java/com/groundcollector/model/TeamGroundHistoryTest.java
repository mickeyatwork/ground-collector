package com.groundcollector.model;

import org.junit.jupiter.api.Test;

import static org.junit.jupiter.api.Assertions.assertEquals;

class TeamGroundHistoryTest {

    @Test
    void formatYearsWithBothStartAndEnd() {
        assertEquals("1913\u20132006", TeamGroundHistory.formatYears(1913, 2006));
    }

    @Test
    void formatYearsWithStartOnly() {
        assertEquals("From 1913", TeamGroundHistory.formatYears(1913, null));
    }

    @Test
    void formatYearsWithEndOnly() {
        assertEquals("Until 2006", TeamGroundHistory.formatYears(null, 2006));
    }

    @Test
    void formatYearsWithNeither() {
        assertEquals("", TeamGroundHistory.formatYears(null, null));
    }

    @Test
    void formatReasonLabels() {
        assertEquals("Demolished", TeamGroundHistory.formatReasonLabel("DEMOLISHED"));
        assertEquals("Relocation", TeamGroundHistory.formatReasonLabel("RELOCATION"));
        assertEquals("Ground Share", TeamGroundHistory.formatReasonLabel("GROUND_SHARE"));
        assertEquals("Temporary", TeamGroundHistory.formatReasonLabel("TEMPORARY"));
        assertEquals("Name Change", TeamGroundHistory.formatReasonLabel("NAME_CHANGE"));
        assertEquals("", TeamGroundHistory.formatReasonLabel(null));
        assertEquals("", TeamGroundHistory.formatReasonLabel("   "));
    }

    @Test
    void instanceGetFormattedYearsMatchesStaticHelper() {
        TeamGroundHistory history = new TeamGroundHistory(1, 2, 1904, 2016, "DEMOLISHED");
        assertEquals("1904\u20132016", history.getFormattedYears());
    }
}
