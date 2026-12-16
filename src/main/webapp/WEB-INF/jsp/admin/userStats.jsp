<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<html lang="en">
<head>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width, initial-scale=1, shrink-to-fit=no">
    <title>User Statistics</title>
    <base href="${pageContext.request.contextPath}/">
    <link href="assets/css/bootstrap.min.css" rel="stylesheet" integrity="9IVa20McObhMr6JXg6G9MW6nh7IgLsddsd7zslDrJuIhyu15CCWzSx/uB57RaFQ8" crossorigin="anonymous">
    <link href="assets/css/style.css" rel="stylesheet">
    <style>
        .stat-card {
            text-align: center;
            padding: 1rem;
            height: 100%;
        }
        .stat-card .stat-value {
            font-size: 2rem;
            font-weight: 700;
            color: var(--gc-text, #F8FAFC);
            line-height: 1.2;
        }
        .stat-card .stat-label {
            font-size: 0.9rem;
            font-weight: 600;
            color: var(--gc-primary, #F59E0B);
            margin-top: 0.25rem;
        }
        .stat-card .stat-sub {
            font-size: 0.8rem;
            color: var(--gc-text-muted, #94A3B8);
        }
        th.sortable {
            cursor: pointer;
            user-select: none;
            white-space: nowrap;
        }
    </style>
</head>
<body>
<jsp:include page="/WEB-INF/jsp/header.jsp" />

<div class="container mt-4">
    <h1>User Statistics</h1>

    <!-- Summary Cards -->
    <div class="row mt-4">
        <div class="col-6 col-md-3 mb-3">
            <div class="card stat-card">
                <div class="stat-value">${totalUsers}</div>
                <div class="stat-label">Total Users</div>
                <div class="stat-sub">${activeUsers} active</div>
            </div>
        </div>
        <div class="col-6 col-md-3 mb-3">
            <div class="card stat-card">
                <div class="stat-value">${activeContributors}</div>
                <div class="stat-label">Contributors</div>
                <div class="stat-sub">users with 1+ entries</div>
            </div>
        </div>
        <div class="col-6 col-md-3 mb-3">
            <div class="card stat-card">
                <div class="stat-value">${totalEntries}</div>
                <div class="stat-label">Total Entries</div>
                <div class="stat-sub">all time</div>
            </div>
        </div>
        <div class="col-6 col-md-3 mb-3">
            <div class="card stat-card">
                <div class="stat-value">${entriesLast30Days}</div>
                <div class="stat-label">Last 30 Days</div>
                <div class="stat-sub">entries added</div>
            </div>
        </div>
    </div>

    <!-- Filters -->
    <div class="row mb-3 mt-2">
        <div class="col-md-6 mb-2 mb-md-0">
            <input type="text" id="statsSearch" class="form-control" placeholder="Search by username or name..." onkeyup="filterStatsTable()">
        </div>
        <div class="col-md-6">
            <select id="activityFilter" class="form-control" onchange="filterStatsTable()">
                <option value="all">All Users</option>
                <option value="contributors">Contributors Only (1+ entries)</option>
                <option value="inactive_contributors">No Entries Yet (0 entries)</option>
            </select>
        </div>
    </div>

    <!-- Per-User Stats Table -->
    <div class="table-responsive">
        <table class="table table-striped table-hover mb-0" id="userStatsTable">
            <thead>
                <tr>
                    <th class="sortable" onclick="sortStatsTable(0, 'text')">Username &#x21D5;</th>
                    <th class="sortable" onclick="sortStatsTable(1, 'text')">Name &#x21D5;</th>
                    <th class="sortable" onclick="sortStatsTable(2, 'text')">Status &#x21D5;</th>
                    <th class="sortable text-right" onclick="sortStatsTable(3, 'number')">Total Entries &#x21D5;</th>
                    <th class="sortable text-right" onclick="sortStatsTable(4, 'number')">Unique Grounds &#x21D5;</th>
                    <th class="sortable text-right" onclick="sortStatsTable(5, 'number')">Last 30 Days &#x21D5;</th>
                    <th class="sortable" onclick="sortStatsTable(6, 'date')">Last Entry Added &#x21D5;</th>
                </tr>
            </thead>
            <tbody>
                <c:forEach items="${userStats}" var="stat">
                    <tr data-entries="${stat.totalEntries}">
                        <td><c:out value="${stat.username}" /></td>
                        <td><c:out value="${stat.firstName}" /> <c:out value="${stat.lastName}" /></td>
                        <td>
                            <span class="badge ${stat.enabled == 1 ? 'badge-success' : 'badge-danger'}">
                                ${stat.enabled == 1 ? 'Active' : 'Inactive'}
                            </span>
                        </td>
                        <td class="text-right font-weight-bold">${stat.totalEntries}</td>
                        <td class="text-right">${stat.uniqueGrounds}</td>
                        <td class="text-right">${stat.entriesLast30Days}</td>
                        <td data-sort="${stat.lastEntrySortKey != null ? stat.lastEntrySortKey : ''}">
                            <c:choose>
                                <c:when test="${not empty stat.lastEntryDate}">
                                    <c:out value="${stat.lastEntryDate}" />
                                </c:when>
                                <c:otherwise>
                                    <span class="text-muted">&mdash;</span>
                                </c:otherwise>
                            </c:choose>
                        </td>
                    </tr>
                </c:forEach>
            </tbody>
        </table>
    </div>
</div>

<script>
    function filterStatsTable() {
        var search = document.getElementById('statsSearch').value.toLowerCase();
        var activity = document.getElementById('activityFilter').value;
        var rows = document.querySelectorAll('#userStatsTable tbody tr');

        rows.forEach(function (row) {
            var username = row.cells[0].textContent.toLowerCase();
            var name = row.cells[1].textContent.toLowerCase();
            var entries = parseInt(row.getAttribute('data-entries'), 10) || 0;

            var matchesSearch = !search || username.indexOf(search) !== -1 || name.indexOf(search) !== -1;
            var matchesActivity = true;
            if (activity === 'contributors') {
                matchesActivity = entries > 0;
            } else if (activity === 'inactive_contributors') {
                matchesActivity = entries === 0;
            }

            row.style.display = (matchesSearch && matchesActivity) ? '' : 'none';
        });
    }

    var sortDirections = {};
    function sortStatsTable(colIndex, type) {
        var table = document.getElementById('userStatsTable');
        var tbody = table.tBodies[0];
        var rows = Array.from(tbody.rows);

        var asc = sortDirections[colIndex] === undefined
            ? (type === 'text')
            : !sortDirections[colIndex];
        sortDirections[colIndex] = asc;

        rows.sort(function (a, b) {
            var valA, valB;
            if (type === 'number') {
                valA = parseInt(a.cells[colIndex].textContent.trim(), 10) || 0;
                valB = parseInt(b.cells[colIndex].textContent.trim(), 10) || 0;
                return asc ? valA - valB : valB - valA;
            } else if (type === 'date') {
                valA = a.cells[colIndex].getAttribute('data-sort') || '';
                valB = b.cells[colIndex].getAttribute('data-sort') || '';
                return asc ? valA.localeCompare(valB) : valB.localeCompare(valA);
            } else {
                valA = a.cells[colIndex].textContent.trim().toLowerCase();
                valB = b.cells[colIndex].textContent.trim().toLowerCase();
                return asc ? valA.localeCompare(valB) : valB.localeCompare(valA);
            }
        });

        rows.forEach(function (row) {
            tbody.appendChild(row);
        });
    }
</script>
</body>
</html>
