<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<html lang="en">
<head>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width, initial-scale=1, shrink-to-fit=no">
    <title>Forgot Password</title>
    <link href="assets/css/bootstrap.min.css" rel="stylesheet" crossorigin="anonymous">
    <link href="assets/css/style.css" rel="stylesheet">
    <meta name="theme-color" content="#090E1A">
</head>
<body>
<div class="container mt-5" style="max-width: 520px;">
    <div class="mb-3">
        <h1>Forgot Password</h1>
        <p class="text-muted">Enter the email address associated with your account and we'll send you a link to reset your password.</p>
    </div>

    <c:if test="${not empty param.sent}">
        <div class="alert alert-success" role="alert">
            If an account with that email address exists, we've sent a password reset link. Please check your inbox (and spam folder).
        </div>
    </c:if>

    <div class="card">
        <div class="card-body">
            <form action="${pageContext.request.contextPath}/forgot-password" method="post">
                <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}" />

                <div class="form-group">
                    <label for="email"><strong>Email Address</strong></label>
                    <input type="email" id="email" name="email" class="form-control"
                           placeholder="you@example.com" autocomplete="email" required />
                </div>

                <div class="mt-4 d-flex align-items-center justify-content-between">
                    <button type="submit" class="btn btn-primary">Send Reset Link</button>
                    <a href="login">Back to Login</a>
                </div>
            </form>
        </div>
    </div>
</div>
</body>
</html>
