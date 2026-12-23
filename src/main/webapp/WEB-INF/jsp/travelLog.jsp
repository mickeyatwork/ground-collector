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
        .gc-log-toolbar {
            display: flex;
            flex-wrap: wrap;
            gap: 0.75rem;
            align-items: center;
            margin-bottom: 1rem;
        }
        .gc-log-toolbar .gc-search-wrap {
            flex: 1 1 240px;
        }
        .gc-log-toolbar .gc-filter-wrap {
            flex: 0 1 220px;
        }
        .gc-log-summary {
            font-size: 0.9rem;
            color: var(--gc-text-muted, #94a3b8);
            margin-bottom: 0.85rem;
        }
        .gc-pagination {
            display: flex;
            flex-wrap: wrap;
            align-items: center;
            justify-content: center;
            gap: 0.35rem;
            margin: 1.5rem 0 2.5rem;
        }
        .gc-page-btn {
            background-color: var(--gc-surface, #1e293b);
            color: var(--gc-text, #f8fafc);
            border: 1px solid var(--gc-border, #334155);
            border-radius: 6px;
            padding: 0.4rem 0.75rem;
            font-size: 0.9rem;
            cursor: pointer;
            transition: background-color 0.15s ease, border-color 0.15s ease;
        }
        .gc-page-btn:hover:not(:disabled):not(.active) {
            background-color: var(--gc-surface-hover, #2d3b52);
            border-color: var(--gc-border-strong, #475569);
        }
        .gc-page-btn.active {
            background-color: var(--gc-primary, #f59e0b);
            color: var(--gc-primary-text, #0f172a);
            border-color: var(--gc-primary, #f59e0b);
            font-weight: 600;
        }
        .gc-page-btn:disabled {
            opacity: 0.45;
            cursor: not-allowed;
        }
        .gc-page-ellipsis {
            padding: 0 0.35rem;
            color: var(--gc-text-muted, #94a3b8);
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

    <c:choose>
        <c:when test="${empty travelLogList}">
            <div class="gc-fixture-card">
                <p class="text-muted mb-2">You haven't logged any matches yet.</p>
                <a href="newEntry" class="btn btn-sm btn-primary">Log your first match</a>
            </div>
        </c:when>
        <c:otherwise>
            <div class="gc-log-toolbar" id="travelLogToolbar">
                <div class="gc-search-wrap">
                    <input type="text" id="travelLogSearch" class="form-control"
                           placeholder="Search by team, ground, or notes..." aria-label="Search travel log">
                </div>
                <div class="gc-filter-wrap">
                    <select id="travelLogCompFilter" class="form-control" aria-label="Filter by competition">
                        <option value="">All Competitions</option>
                    </select>
                </div>
                <button type="button" id="travelLogClearBtn" class="btn btn-secondary btn-sm" style="display: none;">Clear</button>
            </div>

            <div class="gc-log-summary" id="travelLogSummary"></div>

            <div class="gc-fixture-card" id="travelLogNoMatches" style="display: none;">
                <p class="text-muted mb-2">No entries match your search or filter.</p>
                <button type="button" class="btn btn-sm btn-secondary" id="travelLogResetBtn">Clear filters</button>
            </div>

            <div class="gc-log-list" id="travelLogList">
                <c:forEach items="${travelLogList}" var="entry" varStatus="loop">
                    <div class="gc-fixture-card gc-log-item"
                         data-competition="<c:out value='${entry.competition}' />">
                        <div class="gc-card-topbar">
                            <span class="gc-ground-heading"><c:out value="${entry.ground}" /></span>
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

            <nav class="gc-pagination" id="travelLogPagination" aria-label="Travel log pages"></nav>
        </c:otherwise>
    </c:choose>
</div>

<script>
    (function () {
        var PAGE_SIZE = 10;
        var items = Array.prototype.slice.call(document.querySelectorAll('.gc-log-item'));
        if (items.length === 0) {
            return;
        }

        var searchInput = document.getElementById('travelLogSearch');
        var compFilter = document.getElementById('travelLogCompFilter');
        var clearBtn = document.getElementById('travelLogClearBtn');
        var resetBtn = document.getElementById('travelLogResetBtn');
        var summaryEl = document.getElementById('travelLogSummary');
        var noMatchesEl = document.getElementById('travelLogNoMatches');
        var paginationEl = document.getElementById('travelLogPagination');
        var toolbarEl = document.getElementById('travelLogToolbar');

        var competitions = {};
        var indexed = items.map(function (el) {
            var comp = (el.getAttribute('data-competition') || '').trim();
            if (comp) {
                competitions[comp] = true;
            }
            return {
                el: el,
                comp: comp,
                text: (el.textContent || '').toLowerCase()
            };
        });

        Object.keys(competitions).sort().forEach(function (comp) {
            var opt = document.createElement('option');
            opt.value = comp;
            opt.textContent = comp;
            compFilter.appendChild(opt);
        });

        var currentPage = 1;
        var filtered = indexed;

        function applyFilters(resetPage) {
            var q = (searchInput.value || '').trim().toLowerCase();
            var selectedComp = compFilter.value;

            filtered = indexed.filter(function (item) {
                if (selectedComp && item.comp !== selectedComp) {
                    return false;
                }
                if (q && item.text.indexOf(q) === -1) {
                    return false;
                }
                return true;
            });

            clearBtn.style.display = (q || selectedComp) ? '' : 'none';
            if (resetPage) {
                currentPage = 1;
            }
            renderPage(false);
        }

        function renderPage(shouldScroll) {
            var total = filtered.length;
            var totalPages = Math.max(1, Math.ceil(total / PAGE_SIZE));
            if (currentPage > totalPages) {
                currentPage = totalPages;
            }

            var start = (currentPage - 1) * PAGE_SIZE;
            var end = Math.min(start + PAGE_SIZE, total);

            indexed.forEach(function (item) {
                item.el.style.display = 'none';
            });
            for (var i = start; i < end; i++) {
                filtered[i].el.style.display = '';
            }

            if (total === 0) {
                summaryEl.textContent = 'Showing 0 entries';
                noMatchesEl.style.display = '';
            } else {
                summaryEl.textContent = 'Showing ' + (start + 1) + '\u2013' + end + ' of ' + total + (total === 1 ? ' entry' : ' entries');
                noMatchesEl.style.display = 'none';
            }

            renderPagination(totalPages);

            if (shouldScroll && toolbarEl) {
                toolbarEl.scrollIntoView({ behavior: 'smooth', block: 'start' });
            }
        }

        function createPageButton(label, page, disabled, active) {
            var btn = document.createElement('button');
            btn.type = 'button';
            btn.className = 'gc-page-btn' + (active ? ' active' : '');
            btn.textContent = label;
            btn.disabled = disabled;
            if (!disabled && !active) {
                btn.addEventListener('click', function () {
                    currentPage = page;
                    renderPage(true);
                });
            }
            return btn;
        }

        function renderPagination(totalPages) {
            paginationEl.innerHTML = '';
            if (totalPages <= 1) {
                return;
            }

            paginationEl.appendChild(createPageButton('Previous', currentPage - 1, currentPage === 1, false));

            var pages = [];
            for (var p = 1; p <= totalPages; p++) {
                if (p === 1 || p === totalPages || (p >= currentPage - 1 && p <= currentPage + 1)) {
                    pages.push(p);
                }
            }

            var last = 0;
            for (var idx = 0; idx < pages.length; idx++) {
                var pageNum = pages[idx];
                if (last && pageNum - last > 1) {
                    var dots = document.createElement('span');
                    dots.className = 'gc-page-ellipsis';
                    dots.textContent = '\u2026';
                    paginationEl.appendChild(dots);
                }
                paginationEl.appendChild(createPageButton(String(pageNum), pageNum, false, pageNum === currentPage));
                last = pageNum;
            }

            paginationEl.appendChild(createPageButton('Next', currentPage + 1, currentPage === totalPages, false));
        }

        function clearAll() {
            searchInput.value = '';
            compFilter.value = '';
            applyFilters(true);
        }

        searchInput.addEventListener('input', function () { applyFilters(true); });
        compFilter.addEventListener('change', function () { applyFilters(true); });
        clearBtn.addEventListener('click', clearAll);
        resetBtn.addEventListener('click', clearAll);

        renderPage(false);
    })();
</script>
</body>
</html>
