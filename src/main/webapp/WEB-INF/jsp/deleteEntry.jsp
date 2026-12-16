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
    <title>Delete Entry</title>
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

<div class="container gc-form-container">
    <div class="gc-home-header">
        <div>
            <h1 class="mb-1">Delete Entry</h1>
            <p class="text-muted mb-0">Review this match entry before deleting it</p>
        </div>
        <a href="travelLog" class="btn btn-secondary btn-sm">Back to Travel Log</a>
    </div>

    <form:form modelAttribute="deleteEntry">
        <form:errors path="*" cssClass="errorblock mb-3 p-3" element="div" />

        <div class="gc-fixture-card mb-4" style="border-left-color: var(--gc-danger);">
            <div class="gc-scoreboard">
                <div class="gc-team gc-team-home">
                    <img class="gc-team-badge" src="${deletingLog.homeBadge}" alt="">
                    <span class="gc-team-name"><c:out value="${deletingLog.homeTeam}" /></span>
                </div>
                <div class="gc-score-wrap">
                    <span class="gc-score-pill"><c:out value="${deletingLog.score}" /></span>
                </div>
                <div class="gc-team gc-team-away">
                    <img class="gc-team-badge" src="${deletingLog.awayBadge}" alt="">
                    <span class="gc-team-name"><c:out value="${deletingLog.awayTeam}" /></span>
                </div>
            </div>

            <div class="gc-fixture-meta">
                <div>
                    <span class="gc-meta-label">Venue</span>
                    <span><c:out value="${deletingLog.ground}" /></span>
                </div>
                <div>
                    <span class="gc-meta-label">Competition</span>
                    <span><c:out value="${deletingLog.competition}" /></span>
                </div>
                <div>
                    <span class="gc-meta-label">Date</span>
                    <span><c:out value="${deletingLog.dateVisited}" /></span>
                </div>
            </div>

            <c:if test="${not empty deletingLog.notes}">
                <div class="gc-fixture-notes">
                    <span class="gc-meta-label">Notes</span>
                    <p class="gc-notes-text"><c:out value="${deletingLog.notes}" /></p>
                </div>
            </c:if>
        </div>

        <div class="alert alert-danger" role="alert">
            Proceeding will <strong>permanently</strong> delete this match entry from your travel log. This action cannot be undone.
        </div>

        <div class="d-flex flex-wrap align-items-center" style="gap: 0.75rem;">
            <input type="submit" class="btn btn-danger px-4" role="button" value="Delete Entry" />
            <a href="travelLog" class="btn btn-outline-secondary">Cancel</a>
        </div>
    </form:form>
</div>
</body>
</html>
