<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<html lang="en">
<head>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width, initial-scale=1, shrink-to-fit=no">
    <title>Preferences</title>
    <base href="${pageContext.request.contextPath}/">
    <link href="assets/css/bootstrap.min.css" rel="stylesheet" integrity="9IVa20McObhMr6JXg6G9MW6nh7IgLsddsd7zslDrJuIhyu15CCWzSx/uB57RaFQ8" crossorigin="anonymous">
    <link href="assets/css/style.css" rel="stylesheet">
    <meta name="theme-color" content="#090E1A">
</head>
<body>
<jsp:include page="/WEB-INF/jsp/header.jsp" />

<div class="container mt-4 mb-5" style="max-width: 720px;">
    <h1>Account Preferences</h1>
    <p class="text-muted">Manage your profile details, username, and password.</p>

    <!-- Profile Details Card -->
    <div class="card mt-3">
        <div class="card-body">
            <h3 class="mb-3">Profile Details</h3>

            <c:if test="${not empty profileSuccess}">
                <div class="alert alert-success" role="alert">
                    <c:out value="${profileSuccess}" />
                </div>
            </c:if>
            <c:if test="${not empty profileError}">
                <div class="alert alert-danger" role="alert">
                    <c:out value="${profileError}" />
                </div>
            </c:if>

            <form action="${pageContext.request.contextPath}/preferences/profile" method="post">
                <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}" />

                <div class="form-group">
                    <label for="email"><strong>Email</strong></label>
                    <input type="email" id="email" class="form-control" value="<c:out value='${profile.email}' />" readonly disabled />
                    <small class="form-text text-muted">Email changes will be available once email verification is enabled.</small>
                </div>

                <div class="form-row">
                    <div class="form-group col-md-6">
                        <label for="firstName"><strong>First Name</strong></label>
                        <input type="text" id="firstName" name="firstName" class="form-control"
                               value="<c:out value='${profile.firstName}' />" maxlength="100" required />
                    </div>
                    <div class="form-group col-md-6">
                        <label for="lastName"><strong>Last Name</strong></label>
                        <input type="text" id="lastName" name="lastName" class="form-control"
                               value="<c:out value='${profile.lastName}' />" maxlength="100" required />
                    </div>
                </div>

                <div class="form-group">
                    <label for="favouriteTeam"><strong>Favourite Team</strong></label>
                    <select id="favouriteTeam" name="favouriteTeam" class="form-control" required>
                        <option value="0">--Select Option--</option>
                        <c:forEach items="${teamName}" var="team">
                            <option value="${team.id}" <c:if test="${team.id == profile.favouriteTeam}">selected</c:if>>
                                <c:out value="${team.name}" />
                            </option>
                        </c:forEach>
                    </select>
                </div>

                <button type="submit" class="btn btn-primary">Save Profile</button>
            </form>
        </div>
    </div>

    <!-- Change Username Card -->
    <div class="card mt-4">
        <div class="card-body">
            <h3 class="mb-3">Change Username</h3>

            <c:if test="${not empty usernameSuccess}">
                <div class="alert alert-success" role="alert">
                    <c:out value="${usernameSuccess}" />
                </div>
            </c:if>
            <c:if test="${not empty usernameError}">
                <div class="alert alert-danger" role="alert">
                    <c:out value="${usernameError}" />
                </div>
            </c:if>

            <form action="${pageContext.request.contextPath}/preferences/username" method="post">
                <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}" />

                <div class="form-group">
                    <label for="currentUsername"><strong>Current Username</strong></label>
                    <input type="text" id="currentUsername" class="form-control" value="<c:out value='${profile.username}' />" readonly disabled />
                </div>

                <div class="form-group">
                    <label for="newUsername"><strong>New Username</strong></label>
                    <input type="text" id="newUsername" name="newUsername" class="form-control"
                           minlength="3" maxlength="50" autocomplete="username" required />
                    <small class="form-text text-muted">3–50 characters, no spaces. You will use this username the next time you log in.</small>
                </div>

                <button type="submit" class="btn btn-primary">Update Username</button>
            </form>
        </div>
    </div>

    <!-- Change Password Card -->
    <div class="card mt-4">
        <div class="card-body">
            <h3 class="mb-3">Change Password</h3>

            <c:if test="${not empty passwordSuccess}">
                <div class="alert alert-success" role="alert">
                    <c:out value="${passwordSuccess}" />
                </div>
            </c:if>
            <c:if test="${not empty passwordError}">
                <div class="alert alert-danger" role="alert">
                    <c:out value="${passwordError}" />
                </div>
            </c:if>

            <form action="${pageContext.request.contextPath}/preferences/password" method="post">
                <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}" />

                <div class="form-group">
                    <label for="currentPassword"><strong>Current Password</strong></label>
                    <input type="password" id="currentPassword" name="currentPassword" class="form-control"
                           autocomplete="current-password" required />
                </div>

                <div class="form-group">
                    <label for="newPassword"><strong>New Password</strong></label>
                    <input type="password" id="newPassword" name="newPassword" class="form-control"
                           minlength="8" autocomplete="new-password" required />
                    <small class="form-text text-muted">Minimum 8 characters.</small>
                </div>

                <div class="form-group">
                    <label for="confirmPassword"><strong>Confirm New Password</strong></label>
                    <input type="password" id="confirmPassword" name="confirmPassword" class="form-control"
                           minlength="8" autocomplete="new-password" required />
                </div>

                <button type="submit" class="btn btn-primary">Change Password</button>
            </form>
        </div>
    </div>
</div>
</body>
</html>
