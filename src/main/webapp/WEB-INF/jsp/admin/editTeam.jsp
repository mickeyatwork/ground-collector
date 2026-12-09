<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="form" uri="http://www.springframework.org/tags/form" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<html lang="en">
<head>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width, initial-scale=1, shrink-to-fit=no">
    <title>Edit Team</title>
    <base href="${pageContext.request.contextPath}/">
    <link href="assets/css/bootstrap.min.css" rel="stylesheet" integrity="9IVa20McObhMr6JXg6G9MW6nh7IgLsddsd7zslDrJuIhyu15CCWzSx/uB57RaFQ8" crossorigin="anonymous">
    <link href="assets/css/style.css" rel="stylesheet">
</head>
<body>
<jsp:include page="/WEB-INF/jsp/header.jsp" />

<div class="container mt-4">
    <h1>Edit Team: ${team.name}</h1>
    
    <form:form modelAttribute="team" action="${pageContext.request.contextPath}/admin/dashboard/editTeam" method="post">
        <form:hidden path="id" />
        
        <div class="form-group mb-3">
            <label for="name">Name</label>
            <form:input path="name" id="name" cssClass="form-control" />
        </div>
        
        <div class="form-group mb-3">
            <label for="country">Country</label>
            <form:input path="country" id="country" cssClass="form-control" />
        </div>
        
        <div class="form-group mb-3">
            <label for="founded">Founded</label>
            <form:input path="founded" id="founded" cssClass="form-control" type="number" />
        </div>
        
        <div class="form-group mb-3">
            <label for="leagueId">League ID</label>
            <form:input path="leagueId" id="leagueId" cssClass="form-control" type="number" />
        </div>
        
        <div class="form-group mb-3">
            <label for="groundId">Ground ID</label>
            <form:input path="groundId" id="groundId" cssClass="form-control" type="number" />
        </div>
        
        <div class="form-group mb-3">
            <label for="logo">Logo URL</label>
            <form:input path="logo" id="logo" cssClass="form-control" />
        </div>

        <button type="submit" class="btn btn-primary">Save Changes</button>
        <a href="${pageContext.request.contextPath}/admin/dashboard" class="btn btn-secondary">Cancel</a>
    </form:form>

    <hr class="my-4" />

    <div class="card mb-5">
        <div class="card-header">
            <strong>Previous Grounds</strong>
        </div>
        <div class="card-body">
            <c:choose>
                <c:when test="${empty historyList}">
                    <p class="text-muted">No previous grounds linked to this club yet.</p>
                </c:when>
                <c:otherwise>
                    <div class="table-responsive mb-4">
                    <table class="table table-sm table-bordered mb-0">
                        <thead>
                            <tr>
                                <th>Ground</th>
                                <th>Years</th>
                                <th>Reason</th>
                                <th style="width: 100px;">Action</th>
                            </tr>
                        </thead>
                        <tbody>
                            <c:forEach items="${historyList}" var="h">
                                <tr>
                                    <td>
                                        <a href="${pageContext.request.contextPath}/admin/dashboard/editGround/${h.groundId}">
                                            ${groundNamesById[h.groundId] != null ? groundNamesById[h.groundId] : 'Ground #'}${groundNamesById[h.groundId] == null ? h.groundId : ''}
                                        </a>
                                    </td>
                                    <td>${h.formattedYears}</td>
                                    <td>${h.reason}</td>
                                    <td>
                                        <form action="${pageContext.request.contextPath}/admin/dashboard/editTeam/${team.id}/deleteHistory/${h.id}" method="post" style="display:inline;">
                                            <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}" />
                                            <button type="submit" class="btn btn-danger btn-sm">Remove</button>
                                        </form>
                                    </td>
                                </tr>
                            </c:forEach>
                        </tbody>
                    </table>
                    </div>
                </c:otherwise>
            </c:choose>

            <h6>Link a Previous Ground</h6>
            <form action="${pageContext.request.contextPath}/admin/dashboard/editTeam/${team.id}/addHistory" method="post">
                <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}" />
                <div class="row">
                    <div class="col-md-4 form-group mb-2">
                        <label for="historyGroundId">Ground</label>
                        <select name="groundId" id="historyGroundId" class="form-control" required>
                            <option value="">-- Select Ground --</option>
                            <c:forEach items="${grounds}" var="g">
                                <option value="${g.id}">${g.name}${g.active == false ? ' (Former)' : ''}</option>
                            </c:forEach>
                        </select>
                    </div>
                    <div class="col-md-2 form-group mb-2">
                        <label for="startYear">Start Year</label>
                        <input type="number" name="startYear" id="startYear" class="form-control" placeholder="e.g. 1913" min="1850" max="2100" />
                    </div>
                    <div class="col-md-2 form-group mb-2">
                        <label for="endYear">End Year</label>
                        <input type="number" name="endYear" id="endYear" class="form-control" placeholder="e.g. 2006" min="1850" max="2100" />
                    </div>
                    <div class="col-md-3 form-group mb-2">
                        <label for="reason">Reason (Optional)</label>
                        <select name="reason" id="reason" class="form-control">
                            <option value="">-- None --</option>
                            <option value="DEMOLISHED">Demolished</option>
                            <option value="RELOCATION">Relocation</option>
                            <option value="GROUND_SHARE">Ground Share</option>
                            <option value="TEMPORARY">Temporary</option>
                            <option value="NAME_CHANGE">Name Change</option>
                        </select>
                    </div>
                    <div class="col-md-1 form-group mb-2 d-flex align-items-end">
                        <button type="submit" class="btn btn-success">Link</button>
                    </div>
                </div>
            </form>
        </div>
    </div>
</div>
</body>
</html>
