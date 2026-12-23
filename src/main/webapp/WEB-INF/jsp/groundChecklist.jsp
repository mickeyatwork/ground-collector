<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<html lang="en">
<head>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width, initial-scale=1, shrink-to-fit=no">
    <title>Checklist</title>
    <link href="assets/css/bootstrap.min.css" rel="stylesheet" integrity="9IVa20McObhMr6JXg6G9MW6nh7IgLsddsd7zslDrJuIhyu15CCWzSx/uB57RaFQ8" crossorigin="anonymous">
    <link href="assets/css/style.css" rel="stylesheet">
    <meta name="theme-color" content="#090E1A">

    <style>
        .gc-progress-track {
            width: 100%;
            height: 10px;
            background-color: var(--gc-surface-subtle, #263349);
            border-radius: 999px;
            overflow: hidden;
            margin-top: 0.75rem;
        }
        .gc-progress-fill {
            height: 100%;
            background-color: var(--gc-primary, #f59e0b);
            border-radius: 999px;
            transition: width 0.25s ease;
        }
        .gc-filter-card {
            margin-bottom: 1.25rem;
        }
        .gc-filter-grid {
            display: grid;
            grid-template-columns: repeat(4, minmax(0, 1fr));
            gap: 0.75rem;
            align-items: end;
        }
        @media (max-width: 991.98px) {
            .gc-filter-grid {
                grid-template-columns: repeat(2, minmax(0, 1fr));
            }
        }
        @media (max-width: 575.98px) {
            .gc-filter-grid {
                grid-template-columns: 1fr;
            }
        }
        .gc-filter-footer {
            display: flex;
            flex-wrap: wrap;
            align-items: center;
            justify-content: space-between;
            gap: 0.75rem;
            margin-top: 0.85rem;
            padding-top: 0.75rem;
            border-top: 1px solid var(--gc-border, #334155);
        }
        .gc-toggle-label {
            display: inline-flex;
            align-items: center;
            gap: 0.5rem;
            margin: 0;
            cursor: pointer;
            color: var(--gc-text-secondary, #cbd5e1);
            font-size: 0.92rem;
        }
        .gc-checklist-grid {
            display: grid;
            grid-template-columns: repeat(2, minmax(0, 1fr));
            gap: 1.25rem;
            margin-bottom: 2.5rem;
        }
        @media (max-width: 767.98px) {
            .gc-checklist-grid {
                grid-template-columns: 1fr;
            }
        }
        .gc-checklist-list {
            list-style: none;
            margin: 0;
            padding: 0;
        }
        .gc-checklist-item {
            border-bottom: 1px solid var(--gc-border, #334155);
        }
        .gc-checklist-item:last-child {
            border-bottom: none;
        }
        .gc-checklist-row {
            display: flex;
            align-items: center;
            justify-content: space-between;
            gap: 0.75rem;
            padding: 0.65rem 0.35rem;
            border-radius: 6px;
        }
        .gc-checklist-row.is-clickable {
            cursor: pointer;
            transition: background-color 0.15s ease;
        }
        .gc-checklist-row.is-clickable:hover {
            background-color: var(--gc-surface-hover, #2d3b52);
        }
        .gc-checklist-main {
            display: flex;
            align-items: center;
            gap: 0.65rem;
            min-width: 0;
        }
        .gc-checklist-tick {
            width: 18px;
            height: 18px;
            flex-shrink: 0;
        }
        .gc-checklist-dot {
            width: 10px;
            height: 10px;
            border-radius: 50%;
            border: 2px solid var(--gc-border-strong, #475569);
            flex-shrink: 0;
            margin: 0 4px;
        }
        .gc-checklist-name {
            font-weight: 600;
            color: var(--gc-text, #f8fafc);
        }
        .gc-checklist-team {
            font-size: 0.85rem;
            color: var(--gc-text-muted, #94a3b8);
        }
        .gc-checklist-right {
            display: inline-flex;
            align-items: center;
            gap: 0.45rem;
            flex-shrink: 0;
        }
        .gc-match-pill {
            font-size: 0.75rem;
            padding: 0.18rem 0.5rem;
            border-radius: 999px;
            background-color: var(--gc-primary-soft, rgba(245, 158, 11, 0.16));
            color: var(--gc-primary-soft-text, #fcd34d);
            font-weight: 600;
            white-space: nowrap;
        }
        .gc-chevron {
            font-size: 0.75rem;
            color: var(--gc-text-muted, #94a3b8);
            transition: transform 0.15s ease;
        }
        .gc-checklist-item.expanded .gc-chevron {
            transform: rotate(180deg);
        }
        .gc-match-drawer {
            display: none;
            margin: 0.25rem 0 0.75rem 1.85rem;
            padding: 0.6rem 0.75rem;
            background-color: var(--gc-surface-subtle, #263349);
            border: 1px solid var(--gc-border, #334155);
            border-radius: 6px;
        }
        .gc-checklist-item.expanded .gc-match-drawer {
            display: block;
        }
        .gc-match-row {
            display: flex;
            flex-direction: column;
            gap: 0.2rem;
            padding: 0.4rem 0;
            border-bottom: 1px solid var(--gc-border, #334155);
            font-size: 0.85rem;
        }
        .gc-match-row:last-child {
            border-bottom: none;
            padding-bottom: 0;
        }
        .gc-match-row:first-child {
            padding-top: 0;
        }
        .gc-match-fixture {
            font-weight: 600;
            color: var(--gc-text, #f8fafc);
        }
        .gc-match-meta {
            font-size: 0.78rem;
            color: var(--gc-text-muted, #94a3b8);
        }
        .gc-former-tag {
            font-size: 0.7rem;
            padding: 0.12rem 0.4rem;
            border-radius: 4px;
            background-color: var(--gc-secondary, #334155);
            color: var(--gc-text-secondary, #cbd5e1);
            margin-left: 0.35rem;
            vertical-align: middle;
        }
    </style>
</head>
<body>
<jsp:include page="/WEB-INF/jsp/header.jsp" />

<div class="container mt-4">
    <div class="gc-home-header">
        <div>
            <h1 class="mb-1">Checklist</h1>
            <p class="text-muted mb-0">Track visited grounds, filter by league or date, and click any visited ground to see your matches</p>
        </div>
        <a href="newEntry" class="btn btn-primary">+ New Entry</a>
    </div>

    <!-- Progress Card -->
    <div class="card mb-3">
        <div class="card-body">
            <div class="d-flex flex-wrap align-items-baseline justify-content-between" style="gap: 0.5rem;">
                <div>
                    <strong id="progressFraction" style="font-size: 1.15rem;">0 / 0</strong>
                    <span class="text-muted ml-1" id="progressLabel">grounds visited</span>
                </div>
                <strong id="progressPercent" style="color: var(--gc-primary, #f59e0b);">0%</strong>
            </div>
            <div class="gc-progress-track" role="progressbar" id="progressBarTrack" aria-valuenow="0" aria-valuemin="0" aria-valuemax="100">
                <div class="gc-progress-fill" id="progressBarFill" style="width: 0%;"></div>
            </div>
        </div>
    </div>

    <!-- Filters Card -->
    <div class="card gc-filter-card">
        <div class="card-body">
            <div class="gc-filter-grid">
                <div>
                    <label for="checklistSearch" class="small mb-1">Search</label>
                    <input type="text" id="checklistSearch" class="form-control"
                           placeholder="Ground or team..." aria-label="Filter grounds or teams">
                </div>
                <div>
                    <label for="leagueFilter" class="small mb-1">League</label>
                    <select id="leagueFilter" class="form-control" aria-label="Filter by league">
                        <option value="">All Leagues</option>
                        <c:forEach items="${leagues}" var="league">
                            <option value="${league.id}"><c:out value="${league.name}" /></option>
                        </c:forEach>
                        <c:if test="${hasNationalGrounds}">
                            <option value="national">National Stadiums</option>
                        </c:if>
                    </select>
                </div>
                <div>
                    <label for="dateFrom" class="small mb-1">Visited From</label>
                    <input type="date" id="dateFrom" class="form-control" aria-label="Visited from date">
                </div>
                <div>
                    <label for="dateTo" class="small mb-1">Visited To</label>
                    <input type="date" id="dateTo" class="form-control" aria-label="Visited to date">
                </div>
            </div>
            <div class="gc-filter-footer">
                <label class="gc-toggle-label" for="includeFormerToggle">
                    <input type="checkbox" id="includeFormerToggle">
                    <span>Include former / demolished grounds</span>
                </label>
                <button type="button" id="clearChecklistFilters" class="btn btn-secondary btn-sm" style="display: none;">Clear Filters</button>
            </div>
        </div>
    </div>

    <div class="gc-checklist-grid">
        <!-- Visited Column -->
        <div class="card">
            <div class="card-body">
                <div class="d-flex flex-wrap align-items-center justify-content-between mb-3" style="gap: 0.5rem;">
                    <div>
                        <h3 class="mb-0">Visited <span class="badge badge-success ml-1" id="visitedCountBadge">0</span></h3>
                        <small class="text-muted">Click a ground to view matches</small>
                    </div>
                    <select id="visitedSort" class="form-control form-control-sm" style="width: auto; min-width: 145px;" aria-label="Sort visited grounds">
                        <option value="name-asc" selected>Name (A&#8211;Z)</option>
                        <option value="name-desc">Name (Z&#8211;A)</option>
                        <option value="visits-desc">Most Visited</option>
                        <option value="visits-asc">Least Visited</option>
                    </select>
                </div>
                <ul class="gc-checklist-list" id="visitedList"></ul>
                <p class="text-muted mb-0" id="visitedEmptyMsg" style="display: none;"></p>
            </div>
        </div>

        <!-- Remaining Column -->
        <div class="card">
            <div class="card-body">
                <div class="d-flex align-items-center justify-content-between mb-3">
                    <h3 class="mb-0">Remaining</h3>
                    <span class="badge badge-secondary" id="remainingCountBadge">0</span>
                </div>
                <ul class="gc-checklist-list" id="remainingList"></ul>
                <p class="text-muted mb-0" id="remainingEmptyMsg" style="display: none;"></p>
            </div>
        </div>
    </div>
</div>

<script>
    (function () {
        var ALL_GROUNDS = ${groundsJson};
        var USER_ENTRIES = ${entriesJson};
        var TICK_SRC = '${pageContext.request.contextPath}/images/tick.png';

        var searchInput = document.getElementById('checklistSearch');
        var leagueFilter = document.getElementById('leagueFilter');
        var dateFromInput = document.getElementById('dateFrom');
        var dateToInput = document.getElementById('dateTo');
        var includeFormerToggle = document.getElementById('includeFormerToggle');
        var visitedSort = document.getElementById('visitedSort');
        var clearBtn = document.getElementById('clearChecklistFilters');

        var progressFraction = document.getElementById('progressFraction');
        var progressLabel = document.getElementById('progressLabel');
        var progressPercent = document.getElementById('progressPercent');
        var progressBarTrack = document.getElementById('progressBarTrack');
        var progressBarFill = document.getElementById('progressBarFill');

        var visitedListEl = document.getElementById('visitedList');
        var remainingListEl = document.getElementById('remainingList');
        var visitedCountBadge = document.getElementById('visitedCountBadge');
        var remainingCountBadge = document.getElementById('remainingCountBadge');
        var visitedEmptyMsg = document.getElementById('visitedEmptyMsg');
        var remainingEmptyMsg = document.getElementById('remainingEmptyMsg');

        var expandedGroundIds = {};

        function buildVisitedMap(dateFrom, dateTo) {
            var map = {};
            for (var i = 0; i < USER_ENTRIES.length; i++) {
                var e = USER_ENTRIES[i];
                if (dateFrom && (!e.dateIso || e.dateIso < dateFrom)) continue;
                if (dateTo && (!e.dateIso || e.dateIso > dateTo)) continue;
                if (!map[e.groundId]) {
                    map[e.groundId] = [];
                }
                map[e.groundId].push(e);
            }
            return map;
        }

        function createMatchDrawer(matches) {
            var drawer = document.createElement('div');
            drawer.className = 'gc-match-drawer';

            for (var i = 0; i < matches.length; i++) {
                var m = matches[i];
                var row = document.createElement('div');
                row.className = 'gc-match-row';

                var fixture = document.createElement('div');
                fixture.className = 'gc-match-fixture';
                var home = m.homeTeam || 'Unknown';
                var away = m.awayTeam || 'Unknown';
                var score = m.score ? ' ' + m.score + ' ' : ' vs ';
                fixture.textContent = home + score + away;

                var meta = document.createElement('div');
                meta.className = 'gc-match-meta';
                var parts = [];
                if (m.dateDisplay) parts.push(m.dateDisplay);
                if (m.competition) parts.push(m.competition);
                meta.textContent = parts.join(' \u2022 ');

                row.appendChild(fixture);
                row.appendChild(meta);
                drawer.appendChild(row);
            }
            return drawer;
        }

        function createVisitedItem(ground, matches) {
            var li = document.createElement('li');
            li.className = 'gc-checklist-item' + (expandedGroundIds[ground.id] ? ' expanded' : '');

            var row = document.createElement('div');
            row.className = 'gc-checklist-row is-clickable';
            row.setAttribute('role', 'button');
            row.setAttribute('tabindex', '0');
            row.setAttribute('aria-expanded', expandedGroundIds[ground.id] ? 'true' : 'false');

            var main = document.createElement('div');
            main.className = 'gc-checklist-main';

            var tick = document.createElement('img');
            tick.className = 'gc-checklist-tick';
            tick.src = TICK_SRC;
            tick.alt = 'Visited';
            main.appendChild(tick);

            var textWrap = document.createElement('div');
            var nameEl = document.createElement('div');
            nameEl.className = 'gc-checklist-name';
            nameEl.textContent = ground.name;
            if (!ground.active) {
                var formerTag = document.createElement('span');
                formerTag.className = 'gc-former-tag';
                formerTag.textContent = 'Former';
                nameEl.appendChild(formerTag);
            }
            textWrap.appendChild(nameEl);

            if (ground.homeTeam) {
                var teamEl = document.createElement('div');
                teamEl.className = 'gc-checklist-team';
                teamEl.textContent = ground.homeTeam;
                textWrap.appendChild(teamEl);
            }
            main.appendChild(textWrap);

            var right = document.createElement('div');
            right.className = 'gc-checklist-right';

            var pill = document.createElement('span');
            pill.className = 'gc-match-pill';
            pill.textContent = matches.length + (matches.length === 1 ? ' match' : ' matches');
            right.appendChild(pill);

            var chevron = document.createElement('span');
            chevron.className = 'gc-chevron';
            chevron.textContent = '\u25BE';
            right.appendChild(chevron);

            row.appendChild(main);
            row.appendChild(right);

            function toggleExpand() {
                var isExpanded = li.classList.toggle('expanded');
                expandedGroundIds[ground.id] = isExpanded;
                row.setAttribute('aria-expanded', isExpanded ? 'true' : 'false');
            }

            row.addEventListener('click', toggleExpand);
            row.addEventListener('keydown', function (ev) {
                if (ev.key === 'Enter' || ev.key === ' ') {
                    ev.preventDefault();
                    toggleExpand();
                }
            });

            li.appendChild(row);
            li.appendChild(createMatchDrawer(matches));
            return li;
        }

        function createRemainingItem(ground) {
            var li = document.createElement('li');
            li.className = 'gc-checklist-item';

            var row = document.createElement('div');
            row.className = 'gc-checklist-row';

            var main = document.createElement('div');
            main.className = 'gc-checklist-main';

            var dot = document.createElement('span');
            dot.className = 'gc-checklist-dot';
            dot.setAttribute('aria-hidden', 'true');
            main.appendChild(dot);

            var textWrap = document.createElement('div');
            var nameEl = document.createElement('div');
            nameEl.className = 'gc-checklist-name';
            nameEl.textContent = ground.name;
            if (!ground.active) {
                var formerTag = document.createElement('span');
                formerTag.className = 'gc-former-tag';
                formerTag.textContent = 'Former';
                nameEl.appendChild(formerTag);
            }
            textWrap.appendChild(nameEl);

            if (ground.homeTeam) {
                var teamEl = document.createElement('div');
                teamEl.className = 'gc-checklist-team';
                teamEl.textContent = ground.homeTeam;
                textWrap.appendChild(teamEl);
            }
            main.appendChild(textWrap);
            row.appendChild(main);
            li.appendChild(row);
            return li;
        }

        function render() {
            var query = (searchInput.value || '').trim().toLowerCase();
            var selectedLeague = leagueFilter.value;
            var dateFrom = dateFromInput.value;
            var dateTo = dateToInput.value;
            var includeFormer = includeFormerToggle.checked;

            var hasAnyFilter = Boolean(query || selectedLeague || dateFrom || dateTo || includeFormer);
            clearBtn.style.display = hasAnyFilter ? '' : 'none';

            var visitedMap = buildVisitedMap(dateFrom, dateTo);
            var visited = [];
            var remaining = [];

            for (var i = 0; i < ALL_GROUNDS.length; i++) {
                var g = ALL_GROUNDS[i];
                if (!includeFormer && !g.active) continue;
                if (selectedLeague === 'national') {
                    if (!g.national) continue;
                } else if (selectedLeague && String(g.leagueId || '') !== selectedLeague) {
                    continue;
                }
                if (query) {
                    var hay = (g.name + ' ' + g.homeTeam).toLowerCase();
                    if (hay.indexOf(query) === -1) continue;
                }

                var matches = visitedMap[g.id];
                if (matches && matches.length > 0) {
                    visited.push({ ground: g, matches: matches });
                } else {
                    remaining.push(g);
                }
            }

            // Progress bar reflects current filter scope
            var total = visited.length + remaining.length;
            var pct = total > 0 ? Math.round((visited.length * 100) / total) : 0;
            progressFraction.textContent = visited.length + ' / ' + total;
            progressPercent.textContent = pct + '%';
            progressBarTrack.setAttribute('aria-valuenow', String(pct));
            progressBarFill.style.width = pct + '%';

            var scopeText = includeFormer ? 'grounds visited (incl. former)' : 'active grounds visited';
            if (selectedLeague === 'national') {
                scopeText = includeFormer ? 'national stadiums visited (incl. former)' : 'active national stadiums visited';
            } else if (selectedLeague) {
                var leagueName = leagueFilter.options[leagueFilter.selectedIndex].text;
                scopeText += ' in ' + leagueName;
            }
            if (dateFrom || dateTo) {
                scopeText += ' in selected date range';
            }
            progressLabel.textContent = scopeText;

            // Sort Visited list
            var sortMode = visitedSort ? visitedSort.value : 'name-asc';
            visited.sort(function (a, b) {
                if (sortMode === 'name-desc') {
                    return b.ground.name.localeCompare(a.ground.name);
                }
                if (sortMode === 'visits-desc') {
                    var diffDesc = b.matches.length - a.matches.length;
                    return diffDesc !== 0 ? diffDesc : a.ground.name.localeCompare(b.ground.name);
                }
                if (sortMode === 'visits-asc') {
                    var diffAsc = a.matches.length - b.matches.length;
                    return diffAsc !== 0 ? diffAsc : a.ground.name.localeCompare(b.ground.name);
                }
                return a.ground.name.localeCompare(b.ground.name);
            });

            // Render Visited
            visitedListEl.innerHTML = '';
            visitedCountBadge.textContent = String(visited.length);
            if (visited.length === 0) {
                visitedEmptyMsg.textContent = hasAnyFilter
                    ? 'No visited grounds match the current filters.'
                    : 'No grounds visited yet. Log a match to start ticking them off!';
                visitedEmptyMsg.style.display = '';
            } else {
                visitedEmptyMsg.style.display = 'none';
                for (var v = 0; v < visited.length; v++) {
                    visitedListEl.appendChild(createVisitedItem(visited[v].ground, visited[v].matches));
                }
            }

            // Render Remaining
            remainingListEl.innerHTML = '';
            remainingCountBadge.textContent = String(remaining.length);
            if (remaining.length === 0) {
                remainingEmptyMsg.textContent = hasAnyFilter
                    ? 'No remaining grounds match the current filters.'
                    : 'You\'ve visited every ground!';
                remainingEmptyMsg.style.display = '';
            } else {
                remainingEmptyMsg.style.display = 'none';
                for (var r = 0; r < remaining.length; r++) {
                    remainingListEl.appendChild(createRemainingItem(remaining[r]));
                }
            }
        }

        searchInput.addEventListener('input', render);
        leagueFilter.addEventListener('change', render);
        dateFromInput.addEventListener('change', render);
        dateToInput.addEventListener('change', render);
        includeFormerToggle.addEventListener('change', render);
        if (visitedSort) {
            visitedSort.addEventListener('change', render);
        }

        clearBtn.addEventListener('click', function () {
            searchInput.value = '';
            leagueFilter.value = '';
            dateFromInput.value = '';
            dateToInput.value = '';
            includeFormerToggle.checked = false;
            render();
        });

        render();
    })();
</script>
</body>
</html>
