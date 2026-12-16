<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="form" uri="http://www.springframework.org/tags/form" %>
<%@ taglib prefix="spring" uri="http://www.springframework.org/tags" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="sec" uri="http://www.springframework.org/security/tags"%>


<html lang="en">
<head>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width, initial-scale=1, shrink-to-fit=no">
    <meta name="description" content="">
    <title>Home</title>
    <!-- Bootstrap core CSS -->
    <link href="assets/css/bootstrap.min.css" rel="stylesheet" integrity="9IVa20McObhMr6JXg6G9MW6nh7IgLsddsd7zslDrJuIhyu15CCWzSx/uB57RaFQ8" crossorigin="anonymous">
    <link href="assets/css/style.css" rel="stylesheet">

    <meta name="theme-color" content="#090E1A">

    <style>
        .error {
            color: var(--gc-danger-text, #fca5a5);
        }

        img[src=""] {
            display: none;
        }
    </style>
    <!-- Custom styles for this template-->
    <link href="navbar-top.css" rel="stylesheet">
</head>
<body>

<jsp:include page="/WEB-INF/jsp/header.jsp" />

<div class="container">
    <!-- Header row with quick actions -->
    <div class="gc-home-header">
        <div>
            <h1 class="mb-1">Recent Activity &amp; Stats</h1>
            <p class="text-muted mb-0">Your matchday overview and latest ground visited</p>
        </div>
        <div class="d-flex flex-wrap" style="gap: 0.5rem;">
            <a href="map" class="btn btn-secondary">View Map</a>
            <a href="newEntry" class="btn btn-primary">+ New Entry</a>
        </div>
    </div>

    <!-- Summary Stat Cards -->
    <div class="row">
        <div class="col-6 col-md-4 mb-3">
            <div class="gc-stat-card">
                <div class="gc-stat-value">${logCount.logCount}</div>
                <div class="gc-stat-label">Matches Logged</div>
            </div>
        </div>
        <div class="col-6 col-md-4 mb-3">
            <div class="gc-stat-card">
                <div class="gc-stat-value">${logCount.uniqueVisitCount}</div>
                <div class="gc-stat-label">Grounds Visited</div>
            </div>
        </div>
        <div class="col-12 col-md-4 mb-3">
            <div class="gc-stat-card">
                <div class="gc-stat-value-sm">
                    <c:choose>
                        <c:when test="${empty mostVisited}">
                            <span class="text-muted">—</span>
                        </c:when>
                        <c:otherwise>
                            <c:forEach items="${mostVisited}" var="mv" varStatus="loop">
                                <div>${mv.visitedGround} <span class="text-muted">(${mv.visitCount})</span></div>
                            </c:forEach>
                        </c:otherwise>
                    </c:choose>
                </div>
                <div class="gc-stat-label">Most Visited</div>
            </div>
        </div>
    </div>

    <!-- Most Recent Entry -->
    <div class="d-flex align-items-center justify-content-between mt-3 mb-2">
        <h3 class="mb-0">Most Recent Entry</h3>
        <a href="travelLog" class="small font-weight-bold">View Travel Log &rarr;</a>
    </div>

    <div class="gc-fixture-card">
        <c:choose>
            <c:when test="${menu.id==0}">
                <p class="text-muted mb-2">No match entries logged yet.</p>
                <a href="newEntry" class="btn btn-sm btn-primary">Log your first match</a>
            </c:when>
            <c:otherwise>
                <div class="gc-scoreboard">
                    <div class="gc-team gc-team-home">
                        <img class="gc-team-badge" src="${menu.homeBadge}" alt="">
                        <span class="gc-team-name"><c:out value="${menu.homeTeam}" /></span>
                    </div>
                    <div class="gc-score-wrap">
                        <span class="gc-score-pill"><c:out value="${menu.score}" /></span>
                    </div>
                    <div class="gc-team gc-team-away">
                        <img class="gc-team-badge" src="${menu.awayBadge}" alt="">
                        <span class="gc-team-name"><c:out value="${menu.awayTeam}" /></span>
                    </div>
                </div>

                <div class="gc-fixture-meta">
                    <div>
                        <span class="gc-meta-label">Venue</span>
                        <span><c:out value="${menu.ground}" /></span>
                    </div>
                    <div>
                        <span class="gc-meta-label">Competition</span>
                        <span><c:out value="${menu.competition}" /></span>
                    </div>
                    <div>
                        <span class="gc-meta-label">Date</span>
                        <span><c:out value="${menu.dateVisited}" /></span>
                    </div>
                </div>

                <c:if test="${not empty menu.notes}">
                    <div class="gc-fixture-notes">
                        <span class="gc-meta-label">Notes</span>
                        <p class="gc-notes-text"><c:out value="${menu.notes}" /></p>
                    </div>
                </c:if>
            </c:otherwise>
        </c:choose>
    </div>

    <div class="control-group">
    </div>
</div>
</body>
</html>
