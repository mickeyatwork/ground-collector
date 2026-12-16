<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<html lang="en">
<head>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width, initial-scale=1, shrink-to-fit=no">
    <title>Admin - Feedback</title>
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
        .feedback-description {
            white-space: pre-wrap;
            word-break: break-word;
            max-width: 420px;
        }
        .triage-form textarea {
            font-size: 0.85rem;
        }
    </style>
</head>
<body>
<jsp:include page="/WEB-INF/jsp/header.jsp" />

<div class="container mt-4">
    <h1>User Feedback</h1>

    <c:if test="${not empty successMessage}">
        <div class="alert alert-success mt-3" role="alert">
            <c:out value="${successMessage}" />
        </div>
    </c:if>
    <c:if test="${not empty errorMessage}">
        <div class="alert alert-danger mt-3" role="alert">
            <c:out value="${errorMessage}" />
        </div>
    </c:if>

    <!-- Summary Cards -->
    <div class="row mt-4">
        <div class="col-6 col-md-3 mb-3">
            <div class="card stat-card">
                <div class="stat-value">${totalCount}</div>
                <div class="stat-label">Total Items</div>
            </div>
        </div>
        <div class="col-6 col-md-3 mb-3">
            <div class="card stat-card">
                <div class="stat-value">${newCount}</div>
                <div class="stat-label">New (Open)</div>
            </div>
        </div>
        <div class="col-6 col-md-3 mb-3">
            <div class="card stat-card">
                <div class="stat-value">${bugCount}</div>
                <div class="stat-label">Bug Reports</div>
            </div>
        </div>
        <div class="col-6 col-md-3 mb-3">
            <div class="card stat-card">
                <div class="stat-value">${improvementCount}</div>
                <div class="stat-label">Improvements</div>
            </div>
        </div>
    </div>

    <!-- Filters -->
    <div class="row mb-3 mt-2">
        <div class="col-md-4 mb-2 mb-md-0">
            <input type="text" id="feedbackSearch" class="form-control" placeholder="Search user, summary, or details..." onkeyup="filterFeedback()">
        </div>
        <div class="col-md-4 mb-2 mb-md-0">
            <select id="categoryFilter" class="form-control" onchange="filterFeedback()">
                <option value="">All Types</option>
                <option value="BUG">Bug Report</option>
                <option value="IMPROVEMENT">Improvement</option>
                <option value="FEEDBACK">General Feedback</option>
            </select>
        </div>
        <div class="col-md-4">
            <select id="statusFilter" class="form-control" onchange="filterFeedback()">
                <option value="">All Statuses</option>
                <option value="NEW">New</option>
                <option value="IN_REVIEW">In Review</option>
                <option value="RESOLVED">Resolved</option>
                <option value="DISMISSED">Not Planned</option>
            </select>
        </div>
    </div>

    <!-- Feedback Table -->
    <c:choose>
        <c:when test="${empty feedbackItems}">
            <div class="alert alert-info mt-3">No feedback has been submitted yet.</div>
        </c:when>
        <c:otherwise>
            <div class="table-responsive">
                <table class="table table-striped table-hover mb-0" id="feedbackTable">
                    <thead>
                        <tr>
                            <th>Date</th>
                            <th>User</th>
                            <th>Type &amp; Area</th>
                            <th>Feedback</th>
                            <th style="min-width: 240px;">Triage</th>
                        </tr>
                    </thead>
                    <tbody>
                        <c:forEach items="${feedbackItems}" var="item">
                            <tr data-category="${item.category}" data-status="${item.status}">
                                <td style="white-space: nowrap;">
                                    <div><c:out value="${item.createdAt}" /></div>
                                    <small class="text-muted">#${item.id}</small>
                                </td>
                                <td><c:out value="${item.username}" /></td>
                                <td>
                                    <c:choose>
                                        <c:when test="${item.category == 'BUG'}">
                                            <span class="badge badge-danger">Bug</span>
                                        </c:when>
                                        <c:when test="${item.category == 'IMPROVEMENT'}">
                                            <span class="badge badge-info">Improvement</span>
                                        </c:when>
                                        <c:otherwise>
                                            <span class="badge badge-secondary">Feedback</span>
                                        </c:otherwise>
                                    </c:choose>
                                    <div class="small text-muted mt-1">
                                        <c:out value="${not empty item.area ? item.area : 'General'}" />
                                    </div>
                                </td>
                                <td>
                                    <span class="status-badge ${item.statusCssClass} mr-1"><c:out value="${item.statusLabel}" /></span>
                                    <a href="${pageContext.request.contextPath}/feedback/${item.id}" style="font-weight: 600;">
                                        <c:out value="${item.title}" />
                                    </a>
                                    <c:if test="${item.commentCount > 0}">
                                        <span class="badge badge-light border ml-1">${item.commentCount} ${item.commentCount == 1 ? 'comment' : 'comments'}</span>
                                    </c:if>
                                    <c:if test="${item.locked}">
                                        <span class="badge badge-dark ml-1">Locked</span>
                                    </c:if>
                                    <div class="feedback-description small mt-1"><c:out value="${item.description}" /></div>
                                </td>
                                <td>
                                    <form action="${pageContext.request.contextPath}/admin/feedback/update" method="post" class="triage-form mb-2">
                                        <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}" />
                                        <input type="hidden" name="id" value="${item.id}" />
                                        <div class="form-group mb-2">
                                            <select name="status" class="form-control form-control-sm">
                                                <option value="NEW" ${item.status == 'NEW' ? 'selected' : ''}>New</option>
                                                <option value="IN_REVIEW" ${item.status == 'IN_REVIEW' ? 'selected' : ''}>In Review</option>
                                                <option value="RESOLVED" ${item.status == 'RESOLVED' ? 'selected' : ''}>Resolved</option>
                                                <option value="DISMISSED" ${item.status == 'DISMISSED' ? 'selected' : ''}>Not Planned</option>
                                            </select>
                                        </div>
                                        <div class="form-group mb-2">
                                            <textarea name="adminNotes" class="form-control form-control-sm" rows="2"
                                                      placeholder="Internal admin notes..."><c:out value="${item.adminNotes}" /></textarea>
                                        </div>
                                        <button type="submit" class="btn btn-sm btn-primary">Save</button>
                                        <a href="${pageContext.request.contextPath}/feedback/${item.id}" class="btn btn-sm btn-outline-secondary ml-1">View Ticket</a>
                                    </form>
                                    <form action="${pageContext.request.contextPath}/admin/feedback/delete" method="post"
                                          onsubmit="return confirm('Delete feedback item #${item.id}?');" style="display:inline;">
                                        <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}" />
                                        <input type="hidden" name="id" value="${item.id}" />
                                        <button type="submit" class="btn btn-sm btn-outline-danger">Delete</button>
                                    </form>
                                </td>
                            </tr>
                        </c:forEach>
                    </tbody>
                </table>
            </div>
        </c:otherwise>
    </c:choose>
</div>

<script>
    function filterFeedback() {
        var search = document.getElementById('feedbackSearch').value.toLowerCase();
        var category = document.getElementById('categoryFilter').value;
        var status = document.getElementById('statusFilter').value;
        var rows = document.querySelectorAll('#feedbackTable tbody tr');

        rows.forEach(function (row) {
            var rowCategory = row.getAttribute('data-category');
            var rowStatus = row.getAttribute('data-status');
            var userText = row.cells[1].textContent.toLowerCase();
            var contentText = row.cells[3].textContent.toLowerCase();

            var matchesSearch = !search || userText.indexOf(search) !== -1 || contentText.indexOf(search) !== -1;
            var matchesCategory = !category || rowCategory === category;
            var matchesStatus = !status || rowStatus === status;

            row.style.display = (matchesSearch && matchesCategory && matchesStatus) ? '' : 'none';
        });
    }
</script>
</body>
</html>
