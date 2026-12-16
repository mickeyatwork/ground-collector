<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="sec" uri="http://www.springframework.org/security/tags" %>

<nav class="navbar navbar-expand-md navbar-dark bg-dark" style="margin-bottom: 0; padding-bottom: 5px">
    <a class="navbar-brand" href="menu">Home</a>
    <a class="navbar-brand" href="newEntry">New Entry</a>
    <a class="navbar-brand" href="travelLog">Travel Log</a>
    <%--<a class="navbar-brand" href="groundChecklist">Ground Checklist</a>--%>
    <a class="navbar-brand" href="map">Map</a>
    <a class="navbar-brand" href="${pageContext.request.contextPath}/feedback">Feedback</a>
    <sec:authorize access="hasAnyAuthority('ADMIN', 'ROLE_ADMIN')">
        <style>
            .admin-dropdown {
                display: inline-block;
                position: relative;
            }
            .admin-dropdown .dropdown-menu {
                display: none;
                position: absolute;
                top: 100%;
                left: 0;
                margin-top: 0;
                z-index: 1000;
                min-width: 11rem;
            }
            .admin-dropdown.open .dropdown-menu {
                display: block;
            }
            @media (hover: hover) and (pointer: fine) {
                .admin-dropdown:hover .dropdown-menu {
                    display: block;
                }
            }
            @media (max-width: 767.98px) {
                .admin-dropdown .dropdown-item {
                    padding: 0.6rem 1rem;
                }
            }
        </style>
        <div class="dropdown admin-dropdown" id="adminDropdown">
            <a class="navbar-brand" href="#" id="adminDropdownToggle" role="button" aria-haspopup="true" aria-expanded="false" style="cursor: pointer;">ADMIN &#9662;</a>
            <div class="dropdown-menu" id="adminDropdownMenu" aria-labelledby="adminDropdownToggle">
                <a class="dropdown-item" href="${pageContext.request.contextPath}/admin/dashboard">Dashboard</a>
                <a class="dropdown-item" href="${pageContext.request.contextPath}/admin/users">User Management</a>
                <a class="dropdown-item" href="${pageContext.request.contextPath}/admin/stats">User Statistics</a>
                <a class="dropdown-item" href="${pageContext.request.contextPath}/admin/feedback">Feedback</a>
                <div class="dropdown-divider"></div>
                <a class="dropdown-item" href="${pageContext.request.contextPath}/admin">Other Functions</a>
            </div>
        </div>
        <script>
            (function () {
                var dropdown = document.getElementById('adminDropdown');
                var toggle = document.getElementById('adminDropdownToggle');
                var menu = document.getElementById('adminDropdownMenu');
                if (!dropdown || !toggle || !menu) return;

                toggle.addEventListener('click', function (e) {
                    e.preventDefault();
                    e.stopPropagation();
                    var isOpen = dropdown.classList.toggle('open');
                    toggle.setAttribute('aria-expanded', isOpen ? 'true' : 'false');
                    if (isOpen) {
                        menu.style.left = '0';
                        menu.style.right = 'auto';
                        var rect = menu.getBoundingClientRect();
                        if (rect.right > window.innerWidth) {
                            menu.style.left = 'auto';
                            menu.style.right = '0';
                        }
                    }
                });

                document.addEventListener('click', function (e) {
                    if (!dropdown.contains(e.target)) {
                        dropdown.classList.remove('open');
                        toggle.setAttribute('aria-expanded', 'false');
                    }
                });

                document.addEventListener('keydown', function (e) {
                    if (e.key === 'Escape') {
                        dropdown.classList.remove('open');
                        toggle.setAttribute('aria-expanded', 'false');
                    }
                });
            })();
        </script>
    </sec:authorize>
    <%--<a class="navbar-brand" href="entryTesting">Entry Testing</a>--%>
    <a class="navbar-brand" href="<c:out value='perform_logout'/>">Logout</a>
</nav>
