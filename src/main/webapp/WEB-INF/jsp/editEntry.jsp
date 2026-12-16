<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="form" uri="http://www.springframework.org/tags/form" %>
<%@ taglib prefix="spring" uri="http://www.springframework.org/tags" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="th" uri="http://www.springframework.org/tags/form" %>
<%@ taglib prefix="sec" uri="http://www.springframework.org/security/tags" %>

<html lang="en">
<head>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width, initial-scale=1, shrink-to-fit=no">
    <meta name="description" content="">
    <title>Edit Entry</title>
    <!-- Bootstrap core CSS -->
    <link href="assets/css/bootstrap.min.css" rel="stylesheet" integrity="9IVa20McObhMr6JXg6G9MW6nh7IgLsddsd7zslDrJuIhyu15CCWzSx/uB57RaFQ8" crossorigin="anonymous">
    <!-- Select2 CSS (loaded before style.css so Stadium Dusk dark theme applies) -->
    <link href="https://cdn.jsdelivr.net/npm/select2@4.1.0-rc.0/dist/css/select2.min.css" rel="stylesheet" />
    <link href="assets/css/style.css" rel="stylesheet">

    <meta name="theme-color" content="#090E1A">

    <style>
        .error {
            color: var(--gc-danger-text, #fca5a5);
        }
    </style>
    <!-- Custom styles for this template -->
    <link href="navbar-top.css" rel="stylesheet">
</head>
<body>
<jsp:include page="/WEB-INF/jsp/header.jsp" />

<div class="container gc-form-container">
    <div class="gc-home-header">
        <div>
            <h1 class="mb-1">Edit Entry</h1>
            <p class="text-muted mb-0">Update the details for this match entry</p>
        </div>
        <a href="travelLog" class="btn btn-secondary btn-sm">Back to Travel Log</a>
    </div>

    <form:form modelAttribute="editEntry">
        <form:errors path="*" cssClass="errorblock mb-3 p-3" element="div" />

        <div class="form-row">
            <div class="form-group col-md-6">
                <label for="homeTeamId">Home Team</label>
                <div class="gc-team-select-wrap">
                    <select name="homeTeamId" id="homeTeamId" class="form-control" onchange="document.getElementById('homeBadge').src=$(this).find('option:selected').data('img')" required>
                        <option value="${editingEntry.homeTeamId}" data-img="${editingLog.homeBadge}">${editingLog.homeTeam}</option>
                        <c:forEach items="${competitionNames}" var="competitionName" varStatus="loop">
                            <c:if test="${ competitionName.type  == 'League'}">
                                <optgroup label="${competitionName.name}">
                                    <c:forEach items="${teamName}" var="teamName" varStatus="loop">
                                        <c:if test="${ teamName.leagueId == competitionName.id}">
                                            <option value="${teamName.id}" data-img="${teamName.logo}">
                                                ${teamName.name}
                                            </option>
                                        </c:if>
                                    </c:forEach>
                                </optgroup>
                            </c:if>
                        </c:forEach>
                    </select>
                    <img id="homeBadge" class="gc-badge-preview" src="${editingLog.homeBadge}" alt="">
                </div>
            </div>

            <div class="form-group col-md-6">
                <label for="awayTeamId">Away Team</label>
                <div class="gc-team-select-wrap">
                    <select name="awayTeamId" id="awayTeamId" class="form-control" onchange="document.getElementById('awayBadge').src=$(this).find('option:selected').data('img')" required>
                        <option value="${editingEntry.awayTeamId}" data-img="${editingLog.awayBadge}">${editingLog.awayTeam}</option>
                        <c:forEach items="${competitionNames}" var="competitionName" varStatus="loop">
                            <c:if test="${ competitionName.type  == 'League'}">
                                <optgroup label="${competitionName.name}">
                                    <c:forEach items="${teamName}" var="teamName" varStatus="loop">
                                        <c:if test="${ teamName.leagueId == competitionName.id}">
                                            <option value="${teamName.id}" data-img="${teamName.logo}">
                                                ${teamName.name}
                                            </option>
                                        </c:if>
                                    </c:forEach>
                                </optgroup>
                            </c:if>
                        </c:forEach>
                    </select>
                    <img id="awayBadge" class="gc-badge-preview" src="${editingLog.awayBadge}" alt="">
                </div>
            </div>
        </div>

        <div class="form-row">
            <div class="form-group col-md-6">
                <label for="groundId">Venue</label>
                <select name="groundId" id="groundId" class="form-control" required>
                    <option value="${editingEntry.groundId}">${editingLog.ground}</option>
                    <c:forEach items="${groundsName}" var="groundsName" varStatus="loop">
                        <option value="${groundsName.id}">
                            ${groundsName.name} (${groundsName.homeTeam})
                        </option>
                    </c:forEach>
                </select>
            </div>

            <div class="form-group col-md-6">
                <label for="competitionId">Competition</label>
                <select name="competitionId" id="competitionId" class="form-control" required>
                    <option value="${editingEntry.competitionId}">${editingLog.competition}</option>
                    <c:forEach items="${competitionNames}" var="competitionName" varStatus="loop">
                        <option value="${competitionName.id}">
                            ${competitionName.name}
                        </option>
                    </c:forEach>
                </select>
            </div>
        </div>

        <div class="form-row">
            <div class="form-group col-md-6">
                <label for="dateVisited">Date Visited</label>
                <input type="date" id="dateVisited" value="${editingLog.dateVisited}" name="dateVisited" class="form-control" required />
            </div>

            <div class="form-group col-md-6">
                <label for="homeScore">Score</label>
                <div class="gc-score-inputs">
                    <input type="text" id="homeScore" name="homeScore" value="${editHomeScore}" class="form-control gc-score-input" inputmode="numeric" min="0" required />
                    <span class="gc-score-dash">&ndash;</span>
                    <input type="text" id="awayScore" name="awayScore" value="${editAwayScore}" class="form-control gc-score-input" inputmode="numeric" min="0" required />
                </div>
            </div>
        </div>

        <div class="form-group">
            <label for="notes">Notes <span class="text-muted font-weight-normal">(optional)</span></label>
            <input type="text" id="notes" name="notes" value="<c:out value='${editingLog.notes}'/>" class="form-control"/>
        </div>

        <hr class="gc-divider">

        <div class="d-flex flex-wrap align-items-center" style="gap: 0.75rem;">
            <input type="submit" class="btn btn-primary px-4" role="button" value="Save Changes" />
            <a href="travelLog" class="btn btn-outline-secondary">Cancel</a>
        </div>
    </form:form>
</div>

<script src="https://cdnjs.cloudflare.com/ajax/libs/jquery/3.3.1/jquery.min.js"></script>
<!-- Select2 JS library -->
<script src="https://cdn.jsdelivr.net/npm/select2@4.1.0-rc.0/dist/js/select2.min.js"></script>
<!-- Custom scripts for dropdown search functionality -->
<script src="assets/js/editEntry.js"></script>
</body>
</html>
