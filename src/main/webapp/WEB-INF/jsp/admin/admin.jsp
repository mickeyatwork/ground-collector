<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<html lang="en">
<head>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width, initial-scale=1, shrink-to-fit=no">
    <title>Data Sync — Admin</title>
    <link href="assets/css/bootstrap.min.css" rel="stylesheet" integrity="9IVa20McObhMr6JXg6G9MW6nh7IgLsddsd7zslDrJuIhyu15CCWzSx/uB57RaFQ8" crossorigin="anonymous">
    <link href="assets/css/style.css" rel="stylesheet">
    <meta name="theme-color" content="#090E1A">
</head>
<body>
<jsp:include page="/WEB-INF/jsp/header.jsp" />

<div class="container mt-4 mb-5" style="max-width: 820px;">
    <div class="gc-home-header">
        <div>
            <h1 class="mb-1">Data Sync</h1>
            <p class="text-muted mb-0">Import and sync football API data for leagues, teams, and grounds</p>
        </div>
        <a href="${pageContext.request.contextPath}/admin/dashboard" class="btn btn-secondary">Back to Dashboard</a>
    </div>

    <div class="card mt-3">
        <div class="card-body">
            <h3 class="mb-2">League Sync Pipeline</h3>
            <p class="text-muted small mb-3">Run these three steps in order when importing or refreshing a league from the API.</p>
            <div class="list-group list-group-flush">
                <a href="${pageContext.request.contextPath}/groundsUpdate" class="list-group-item list-group-item-action d-flex justify-content-between align-items-center" style="background: transparent; border-color: var(--gc-border);">
                    <div>
                        <strong>1. Fetch Ground Data by League</strong>
                        <div class="small text-muted">Pull stadium details from the Football API for a league</div>
                    </div>
                    <span class="btn btn-sm btn-primary">Open</span>
                </a>
                <a href="${pageContext.request.contextPath}/teamsUpdate" class="list-group-item list-group-item-action d-flex justify-content-between align-items-center" style="background: transparent; border-color: var(--gc-border);">
                    <div>
                        <strong>2. Fetch Team Data by League</strong>
                        <div class="small text-muted">Pull teams and badges for a selected league and season</div>
                    </div>
                    <span class="btn btn-sm btn-primary">Open</span>
                </a>
                <a href="${pageContext.request.contextPath}/mapGrounds" class="list-group-item list-group-item-action d-flex justify-content-between align-items-center" style="background: transparent; border-color: var(--gc-border);">
                    <div>
                        <strong>3. Map Teams to Home Grounds</strong>
                        <div class="small text-muted">Link imported teams to their corresponding home grounds</div>
                    </div>
                    <span class="btn btn-sm btn-primary">Open</span>
                </a>
            </div>
        </div>
    </div>

    <div class="card mt-4">
        <div class="card-body">
            <h3 class="mb-2">Targeted API Updates</h3>
            <p class="text-muted small mb-3">For manual edits to individual teams, leagues, or grounds (including former grounds), use the <a href="${pageContext.request.contextPath}/admin/dashboard">Admin Dashboard</a>.</p>
            <div class="list-group list-group-flush">
                <a href="${pageContext.request.contextPath}/individualTeamUpdate" class="list-group-item list-group-item-action d-flex justify-content-between align-items-center" style="background: transparent; border-color: var(--gc-border);">
                    <div>
                        <strong>Individual Team API Update</strong>
                        <div class="small text-muted">Fetch and update a single team's record from the API</div>
                    </div>
                    <span class="btn btn-sm btn-secondary">Open</span>
                </a>
                <a href="${pageContext.request.contextPath}/fieldUpdate" class="list-group-item list-group-item-action d-flex justify-content-between align-items-center" style="background: transparent; border-color: var(--gc-border);">
                    <div>
                        <strong>Fetch Specific Field Data by League</strong>
                        <div class="small text-muted">Refresh a single field across all teams in a league</div>
                    </div>
                    <span class="btn btn-sm btn-secondary">Open</span>
                </a>
            </div>
        </div>
    </div>

    <div class="alert alert-info mt-4" role="alert">
        <strong>Note on adding a new league:</strong> Ensure the league's database ID and corresponding API ID have been added anywhere marked <code>ADDING_LEAGUES</code> in the codebase before running the sync pipeline.
    </div>
</div>
</body>
</html>
