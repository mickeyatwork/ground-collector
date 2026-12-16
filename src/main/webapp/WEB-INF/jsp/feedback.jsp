<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<html lang="en">
<head>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width, initial-scale=1, shrink-to-fit=no">
    <title>Feedback</title>
    <base href="${pageContext.request.contextPath}/">
    <link href="assets/css/bootstrap.min.css" rel="stylesheet" integrity="9IVa20McObhMr6JXg6G9MW6nh7IgLsddsd7zslDrJuIhyu15CCWzSx/uB57RaFQ8" crossorigin="anonymous">
    <link href="assets/css/style.css" rel="stylesheet">
</head>
<body>
<jsp:include page="/WEB-INF/jsp/header.jsp" />

<div class="container mt-4">
    <h1>Submit Feedback</h1>
    <p class="text-muted">Spotted a bug, have an idea for an improvement, or want to share general feedback? Let us know below.</p>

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

    <div class="card mt-3">
        <div class="card-body">
            <form action="${pageContext.request.contextPath}/feedback" method="post">
                <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}" />

                <div class="form-row">
                    <div class="form-group col-md-6">
                        <label for="category"><strong>Type</strong></label>
                        <select id="category" name="category" class="form-control" required>
                            <option value="BUG">Bug Report</option>
                            <option value="IMPROVEMENT">Improvement / Feature Request</option>
                            <option value="FEEDBACK" selected>General Feedback</option>
                        </select>
                    </div>
                    <div class="form-group col-md-6">
                        <label for="area"><strong>Area (optional)</strong></label>
                        <select id="area" name="area" class="form-control">
                            <option value="">General</option>
                            <option value="Map">Map</option>
                            <option value="Travel Log">Travel Log</option>
                            <option value="New Entry">New Entry</option>
                            <option value="Home">Home / Stats</option>
                            <option value="Account / Login">Account / Login</option>
                            <option value="Other">Other</option>
                        </select>
                    </div>
                </div>

                <div class="form-group">
                    <label for="title"><strong>Summary</strong></label>
                    <input type="text" id="title" name="title" class="form-control" maxlength="150"
                           placeholder="Brief summary of the bug or idea" required />
                </div>

                <div class="form-group">
                    <label for="description"><strong>Details</strong></label>
                    <textarea id="description" name="description" class="form-control" rows="5" maxlength="2000"
                              placeholder="Describe what happened, steps to reproduce, or what you'd like to see improved..." required></textarea>
                </div>

                <button type="submit" class="btn btn-primary">Submit Feedback</button>
            </form>
        </div>
    </div>

    <h3 class="mt-5">Your Submissions</h3>
    <c:choose>
        <c:when test="${empty mySubmissions}">
            <p class="text-muted">You haven't submitted any feedback yet.</p>
        </c:when>
        <c:otherwise>
            <div class="table-responsive mt-3">
                <table class="table table-striped table-hover mb-0">
                    <thead>
                        <tr>
                            <th>Date</th>
                            <th>Type</th>
                            <th>Area</th>
                            <th>Summary</th>
                            <th>Status</th>
                        </tr>
                    </thead>
                    <tbody>
                        <c:forEach items="${mySubmissions}" var="item">
                            <tr>
                                <td style="white-space: nowrap;"><c:out value="${item.createdAt}" /></td>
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
                                </td>
                                <td><c:out value="${not empty item.area ? item.area : 'General'}" /></td>
                                <td>
                                    <a href="${pageContext.request.contextPath}/feedback/${item.id}" style="font-weight: 600;">
                                        #${item.id} <c:out value="${item.title}" />
                                    </a>
                                    <c:if test="${item.commentCount > 0}">
                                        <span class="badge badge-light border ml-1">${item.commentCount} ${item.commentCount == 1 ? 'comment' : 'comments'}</span>
                                    </c:if>
                                    <c:if test="${item.locked}">
                                        <span class="badge badge-dark ml-1">Locked</span>
                                    </c:if>
                                    <div class="small text-muted mt-1" style="white-space: pre-wrap;"><c:out value="${item.description}" /></div>
                                </td>
                                <td>
                                    <span class="status-badge ${item.statusCssClass}">
                                        <c:out value="${item.statusLabel}" />
                                    </span>
                                </td>
                            </tr>
                        </c:forEach>
                    </tbody>
                </table>
            </div>
        </c:otherwise>
    </c:choose>
</div>
</body>
</html>
