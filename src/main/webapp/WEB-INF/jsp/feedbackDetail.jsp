<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<html lang="en">
<head>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width, initial-scale=1, shrink-to-fit=no">
    <title>Ticket #${ticket.id} - <c:out value="${ticket.title}" /></title>
    <base href="${pageContext.request.contextPath}/">
    <link href="assets/css/bootstrap.min.css" rel="stylesheet" integrity="9IVa20McObhMr6JXg6G9MW6nh7IgLsddsd7zslDrJuIhyu15CCWzSx/uB57RaFQ8" crossorigin="anonymous">
    <link href="assets/css/style.css" rel="stylesheet">
    <style>
        .ticket-body {
            white-space: pre-wrap;
            word-break: break-word;
        }
        .timeline {
            position: relative;
            padding-left: 1.5rem;
            border-left: 2px solid var(--gc-primary-ring, rgba(245, 158, 11, 0.30));
            margin-left: 0.75rem;
        }
        .timeline-item {
            position: relative;
            margin-bottom: 1rem;
        }
        .timeline-dot {
            position: absolute;
            left: -1.9rem;
            top: 0.35rem;
            width: 12px;
            height: 12px;
            border-radius: 50%;
            background: var(--gc-primary, #F59E0B);
            border: 2px solid var(--gc-surface, #1E293B);
            box-shadow: 0 0 0 2px var(--gc-primary-ring, rgba(245, 158, 11, 0.30));
        }
        .timeline-event {
            font-size: 0.9rem;
            color: var(--gc-text-secondary, #CBD5E1);
            padding: 0.25rem 0;
        }
        .internal-note-card {
            background: var(--gc-warning-soft, rgba(245, 158, 11, 0.14)) !important;
            border: 1px solid var(--gc-warning-border, rgba(245, 158, 11, 0.35)) !important;
        }
        .internal-note-card .card-header {
            background: rgba(245, 158, 11, 0.20) !important;
            color: var(--gc-warning-text, #FDE68A) !important;
            border-bottom: 1px solid var(--gc-warning-border, rgba(245, 158, 11, 0.35)) !important;
        }
    </style>
</head>
<body>
<jsp:include page="/WEB-INF/jsp/header.jsp" />

<div class="container mt-4">
    <div class="mb-3">
        <c:choose>
            <c:when test="${isAdmin}">
                <a href="${pageContext.request.contextPath}/admin/feedback" class="btn btn-sm btn-outline-secondary">&larr; Back to All Feedback</a>
                <a href="${pageContext.request.contextPath}/feedback" class="btn btn-sm btn-link">My Submissions</a>
            </c:when>
            <c:otherwise>
                <a href="${pageContext.request.contextPath}/feedback" class="btn btn-sm btn-outline-secondary">&larr; Back to My Feedback</a>
            </c:otherwise>
        </c:choose>
    </div>

    <c:if test="${not empty successMessage}">
        <div class="alert alert-success" role="alert">
            <c:out value="${successMessage}" />
        </div>
    </c:if>
    <c:if test="${not empty errorMessage}">
        <div class="alert alert-danger" role="alert">
            <c:out value="${errorMessage}" />
        </div>
    </c:if>

    <!-- Ticket Header -->
    <div class="mb-3">
        <h2 class="mb-2">
            <span class="text-muted">#${ticket.id}</span>
            <c:out value="${ticket.title}" />
        </h2>
        <div class="d-flex flex-wrap align-items-center" style="gap: 0.5rem;">
            <span class="status-badge status-badge-lg ${ticket.statusCssClass}">
                <c:out value="${ticket.statusLabel}" />
            </span>

            <c:choose>
                <c:when test="${ticket.category == 'BUG'}">
                    <span class="badge badge-danger">Bug</span>
                </c:when>
                <c:when test="${ticket.category == 'IMPROVEMENT'}">
                    <span class="badge badge-info">Improvement</span>
                </c:when>
                <c:otherwise>
                    <span class="badge badge-secondary">Feedback</span>
                </c:otherwise>
            </c:choose>

            <span class="badge badge-light border">
                Area: <c:out value="${not empty ticket.area ? ticket.area : 'General'}" />
            </span>

            <c:if test="${ticket.locked}">
                <span class="badge badge-dark">&#128274; Comments Locked</span>
            </c:if>

            <span class="text-muted small ml-1">
                Opened by <strong><c:out value="${ticket.username}" /></strong> on <c:out value="${ticket.createdAt}" />
            </span>
        </div>
    </div>

    <div class="row">
        <!-- Main Thread Column -->
        <div class="${isAdmin ? 'col-lg-8' : 'col-12'}">
            <!-- Original Description -->
            <div class="card mb-4">
                <div class="card-header d-flex justify-content-between align-items-center">
                    <span><strong><c:out value="${ticket.username}" /></strong> opened this ticket</span>
                    <small><c:out value="${ticket.createdAt}" /></small>
                </div>
                <div class="card-body">
                    <div class="ticket-body"><c:out value="${ticket.description}" /></div>
                </div>
            </div>

            <!-- Activity Timeline -->
            <c:if test="${not empty activities}">
                <h5 class="mb-3">Activity &amp; Comments</h5>
                <div class="timeline mb-4">
                    <c:forEach items="${activities}" var="act">
                        <div class="timeline-item">
                            <span class="timeline-dot"></span>
                            <c:choose>
                                <c:when test="${act.eventType == 'CREATED'}">
                                    <div class="timeline-event">
                                        <strong><c:out value="${act.username}" /></strong> opened this ticket
                                        <span class="text-muted">&middot; <c:out value="${act.createdAt}" /></span>
                                    </div>
                                </c:when>

                                <c:when test="${act.eventType == 'STATUS_CHANGE'}">
                                    <div class="timeline-event">
                                        <strong><c:out value="${act.username}" /></strong>
                                        <c:if test="${act.adminAuthor}"><span class="badge badge-dark ml-1">Admin</span></c:if>
                                        changed status from
                                        <span class="status-badge ${act.oldStatusCssClass}"><c:out value="${act.oldStatusLabel}" /></span>
                                        to
                                        <span class="status-badge ${act.newStatusCssClass}"><c:out value="${act.newStatusLabel}" /></span>
                                        <span class="text-muted">&middot; <c:out value="${act.createdAt}" /></span>
                                    </div>
                                </c:when>

                                <c:when test="${act.eventType == 'CATEGORY_CHANGE'}">
                                    <div class="timeline-event">
                                        <strong><c:out value="${act.username}" /></strong>
                                        <c:if test="${act.adminAuthor}"><span class="badge badge-dark ml-1">Admin</span></c:if>
                                        changed type from
                                        <span class="badge badge-light border"><c:out value="${act.oldCategoryLabel}" /></span>
                                        to
                                        <span class="badge badge-light border"><c:out value="${act.newCategoryLabel}" /></span>
                                        <span class="text-muted">&middot; <c:out value="${act.createdAt}" /></span>
                                    </div>
                                </c:when>

                                <c:when test="${act.eventType == 'AREA_CHANGE'}">
                                    <div class="timeline-event">
                                        <strong><c:out value="${act.username}" /></strong>
                                        <c:if test="${act.adminAuthor}"><span class="badge badge-dark ml-1">Admin</span></c:if>
                                        changed area from
                                        <span class="badge badge-light border"><c:out value="${act.oldValue}" /></span>
                                        to
                                        <span class="badge badge-light border"><c:out value="${act.newValue}" /></span>
                                        <span class="text-muted">&middot; <c:out value="${act.createdAt}" /></span>
                                    </div>
                                </c:when>

                                <c:when test="${act.eventType == 'TITLE_CHANGE'}">
                                    <div class="timeline-event">
                                        <strong><c:out value="${act.username}" /></strong>
                                        <c:if test="${act.adminAuthor}"><span class="badge badge-dark ml-1">Admin</span></c:if>
                                        renamed ticket: <span class="font-italic"><c:out value="${act.comment}" /></span>
                                        <span class="text-muted">&middot; <c:out value="${act.createdAt}" /></span>
                                    </div>
                                </c:when>

                                <c:when test="${act.eventType == 'LOCKED'}">
                                    <div class="timeline-event">
                                        <strong><c:out value="${act.username}" /></strong>
                                        <c:if test="${act.adminAuthor}"><span class="badge badge-dark ml-1">Admin</span></c:if>
                                        &#128274; locked comments on this ticket
                                        <span class="text-muted">&middot; <c:out value="${act.createdAt}" /></span>
                                    </div>
                                </c:when>

                                <c:when test="${act.eventType == 'UNLOCKED'}">
                                    <div class="timeline-event">
                                        <strong><c:out value="${act.username}" /></strong>
                                        <c:if test="${act.adminAuthor}"><span class="badge badge-dark ml-1">Admin</span></c:if>
                                        &#128275; unlocked comments on this ticket
                                        <span class="text-muted">&middot; <c:out value="${act.createdAt}" /></span>
                                    </div>
                                </c:when>

                                <c:when test="${act.eventType == 'INTERNAL_NOTE'}">
                                    <div class="card internal-note-card">
                                        <div class="card-header py-2 d-flex justify-content-between align-items-center">
                                            <span>
                                                <strong><c:out value="${act.username}" /></strong>
                                                <span class="badge badge-warning ml-1">Internal Note (Admins Only)</span>
                                            </span>
                                            <small><c:out value="${act.createdAt}" /></small>
                                        </div>
                                        <div class="card-body py-2">
                                            <div class="ticket-body"><c:out value="${act.comment}" /></div>
                                        </div>
                                    </div>
                                </c:when>

                                <c:otherwise>
                                    <div class="card">
                                        <div class="card-header py-2 d-flex justify-content-between align-items-center">
                                            <span>
                                                <strong><c:out value="${act.username}" /></strong>
                                                <c:if test="${act.adminAuthor}">
                                                    <span class="badge badge-dark ml-1">Admin</span>
                                                </c:if>
                                            </span>
                                            <small><c:out value="${act.createdAt}" /></small>
                                        </div>
                                        <div class="card-body py-2">
                                            <div class="ticket-body"><c:out value="${act.comment}" /></div>
                                        </div>
                                    </div>
                                </c:otherwise>
                            </c:choose>
                        </div>
                    </c:forEach>
                </div>
            </c:if>

            <!-- Add Comment Form -->
            <c:choose>
                <c:when test="${ticket.locked and not isAdmin}">
                    <div class="alert alert-secondary" role="alert">
                        &#128274; Comments on this ticket have been locked by an admin.
                    </div>
                </c:when>
                <c:otherwise>
                    <div class="card mb-4">
                        <div class="card-header">
                            <strong>Add a Comment</strong>
                            <c:if test="${ticket.locked and isAdmin}">
                                <span class="badge badge-dark ml-2">Locked for regular users</span>
                            </c:if>
                        </div>
                        <div class="card-body">
                            <form action="${pageContext.request.contextPath}/feedback/${ticket.id}/comment" method="post">
                                <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}" />
                                <div class="form-group">
                                    <textarea name="comment" class="form-control" rows="4" maxlength="2000"
                                              placeholder="Write a comment or follow-up..." required></textarea>
                                </div>
                                <c:if test="${isAdmin}">
                                    <div class="form-check mb-3">
                                        <input type="checkbox" class="form-check-input" id="internalNote" name="internalNote" value="true" />
                                        <label class="form-check-label" for="internalNote">
                                            Internal note (visible to admins only)
                                        </label>
                                    </div>
                                </c:if>
                                <button type="submit" class="btn btn-primary">Post Comment</button>
                            </form>
                        </div>
                    </div>
                </c:otherwise>
            </c:choose>
        </div>

        <!-- Admin Controls Sidebar -->
        <c:if test="${isAdmin}">
            <div class="col-lg-4">
                <div class="card mb-3">
                    <div class="card-header"><strong>Admin Controls</strong></div>
                    <div class="card-body">
                        <form action="${pageContext.request.contextPath}/admin/feedback/update" method="post" class="mb-3">
                            <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}" />
                            <input type="hidden" name="id" value="${ticket.id}" />
                            <input type="hidden" name="returnTo" value="detail" />
                            <div class="form-group">
                                <label for="statusSelect"><strong>Status</strong></label>
                                <select id="statusSelect" name="status" class="form-control">
                                    <option value="NEW" ${ticket.status == 'NEW' ? 'selected' : ''}>New</option>
                                    <option value="IN_REVIEW" ${ticket.status == 'IN_REVIEW' ? 'selected' : ''}>In Review</option>
                                    <option value="RESOLVED" ${ticket.status == 'RESOLVED' ? 'selected' : ''}>Resolved</option>
                                    <option value="DISMISSED" ${ticket.status == 'DISMISSED' ? 'selected' : ''}>Not Planned</option>
                                </select>
                            </div>
                            <button type="submit" class="btn btn-primary btn-block btn-sm">Update Status</button>
                        </form>

                        <hr />

                        <form action="${pageContext.request.contextPath}/admin/feedback/editDetails" method="post" class="mb-3">
                            <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}" />
                            <input type="hidden" name="id" value="${ticket.id}" />
                            <div class="form-group">
                                <label for="editCategory"><strong>Type</strong></label>
                                <select id="editCategory" name="category" class="form-control form-control-sm">
                                    <option value="BUG" ${ticket.category == 'BUG' ? 'selected' : ''}>Bug Report</option>
                                    <option value="IMPROVEMENT" ${ticket.category == 'IMPROVEMENT' ? 'selected' : ''}>Improvement / Feature Request</option>
                                    <option value="FEEDBACK" ${ticket.category == 'FEEDBACK' ? 'selected' : ''}>General Feedback</option>
                                </select>
                            </div>
                            <div class="form-group">
                                <label for="editArea"><strong>Area</strong></label>
                                <select id="editArea" name="area" class="form-control form-control-sm">
                                    <option value="" ${empty ticket.area ? 'selected' : ''}>General</option>
                                    <option value="Map" ${ticket.area == 'Map' ? 'selected' : ''}>Map</option>
                                    <option value="Travel Log" ${ticket.area == 'Travel Log' ? 'selected' : ''}>Travel Log</option>
                                    <option value="New Entry" ${ticket.area == 'New Entry' ? 'selected' : ''}>New Entry</option>
                                    <option value="Home" ${ticket.area == 'Home' ? 'selected' : ''}>Home / Stats</option>
                                    <option value="Account / Login" ${ticket.area == 'Account / Login' ? 'selected' : ''}>Account / Login</option>
                                    <option value="Other" ${ticket.area == 'Other' ? 'selected' : ''}>Other</option>
                                </select>
                            </div>
                            <div class="form-group">
                                <label for="editTitle"><strong>Summary</strong></label>
                                <input type="text" id="editTitle" name="title" class="form-control form-control-sm"
                                       maxlength="150" value="<c:out value='${ticket.title}' />" required />
                            </div>
                            <button type="submit" class="btn btn-secondary btn-block btn-sm">Save Details</button>
                        </form>

                        <hr />

                        <form action="${pageContext.request.contextPath}/admin/feedback/lock" method="post" class="mb-3">
                            <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}" />
                            <input type="hidden" name="id" value="${ticket.id}" />
                            <input type="hidden" name="locked" value="${ticket.locked ? 'false' : 'true'}" />
                            <input type="hidden" name="returnTo" value="detail" />
                            <button type="submit" class="btn btn-sm btn-block ${ticket.locked ? 'btn-outline-success' : 'btn-outline-dark'}">
                                ${ticket.locked ? '&#128275; Unlock Comments' : '&#128274; Lock Comments'}
                            </button>
                        </form>

                        <form action="${pageContext.request.contextPath}/admin/feedback/delete" method="post"
                              onsubmit="return confirm('Permanently delete ticket #${ticket.id} and all its comments?');">
                            <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}" />
                            <input type="hidden" name="id" value="${ticket.id}" />
                            <button type="submit" class="btn btn-sm btn-block btn-outline-danger">Delete Ticket</button>
                        </form>
                    </div>
                </div>
            </div>
        </c:if>
    </div>
</div>
</body>
</html>
