<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="form" uri="http://www.springframework.org/tags/form" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<html lang="en">
<head>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width, initial-scale=1, shrink-to-fit=no">
    <title>${isFormerMode ? 'Add Old / Former Ground' : 'Add Ground'}</title>
    <base href="${pageContext.request.contextPath}/">
    <link href="assets/css/bootstrap.min.css" rel="stylesheet" integrity="9IVa20McObhMr6JXg6G9MW6nh7IgLsddsd7zslDrJuIhyu15CCWzSx/uB57RaFQ8" crossorigin="anonymous">
    <link href="assets/css/style.css" rel="stylesheet">
</head>
<body>
<jsp:include page="/WEB-INF/jsp/header.jsp" />

<div class="container mt-4 mb-5">
    <h1>${isFormerMode ? 'Add Old / Former Ground' : 'Add New Ground'}</h1>

    <form:form modelAttribute="ground" action="${pageContext.request.contextPath}/admin/dashboard/addGround" method="post">
        <div class="form-group mb-3">
            <label for="name">Name</label>
            <form:input path="name" id="name" cssClass="form-control" required="required" />
        </div>

        <div class="form-group mb-3">
            <label for="aliases">Aliases (comma-separated)</label>
            <form:input path="aliases" id="aliases" cssClass="form-control" />
        </div>

        <div class="form-group mb-3">
            <label for="city">City</label>
            <form:input path="city" id="city" cssClass="form-control" />
        </div>

        <div class="form-group mb-3">
            <label for="capacity">Capacity</label>
            <form:input path="capacity" id="capacity" cssClass="form-control" />
        </div>

        <div class="form-group mb-3">
            <label for="built">Year Built</label>
            <form:input path="built" id="built" cssClass="form-control" type="number" />
        </div>

        <div class="row">
            <div class="col-md-6 form-group mb-3">
                <label for="lat">Latitude</label>
                <form:input path="lat" id="lat" cssClass="form-control" placeholder="e.g. 51.5577" />
            </div>
            <div class="col-md-6 form-group mb-3">
                <label for="lng">Longitude</label>
                <form:input path="lng" id="lng" cssClass="form-control" placeholder="e.g. -0.1028" />
            </div>
        </div>

        <div class="form-group mb-3">
            <label for="image">Image URL</label>
            <form:input path="image" id="image" cssClass="form-control" />
        </div>

        <div class="form-group mb-4">
            <div class="form-check">
                <form:checkbox path="active" id="active" cssClass="form-check-input" />
                <label class="form-check-label" for="active">Active (uncheck for old / demolished grounds)</label>
            </div>
        </div>

        <div class="card mb-4">
            <div class="card-header">
                <strong>Link to Previous Club (Optional)</strong>
            </div>
            <div class="card-body">
                <p class="text-muted small">If this is a former ground, link it to the club that previously played here. You can add additional clubs later on the Edit Ground page.</p>
                <div class="form-group mb-3">
                    <label for="previousTeamId">Previous Club</label>
                    <select name="previousTeamId" id="previousTeamId" class="form-control">
                        <option value="">-- None --</option>
                        <c:forEach items="${teams}" var="team">
                            <option value="${team.id}">${team.name}</option>
                        </c:forEach>
                    </select>
                </div>

                <div class="row">
                    <div class="col-md-4 form-group mb-3">
                        <label for="startYear">Start Year</label>
                        <input type="number" name="startYear" id="startYear" class="form-control" placeholder="e.g. 1913" min="1850" max="2100" />
                    </div>
                    <div class="col-md-4 form-group mb-3">
                        <label for="endYear">End Year</label>
                        <input type="number" name="endYear" id="endYear" class="form-control" placeholder="e.g. 2006" min="1850" max="2100" />
                    </div>
                    <div class="col-md-4 form-group mb-3">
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
                </div>
            </div>
        </div>

        <button type="submit" class="btn btn-primary">Create Ground</button>
        <a href="${pageContext.request.contextPath}/admin/dashboard" class="btn btn-secondary">Cancel</a>
    </form:form>
</div>
</body>
</html>
