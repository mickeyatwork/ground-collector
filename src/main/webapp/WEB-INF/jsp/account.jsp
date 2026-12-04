<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="form" uri="http://www.springframework.org/tags/form" %>
<%@ taglib prefix="spring" uri="http://www.springframework.org/tags" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>

<html lang="en">
<head>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width, initial-scale=1, shrink-to-fit=no">
    <meta name="description" content="">
    <title>Create Account</title>
    <!-- Bootstrap core CSS -->
    <link href="assets/css/bootstrap.min.css" rel="stylesheet" crossorigin="anonymous">
    <link href="assets/css/style.css" rel="stylesheet">

    <meta name="theme-color" content="#563d7c">

    <style>
        .error {
            color: #dc3545;
            font-size: 0.9rem;
        }
    </style>
</head>
<body>
<div class="container" style="max-width: 600px;">
    <div class="mb-3">
        <h1>Create Account</h1>
    </div>

    <div class="alert alert-info" role="alert">
        New accounts require admin approval before you can log in.
    </div>

    <c:if test="${not empty param.error}">
        <div class="alert alert-danger" role="alert">
            Invalid or duplicate details. Please check your information and try again.
        </div>
    </c:if>

    <form:form modelAttribute="account" method="post">
        <form:errors path="*" cssClass="alert alert-danger" element="div" />

        <div class="form-group">
            <label for="username">Username</label>
            <form:input path="username" id="username" cssClass="form-control" required="required" />
        </div>

        <div class="form-group">
            <label for="email">Email</label>
            <form:input path="email" id="email" type="email" cssClass="form-control" required="required" />
        </div>

        <div class="form-group">
            <label for="firstName">First Name</label>
            <form:input path="firstName" id="firstName" cssClass="form-control" required="required" />
        </div>

        <div class="form-group">
            <label for="lastName">Last Name</label>
            <form:input path="lastName" id="lastName" cssClass="form-control" required="required" />
        </div>

        <div class="form-group">
            <label for="favouriteTeam">Favourite Team</label>
            <form:select path="favouriteTeam" id="favouriteTeam" cssClass="form-control" required="required">
                <form:option value="0" label="--Select Option--" />
                <c:forEach items="${teamName}" var="team">
                    <form:option value="${team.id}" label="${team.name}" />
                </c:forEach>
            </form:select>
        </div>

        <div class="form-group">
            <label for="password">Password</label>
            <input type="password" name="password" id="password" class="form-control" required />
        </div>

        <div class="form-group">
            <label for="matchingPassword">Confirm Password</label>
            <input type="password" name="matchingPassword" id="matchingPassword" class="form-control" required />
        </div>

        <div class="mt-4 d-flex align-items-center justify-content-between">
            <input type="submit" class="btn btn-lg btn-primary" role="button" value="Sign Up" />
            <a href="login">Already have an account? Log in</a>
        </div>
    </form:form>
</div>
</body>
</html>