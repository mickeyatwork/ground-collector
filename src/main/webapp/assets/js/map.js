let isCleared = false;
let activeButtonState = 'all';
let showFormerGrounds = false;
let allVisitedMarkers = [];

function initMap() {
    const styledMapType = new google.maps.StyledMapType(
        [
            {
                "featureType": "administrative",
                "stylers": [
                    {
                        "visibility": "off"
                    }
                ]
            },
            {
                "featureType": "administrative.country",
                "stylers": [
                    {
                        "visibility": "off"
                    }
                ]
            },
            {
                "featureType": "administrative.locality",
                "stylers": [
                    {
                        "color": "#000000"
                    },
                    {
                        "visibility": "off"
                    }
                ]
            },
            {
                "featureType": "administrative.province",
                "stylers": [
                    {
                        "visibility": "off"
                    }
                ]
            },
            {
                "featureType": "poi",
                "stylers": [
                    {
                        "visibility": "off"
                    }
                ]
            },
            {
                "featureType": "road",
                "stylers": [
                    {
                        "visibility": "off"
                    }
                ]
            },
            {
                "featureType": "transit",
                "stylers": [
                    {
                        "visibility": "off"
                    }
                ]
            },
        ],
        {name: "Visited"}
    );

    map = new google.maps.Map(document.getElementById("map"), {
        zoom: 8,
        center: {lat: 52.954156, lng: -1.255423},
        mapTypeId: "terrain",
        disableDefaultUI: true,
        zoomControl: true,
        mapId: '14d32a9abef6b78c19c62124',
        mapTypeControlOptions: {
            mapTypeIds: [],
        },

    });

    map.mapTypes.set("visited", styledMapType);
    map.setMapTypeId("visited");

    function createControl(text, title, onClick) {
        const controlButton = document.createElement("button");
        controlButton.style.backgroundColor = "#fff";
        controlButton.style.border = "2px solid #fff";
        controlButton.style.borderRadius = "3px";
        controlButton.style.boxShadow = "0 2px 6px rgba(0,0,0,.3)";
        controlButton.style.color = "rgb(25,25,25)";
        controlButton.style.cursor = "pointer";
        controlButton.style.fontFamily = "Roboto,Arial,sans-serif";
        controlButton.style.fontSize = "16px";
        controlButton.style.lineHeight = "38px";
        controlButton.style.margin = "8px 0 22px";
        controlButton.style.padding = "0 5px";
        controlButton.style.textAlign = "center";
        controlButton.textContent = text;
        controlButton.title = title;
        controlButton.type = "button";
        controlButton.addEventListener("click", onClick);
        return controlButton;
    }

    const combinedControlDiv = document.createElement("div");
    combinedControlDiv.appendChild(createControl("Combined", "Click to show all grounds with visited ones marked", () => {
        activeButtonState = 'combined';
        updateMap();
    }));
    combinedControlDiv.style.padding = "10 10 10 5";
    map.controls[google.maps.ControlPosition.TOP_RIGHT].push(combinedControlDiv);

    const visitedControlDiv = document.createElement("div");
    visitedControlDiv.appendChild(createControl("Visited", "Click to highlight visited grounds", () => {
        activeButtonState = 'visited';
        updateMap();
    }));
    visitedControlDiv.style.padding = "10 5 10 5";
    map.controls[google.maps.ControlPosition.TOP_RIGHT].push(visitedControlDiv);

    const allControlDiv = document.createElement("div");
    allControlDiv.appendChild(createControl("All", "Show all available grounds", () => {
        activeButtonState = 'all';
        updateMap();
    }));
    allControlDiv.style.padding = "10 5 10 10";
    map.controls[google.maps.ControlPosition.TOP_RIGHT].push(allControlDiv);

    const formerControlDiv = document.createElement("div");
    formerControlDiv.className = "former-grounds-control";
    const formerButton = createControl("Former Grounds: Off", "Toggle old / demolished grounds on the map", () => {
        showFormerGrounds = !showFormerGrounds;
        if (showFormerGrounds) {
            formerButton.textContent = "Former Grounds: On";
            formerButton.classList.add("active");
        } else {
            formerButton.textContent = "Former Grounds: Off";
            formerButton.classList.remove("active");
        }
        updateMap();
    });
    formerButton.className = "former-grounds-btn";
    formerButton.style.backgroundColor = "";
    formerButton.style.border = "";
    formerButton.style.color = "";
    formerButton.style.fontSize = "";
    formerButton.style.lineHeight = "";
    formerButton.style.margin = "";
    formerButton.style.padding = "";
    formerControlDiv.appendChild(formerButton);
    map.controls[google.maps.ControlPosition.RIGHT_TOP].push(formerControlDiv);

    addMarker();
    createAllVisitedMarkers();
    createLeagueFilterControl();
    updateMap();
}

function createLeagueFilterControl() {
    const leagueFilterContainer = document.createElement("div");
    leagueFilterContainer.id = "leagueFilterContainer";
    leagueFilterContainer.style.backgroundColor = "#fff";
    leagueFilterContainer.style.color = "#0F172A";
    leagueFilterContainer.style.border = "2px solid #fff";
    leagueFilterContainer.style.borderRadius = "3px";
    leagueFilterContainer.style.boxShadow = "0 2px 6px rgba(0,0,0,.3)";
    leagueFilterContainer.style.margin = "8px 0 22px";
    leagueFilterContainer.style.maxHeight = "80vh";
    leagueFilterContainer.style.display = "flex";
    leagueFilterContainer.style.flexDirection = "column";

    const toggleButton = document.createElement("div");
    toggleButton.id = "leagueFilterToggle";
    toggleButton.textContent = "Filter Leagues ▼";
    toggleButton.title = "Click to toggle league filter";
    toggleButton.style.padding = "10px";
    toggleButton.style.cursor = "pointer";
    toggleButton.style.fontWeight = "bold";
    toggleButton.style.textAlign = "center";
    leagueFilterContainer.appendChild(toggleButton);

    const leagueFilterDiv = document.createElement("div");
    leagueFilterDiv.id = "leagueFilterDiv";
    leagueFilterDiv.style.padding = "0 10px 10px 10px";
    leagueFilterDiv.style.display = "none";
    leagueFilterDiv.style.overflowY = "auto";
    leagueFilterContainer.appendChild(leagueFilterDiv);

    toggleButton.addEventListener("click", () => {
        if (leagueFilterDiv.style.display === "none") {
            leagueFilterDiv.style.display = "block";
            toggleButton.textContent = "Filter Leagues ▲";
        } else {
            leagueFilterDiv.style.display = "none";
            toggleButton.textContent = "Filter Leagues ▼";
        }
    });

    const uniqueLeagueIds = new Set(leagueIdArray.filter(id => id));

    const allCheckbox = createCheckbox("All Leagues", "all", true);
    leagueFilterDiv.appendChild(allCheckbox.div);

    const clearCheckbox = createCheckbox("Clear", "clear", false);
    leagueFilterDiv.appendChild(clearCheckbox.div);

    const checkboxes = [];
    
    for (const [leagueIdNum, leagueName] of competitions) {
        const leagueIdStr = leagueIdNum.toString();
        if (uniqueLeagueIds.has(leagueIdStr)) {
            const checkbox = createCheckbox(leagueName, leagueIdStr, true);
            checkboxes.push(checkbox);
            leagueFilterDiv.appendChild(checkbox.div);
        }
    }

    const hasNationalGrounds = (typeof groundNationalArray !== 'undefined' && groundNationalArray.some(Boolean)) ||
        (typeof vGroundNationalArray !== 'undefined' && vGroundNationalArray.some(Boolean));
    if (hasNationalGrounds) {
        const nationalCheckbox = createCheckbox("National Stadiums", "national", true);
        checkboxes.push(nationalCheckbox);
        leagueFilterDiv.appendChild(nationalCheckbox.div);
    }

    allCheckbox.input.addEventListener("change", () => {
        checkboxes.forEach(cb => cb.input.checked = allCheckbox.input.checked);
        if (allCheckbox.input.checked) {
            clearCheckbox.input.checked = false;
            isCleared = false;
        }
        updateMap();
    });

    clearCheckbox.input.addEventListener("change", () => {
        isCleared = clearCheckbox.input.checked;
        if (clearCheckbox.input.checked) {
            allCheckbox.input.checked = false;
            checkboxes.forEach(cb => cb.input.checked = false);
        }
        updateMap();
    });

    checkboxes.forEach(cb => {
        cb.input.addEventListener("change", () => {
            if (cb.input.checked) {
                clearCheckbox.input.checked = false;
                isCleared = false;
            }
            allCheckbox.input.checked = checkboxes.every(c => c.input.checked);
            if (checkboxes.every(c => !c.input.checked)) {
                clearCheckbox.input.checked = true;
                isCleared = true;
            }
            updateMap();
        });
    });

    const wrapperDiv = document.createElement("div");
    wrapperDiv.style.padding = "10px 10px 10px 5px";
    wrapperDiv.appendChild(leagueFilterContainer);

    map.controls[google.maps.ControlPosition.TOP_RIGHT].push(wrapperDiv);
}

function createCheckbox(text, value, checked) {
    const div = document.createElement("div");
    const input = document.createElement("input");
    const uniqueId = 'checkbox-' + value + '-' + Math.floor(Math.random() * 10000);
    input.type = "checkbox";
    input.id = uniqueId;
    input.value = value;
    input.checked = checked;
    input.style.marginRight = "6px";
    input.style.cursor = "pointer";
    input.style.accentColor = "#F59E0B";

    const label = document.createElement("label");
    label.htmlFor = uniqueId;
    label.textContent = text;
    label.style.fontFamily = "Roboto,Arial,sans-serif";
    label.style.fontSize = "15px";
    label.style.color = "#0F172A";
    label.style.fontWeight = "500";
    label.style.cursor = "pointer";

    div.appendChild(input);
    div.appendChild(label);
    return { div, input };
}

function buildInfoWindowContent(name, city, capacity, homeTeam, leagueId, isActive, formerYears, historyReason, isNational) {
    const parsedLeagueId = parseInt(leagueId);
    const hasLeague = !isNaN(parsedLeagueId) && competitions.has(parsedLeagueId);
    const leagueName = hasLeague ? competitions.get(parsedLeagueId) : 'N/A';
    const teamDisplay = (homeTeam && homeTeam !== 'null' && homeTeam.trim() !== '') ? homeTeam : 'Unknown';

    let heading = name;
    let homeRow = "<br><b>Home to:</b> " + teamDisplay;
    let statusRow = "";

    if (!isActive) {
        heading += ' <span style="font-size:12px;background:#6c757d;color:#fff;padding:2px 6px;border-radius:3px;vertical-align:middle;">Former</span>';
        const yearsSuffix = (formerYears && formerYears.trim() !== '') ? ' (' + formerYears + ')' : '';
        homeRow = "<br><b>Formerly home to:</b> " + teamDisplay + yearsSuffix;
        if (historyReason && historyReason.trim() !== '') {
            statusRow = "<br><b>Status:</b> " + historyReason;
        }
    }

    const competitionRow = (isNational && !hasLeague)
        ? "<br><b>Type:</b> National Stadium"
        : "<br><b>League:</b> " + leagueName;

    return '<div id="content">' +
        '<div id="siteNotice"></div>' +
        '<h2 id="firstHeading" class="firstHeading">' + heading + '</h2>' +
        '<div id="bodyContent">' +
        "<br><b>City:</b> " + (city || 'N/A') +
        "<br><b>Capacity:</b> " + (capacity || 'N/A') +
        homeRow +
        statusRow +
        competitionRow +
        "</div>" +
        "</div>";
}

function applyFormerIconStyle(iconImage, isActive) {
    if (!isActive) {
        iconImage.style.border = "2px dashed #6c757d";
        iconImage.style.borderRadius = "50%";
        iconImage.style.padding = "2px";
        iconImage.style.backgroundColor = "rgba(255, 255, 255, 0.85)";
    }
}

function addMarker() {
    for (let i = 0; i < markerLat.length; i++) {
        const isActive = groundActiveArray[i] !== false;
        const formerYears = groundFormerYearsArray[i] || '';
        const historyReason = groundHistoryReasonArray[i] || '';
        const isNational = typeof groundNationalArray !== 'undefined' && groundNationalArray[i] === true;

        const iconImage = document.createElement('img');
        if (homeTeamImageArray[i] && homeTeamImageArray[i].trim() !== '' && homeTeamImageArray[i] !== 'null') {
            iconImage.src = homeTeamImageArray[i];
            iconImage.style.width = '40px';
            iconImage.style.height = '40px';
        } else {
            iconImage.src = icons.stadium.icon;
        }
        applyFormerIconStyle(iconImage, isActive);

        let allGrounds = new google.maps.marker.AdvancedMarkerElement({
            position: new google.maps.LatLng(markerLat[i], markerLong[i]),
            content: iconImage,
            map: map,
            title: isActive ? groundNameArray[i] : groundNameArray[i] + " (Former)",
        });

        allGrounds.leagueId = leagueIdArray[i];
        allGrounds.isActive = isActive;
        allGrounds.formerYears = formerYears;
        allGrounds.historyReason = historyReason;
        allGrounds.isNational = isNational;

        let infoWindow = new google.maps.InfoWindow({
            content: buildInfoWindowContent(
                groundNameArray[i],
                groundCityArray[i],
                groundCapacityArray[i],
                groundHomeToArray[i],
                leagueIdArray[i],
                isActive,
                formerYears,
                historyReason,
                isNational
            )
        });

        allGrounds.addListener("click", () => {
            if (infoWindow.getMap()) {
                infoWindow.close();
            } else {
                infoWindow.open({
                    anchor: allGrounds,
                    map,
                });
            }

            google.maps.event.addListener(map, "click", function(event) {
                infoWindow.close();
            });
        });

        markers.push(allGrounds);
    }
}

function createAllVisitedMarkers() {
    for (let i = 0; i < vMarkerLat.length; i++) {
        const isActive = vGroundActiveArray[i] !== false;
        const formerYears = vGroundFormerYearsArray[i] || '';
        const historyReason = vGroundHistoryReasonArray[i] || '';
        const isNational = typeof vGroundNationalArray !== 'undefined' && vGroundNationalArray[i] === true;

        const iconVisitedImage = document.createElement('img');
        if (vHomeTeamImageArray[i] && vHomeTeamImageArray[i].trim() !== '' && vHomeTeamImageArray[i] !== 'null') {
            iconVisitedImage.src = vHomeTeamImageArray[i];
            iconVisitedImage.style.width = '40px';
            iconVisitedImage.style.height = '40px';
        } else {
            iconVisitedImage.src = icons.visitedStadium.icon;
        }
        applyFormerIconStyle(iconVisitedImage, isActive);
        if (!isActive) {
            iconVisitedImage.style.filter = "sepia(55%)";
        }

        let visitedGrounds = new google.maps.marker.AdvancedMarkerElement({
            position: new google.maps.LatLng(vMarkerLat[i], vMarkerLong[i]),
            content: iconVisitedImage,
            title: isActive ? vGroundNameArray[i] : vGroundNameArray[i] + " (Former)",
        });

        visitedGrounds.leagueId = vLeagueIdArray[i];
        visitedGrounds.isActive = isActive;
        visitedGrounds.formerYears = formerYears;
        visitedGrounds.historyReason = historyReason;
        visitedGrounds.isNational = isNational;

        let infoWindow = new google.maps.InfoWindow({
            content: buildInfoWindowContent(
                vGroundNameArray[i],
                vGroundCityArray[i],
                vGroundCapacityArray[i],
                vGroundHomeToArray[i],
                vLeagueIdArray[i],
                isActive,
                formerYears,
                historyReason,
                isNational
            )
        });

        visitedGrounds.addListener("click", () => {
            if (infoWindow.getMap()) {
                infoWindow.close();
            } else {
                infoWindow.open({
                    anchor: visitedGrounds,
                    map,
                });
            }
            google.maps.event.addListener(map, "click", function (event) {
                infoWindow.close();
            });
        });
        allVisitedMarkers.push(visitedGrounds);
    }
}

function getCoordString(position) {
    let lat, lng;
    if (typeof position.lat === 'function') {
        lat = position.lat();
    } else {
        lat = position.lat;
    }
    if (typeof position.lng === 'function') {
        lng = position.lng();
    } else {
        lng = position.lng;
    }
    return `${lat.toFixed(5)},${lng.toFixed(5)}`;
}

function updateMap() {
    const leagueFilterDiv = document.getElementById("leagueFilterDiv");
    if (!leagueFilterDiv) return;

    if (isCleared) {
        removeAllMarkers();
        removeAllVisitedMarkers();
        return;
    }

    const leagueCheckboxes = leagueFilterDiv.querySelectorAll('input[type="checkbox"]:not([value="all"]):not([value="clear"])');
    const selectedLeagues = [];
    leagueCheckboxes.forEach(cb => {
        if (cb.checked) {
            selectedLeagues.push(cb.value);
        }
    });

    const allLeaguesCheckbox = leagueFilterDiv.querySelector('input[value="all"]');
    const allLeaguesSelected = allLeaguesCheckbox ? allLeaguesCheckbox.checked : false;

    function matchesLeagueFilter(marker) {
        if (marker.isNational && selectedLeagues.includes('national')) {
            return true;
        }
        if (selectedLeagues.includes(marker.leagueId)) {
            return true;
        }
        // Allow unlinked former grounds (leagueId 0) to appear when "All Leagues" is selected
        if (!marker.isActive && !marker.isNational && (!marker.leagueId || marker.leagueId === '0') && allLeaguesSelected) {
            return true;
        }
        return false;
    }

    removeAllMarkers();
    removeAllVisitedMarkers();

    if (activeButtonState === 'visited') {
        for (let i = 0; i < allVisitedMarkers.length; i++) {
            const marker = allVisitedMarkers[i];
            if (!marker.isActive && !showFormerGrounds) {
                continue;
            }
            if (matchesLeagueFilter(marker)) {
                marker.setMap(map);
            }
        }
    } else if (activeButtonState === 'combined') {
        const visitedCoords = new Set();
        for (let i = 0; i < allVisitedMarkers.length; i++) {
            if (matchesLeagueFilter(allVisitedMarkers[i])) {
                visitedCoords.add(getCoordString(allVisitedMarkers[i].position));
            }
        }

        for (let i = 0; i < markers.length; i++) {
            const marker = markers[i];
            if (!marker.isActive && !showFormerGrounds) {
                continue;
            }
            if (matchesLeagueFilter(marker)) {
                marker.setMap(map);
                const markerCoord = getCoordString(marker.position);
                const isVisited = visitedCoords.has(markerCoord);
                const iconImage = marker.content;

                if (isVisited) {
                    iconImage.style.filter = marker.isActive ? "" : "sepia(55%)";
                    iconImage.style.opacity = "1";
                } else {
                    iconImage.style.filter = "grayscale(100%)";
                    iconImage.style.opacity = marker.isActive ? "0.6" : "0.45";
                }
            }
        }
    } else { // 'all' state
        for (let i = 0; i < markers.length; i++) {
            const marker = markers[i];
            if (!marker.isActive && !showFormerGrounds) {
                continue;
            }
            if (matchesLeagueFilter(marker)) {
                marker.setMap(map);
                const iconImage = marker.content;
                iconImage.style.filter = marker.isActive ? "" : "sepia(55%)";
                iconImage.style.opacity = "1";
            }
        }
    }
}

function setMapOnAll(map) {
    for (let i = 0; i < markers.length; i++) {
        markers[i].setMap(map);
    }
}

function removeAllMarkers() {
    for (let i = 0; i < markers.length; i++) {
        markers[i].setMap(null);
    }
}

function removeAllVisitedMarkers() {
    for (let i = 0; i < allVisitedMarkers.length; i++) {
        allVisitedMarkers[i].setMap(null);
    }
}
