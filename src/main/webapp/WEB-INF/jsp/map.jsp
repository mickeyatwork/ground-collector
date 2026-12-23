<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="form" uri="http://www.springframework.org/tags/form" %>
<%@ taglib prefix="spring" uri="http://www.springframework.org/tags" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="th" uri="http://www.springframework.org/tags/form" %>
<%@ taglib prefix="sec" uri="http://www.springframework.org/security/tags" %>

<html>
<head>
    <title>Grounds Map</title>
    <meta name="viewport" content="width=device-width, initial-scale=1, shrink-to-fit=no">
    <link href="assets/css/bootstrap.min.css" rel="stylesheet" integrity="9IVa20McObhMr6JXg6G9MW6nh7IgLsddsd7zslDrJuIhyu15CCWzSx/uB57RaFQ8" crossorigin="anonymous">
    <link href="assets/css/style.css" rel="stylesheet">
    <style>

        #map {
            height: 100%;
            width: 100%;
        }

        html,
        body {
            height: 100%;
            margin: 0;
            padding: 0;
        }

        navbar,
        navbar-expand-md,
        navbar-dark,
        bg-dark,
        mb-4{
            padding-bottom: 0;
            margin-bottom: 0;
        }

        .gm-style-iw button:focus {
            outline: 0;
        }

        .former-grounds-control {
            padding: 0 10px 0 0;
        }

        .former-grounds-btn {
            background-color: #fff;
            border: 2px solid #fff;
            color: rgb(25, 25, 25);
            font-size: 14px;
            line-height: 32px;
            margin: 0;
            padding: 0 8px;
        }

        .former-grounds-btn.active {
            background-color: #F59E0B;
            border-color: #F59E0B;
            color: #0F172A;
            font-weight: 600;
        }

        @media (max-width: 768px) {
            .former-grounds-btn {
                font-size: 12px;
                line-height: 26px;
                padding: 0 6px;
            }
        }
    </style>

    <script>
        let map;
        let mapId = '14d32a9abef6b78c19c62124';
        let markers = [];
        let visitedMarkers = [];
        let iMarker = [];
        let imageMarkers = [];

        // Setting up a custom marker icon
        const iconBase =
            "${pageContext.request.contextPath}/images/";
        const icons = {
            stadium: {
                icon: iconBase + "stadium-icon.png",
            },
            visitedStadium: {
                icon: iconBase + "stadium-icon-visited.png",
            }
        };

        let markerLat,
            markerLong,
            groundNameArray,
            groundCityArray,
            groundCapacityArray,
            groundHomeToArray,
            homeTeamImageArray,
            leagueIdArray,
            allGrounds,
            visitedGrounds,
            i;

        // Get all available ground markers from the db
        markerLat = [
            <c:forEach var="s" items="${geoLocData}" varStatus="status">
            <c:out value="${s.lat}"/>,
            </c:forEach>];
        markerLong = [
            <c:forEach var="s" items="${geoLocData}" varStatus="status">
            <c:out value="${s.lng}"/>,
            </c:forEach>];

        let groundName = '';
        <c:forEach var="s" items="${geoLocData}">
        groundName += '<c:out value="${s.name}" />,'
        </c:forEach>;
        groundNameArray = groundName.split(",");

        let groundCity = '';
        <c:forEach var="s" items="${geoLocData}">
        groundCity += '<c:out value="${s.city}" />/'
        </c:forEach>;
        groundCityArray = groundCity.split("/");

        let groundCapacity = '';
        <c:forEach var="s" items="${geoLocData}">
        groundCapacity += '<c:out value="${s.capacity}"/>/'
        </c:forEach>;
        groundCapacityArray = groundCapacity.split("/");

        let groundHomeTo = '';
        <c:forEach var="s" items="${geoLocData}">
        groundHomeTo += '<c:out value="${s.homeTeam}" />,'
        </c:forEach>;
        groundHomeToArray = groundHomeTo.split(",");

        let homeTeamImage = '';
        <c:forEach var="s" items="${geoLocData}">
        homeTeamImage += '<c:out value="${s.homeTeamImage}" />,'
        </c:forEach>;
        homeTeamImageArray = homeTeamImage.split(",");

        let leagueId = '';
        <c:forEach var="s" items="${geoLocData}">
        leagueId += '<c:out value="${s.leagueId}" />,'
        </c:forEach>;
        leagueIdArray = leagueId.split(",");

        let groundActiveArray = [
            <c:forEach var="s" items="${geoLocData}">
            ${s.active == null ? true : s.active},
            </c:forEach>];

        let groundFormerYearsArray = [
            <c:forEach var="s" items="${geoLocData}">
            '<c:out value="${s.formerYears}" />',
            </c:forEach>];

        let groundHistoryReasonArray = [
            <c:forEach var="s" items="${geoLocData}">
            '<c:out value="${s.historyReason}" />',
            </c:forEach>];

        let groundNationalArray = [
            <c:forEach var="s" items="${geoLocData}">
            ${s.national == true},
            </c:forEach>];

        // Get visited markers from the db
        let vMarkerLat, vMarkerLong, vGroundNameArray, vGroundCityArray, vGroundCapacityArray, vGroundHomeToArray, vHomeTeamImageArray, vLeagueIdArray;

        vMarkerLat = [
            <c:forEach var="v" items="${geoLocVisited}" varStatus="status">
            <c:out value="${v.lat}"/>,
            </c:forEach>];
        vMarkerLong = [
            <c:forEach var="v" items="${geoLocVisited}" varStatus="status">
            <c:out value="${v.lng}"/>,
            </c:forEach>];

        let vGroundName = '';
        <c:forEach var="v" items="${geoLocVisited}">
        vGroundName += '<c:out value="${v.name}" />,'
        </c:forEach>;
        vGroundNameArray = vGroundName.split(",");

        let vGroundCity = '';
        <c:forEach var="v" items="${geoLocVisited}">
        vGroundCity += '<c:out value="${v.city}" />/'
        </c:forEach>;
        vGroundCityArray = vGroundCity.split("/");

        let vGroundCapacity = '';
        <c:forEach var="v" items="${geoLocVisited}">
        vGroundCapacity += '<c:out value="${v.capacity}"/>/'
        </c:forEach>;
        vGroundCapacityArray = vGroundCapacity.split("/");

        let vGroundHomeTo = '';
        <c:forEach var="v" items="${geoLocVisited}">
        vGroundHomeTo += '<c:out value="${v.homeTeam}" />,'
        </c:forEach>;
        vGroundHomeToArray = vGroundHomeTo.split(",");

        let vHomeTeamImage = '';
        <c:forEach var="v" items="${geoLocVisited}">
        vHomeTeamImage += '<c:out value="${v.homeTeamImage}" />,'
        </c:forEach>;
        vHomeTeamImageArray = vHomeTeamImage.split(",");

        let vLeagueId = '';
        <c:forEach var="v" items="${geoLocVisited}">
        vLeagueId += '<c:out value="${v.leagueId}" />,'
        </c:forEach>;
        vLeagueIdArray = vLeagueId.split(",");

        let vGroundActiveArray = [
            <c:forEach var="v" items="${geoLocVisited}">
            ${v.active == null ? true : v.active},
            </c:forEach>];

        let vGroundFormerYearsArray = [
            <c:forEach var="v" items="${geoLocVisited}">
            '<c:out value="${v.formerYears}" />',
            </c:forEach>];

        let vGroundHistoryReasonArray = [
            <c:forEach var="v" items="${geoLocVisited}">
            '<c:out value="${v.historyReason}" />',
            </c:forEach>];

        let vGroundNationalArray = [
            <c:forEach var="v" items="${geoLocVisited}">
            ${v.national == true},
            </c:forEach>];

        const competitions = new Map();
        <c:forEach var="c" items="${competitions}">
        competitions.set(${c.id}, '<c:out value="${c.name}"/>');
        </c:forEach>
    </script>
</head>
<body>
<jsp:include page="/WEB-INF/jsp/header.jsp" />
<div id="map"></div>
<script type="text/javascript" src="${pageContext.request.contextPath}/assets/js/map.js"></script>
<script
        src="https://maps.googleapis.com/maps/api/js?key=${mapsKey}&callback=initMap&map_id=14d32a9abef6b78c19c62124&v=weekly&libraries=marker"
        defer
></script>
</body>
</html>