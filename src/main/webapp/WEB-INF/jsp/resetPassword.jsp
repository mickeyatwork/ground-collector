<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<html lang="en">
<head>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width, initial-scale=1, shrink-to-fit=no">
    <title>Reset Password</title>
    <link href="assets/css/bootstrap.min.css" rel="stylesheet" crossorigin="anonymous">
    <link href="assets/css/style.css" rel="stylesheet">
    <meta name="theme-color" content="#090E1A">
</head>
<body>
<div class="container mt-5" style="max-width: 520px;">
    <div class="mb-3">
        <h1>Reset Password</h1>
    </div>

    <c:choose>
        <c:when test="${validToken}">
            <c:if test="${not empty errorMessage}">
                <div class="alert alert-danger" role="alert">
                    <c:out value="${errorMessage}" />
                </div>
            </c:if>

            <div class="card">
                <div class="card-body">
                    <form action="${pageContext.request.contextPath}/reset-password" method="post">
                        <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}" />
                        <input type="hidden" name="token" value="<c:out value='${token}' />" />

                        <div class="form-group">
                            <label for="password"><strong>New Password</strong></label>
                            <input type="password" id="password" name="password" class="form-control"
                                   minlength="8" autocomplete="new-password" required />
                            <small class="form-text text-muted">Minimum 8 characters.</small>
                        </div>

                        <div class="form-group">
                            <label for="confirmPassword"><strong>Confirm New Password</strong></label>
                            <input type="password" id="confirmPassword" name="confirmPassword" class="form-control"
                                   minlength="8" autocomplete="new-password" required />
                        </div>

                        <div class="mt-4 d-flex align-items-center justify-content-between">
                            <button type="submit" class="btn btn-primary">Reset Password</button>
                            <a href="login">Back to Login</a>
                        </div>
                    </form>
                </div>
            </div>
        </c:when>
        <c:otherwise>
            <div class="alert alert-danger" role="alert">
                This password reset link is invalid or has expired. Reset links are single-use and expire after 1 hour.
            </div>
            <div class="mt-3 d-flex align-items-center justify-content-between">
                <a href="forgot-password" class="btn btn-primary">Request a New Link</a>
                <a href="login">Back to Login</a>
            </div>
        </c:otherwise>
    </c:choose>
</div>
</body>
</html>
