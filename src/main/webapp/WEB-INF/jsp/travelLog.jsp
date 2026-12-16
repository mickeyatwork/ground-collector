<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="form" uri="http://www.springframework.org/tags/form" %>
<%@ taglib prefix="spring" uri="http://www.springframework.org/tags" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="sec" uri="http://www.springframework.org/security/tags" %>

<html lang="en">
<head>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width, initial-scale=1, shrink-to-fit=no">
    <meta name="description" content="">
    <title>Travel Log</title>
    <!-- Bootstrap core CSS -->
    <link href="assets/css/bootstrap.min.css" rel="stylesheet" integrity="9IVa20McObhMr6JXg6G9MW6nh7IgLsddsd7zslDrJuIhyu15CCWzSx/uB57RaFQ8" crossorigin="anonymous">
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

<div class="container">
    <div class="gc-home-header">
        <div>
            <h1 class="mb-1">Travel Log</h1>
            <p class="text-muted mb-0">Entries ordered by latest</p>
        </div>
        <a href="newEntry" class="btn btn-primary">+ New Entry</a>
    </div>

    <%-- TODO Pagination needed for long lists --%>
    <c:choose>
        <c:when test="${empty travelLogList}">
            <div class="gc-fixture-card">
                <p class="text-muted mb-2">You haven't logged any matches yet.</p>
                <a href="newEntry" class="btn btn-sm btn-primary">Log your first match</a>
            </div>
        </c:when>
        <c:otherwise>
            <div class="gc-log-list">
                <c:forEach items="${travelLogList}" var="entry" varStatus="loop">
                    <div class="gc-fixture-card">
                        <div class="gc-card-topbar">
                            <span class="text-muted">
                                <c:out value="${entry.dateVisited}" />
                                <c:if test="${not empty entry.competition}">
                                    &nbsp;&middot;&nbsp;<c:out value="${entry.competition}" />
                                </c:if>
                            </span>
                            <div class="gc-card-actions">
                                <a href="editEntry?entId=${entry.id}">Edit</a>
                                <a class="text-danger" href="deleteEntry?entId=${entry.id}">Delete</a>
                            </div>
                        </div>

                        <div class="gc-scoreboard">
                            <div class="gc-team gc-team-home">
                                <img class="gc-team-badge" src="${entry.homeBadge}" alt="">
                                <span class="gc-team-name"><c:out value="${entry.homeTeam}" /></span>
                            </div>
                            <div class="gc-score-wrap">
                                <span class="gc-score-pill"><c:out value="${entry.score}" /></span>
                            </div>
                            <div class="gc-team gc-team-away">
                                <img class="gc-team-badge" src="${entry.awayBadge}" alt="">
                                <span class="gc-team-name"><c:out value="${entry.awayTeam}" /></span>
                            </div>
                        </div>

                        <div class="gc-fixture-meta">
                            <div>
                                <span class="gc-meta-label">Venue</span>
                                <span><c:out value="${entry.ground}" /></span>
                            </div>
                            <div>
                                <span class="gc-meta-label">Competition</span>
                                <span><c:out value="${entry.competition}" /></span>
                            </div>
                            <div>
                                <span class="gc-meta-label">Date</span>
                                <span><c:out value="${entry.dateVisited}" /></span>
                            </div>
                        </div>

                        <c:if test="${not empty entry.notes}">
                            <div class="gc-fixture-notes">
                                <span class="gc-meta-label">Notes</span>
                                <p class="gc-notes-text"><c:out value="${entry.notes}" /></p>
                            </div>
                        </c:if>
                    </div>
                </c:forEach>
            </div>
        </c:otherwise>
    </c:choose>
</div>
</body>
</html>
