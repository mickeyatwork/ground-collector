<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="sec" uri="http://www.springframework.org/security/tags" %>

<nav class="gc-navbar" aria-label="Main navigation">
    <div class="gc-navbar-inner">
        <a class="gc-brand" href="${pageContext.request.contextPath}/menu">Ground Collector</a>

        <button type="button" class="gc-nav-toggle" id="gcNavToggle" aria-controls="gcNavCollapse" aria-expanded="false" aria-label="Toggle navigation">
            <svg id="gcNavIconOpen" width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" stroke-linecap="round">
                <line x1="3" y1="6" x2="21" y2="6"></line>
                <line x1="3" y1="12" x2="21" y2="12"></line>
                <line x1="3" y1="18" x2="21" y2="18"></line>
            </svg>
            <svg id="gcNavIconClose" width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" stroke-linecap="round" style="display: none;">
                <line x1="18" y1="6" x2="6" y2="18"></line>
                <line x1="6" y1="6" x2="18" y2="18"></line>
            </svg>
        </button>

        <div class="gc-nav-collapse" id="gcNavCollapse">
            <div class="gc-nav-links">
                <a class="gc-nav-link" data-nav-path="/menu" href="${pageContext.request.contextPath}/menu">Home</a>
                <a class="gc-nav-link" data-nav-path="/newEntry" href="${pageContext.request.contextPath}/newEntry">New Entry</a>
                <a class="gc-nav-link" data-nav-path="/travelLog" href="${pageContext.request.contextPath}/travelLog">Travel Log</a>
                <%--<a class="gc-nav-link" data-nav-path="/groundChecklist" href="${pageContext.request.contextPath}/groundChecklist">Ground Checklist</a>--%>
                <a class="gc-nav-link" data-nav-path="/map" href="${pageContext.request.contextPath}/map">Map</a>
                <a class="gc-nav-link" data-nav-path="/feedback" href="${pageContext.request.contextPath}/feedback">Feedback</a>
                <a class="gc-nav-link" data-nav-path="/preferences" href="${pageContext.request.contextPath}/preferences">Preferences</a>

                <sec:authorize access="hasAnyAuthority('ADMIN', 'ROLE_ADMIN')">
                    <div class="dropdown admin-dropdown" id="adminDropdown">
                        <a class="gc-nav-link" data-nav-path="/admin" href="#" id="adminDropdownToggle" role="button" aria-haspopup="true" aria-expanded="false">Admin &#9662;</a>
                        <div class="dropdown-menu" id="adminDropdownMenu" aria-labelledby="adminDropdownToggle">
                            <a class="dropdown-item" href="${pageContext.request.contextPath}/admin/dashboard">Dashboard</a>
                            <a class="dropdown-item" href="${pageContext.request.contextPath}/admin/users">User Management</a>
                            <a class="dropdown-item" href="${pageContext.request.contextPath}/admin/stats">User Statistics</a>
                            <a class="dropdown-item" href="${pageContext.request.contextPath}/admin/feedback">Feedback</a>
                            <div class="dropdown-divider"></div>
                            <a class="dropdown-item" href="${pageContext.request.contextPath}/admin">Other Functions</a>
                        </div>
                    </div>
                </sec:authorize>
            </div>

            <a class="gc-nav-logout" href="${pageContext.request.contextPath}/perform_logout">Logout</a>
        </div>
    </div>
</nav>

<script>
    (function () {
        // Mobile menu toggle
        var navToggle = document.getElementById('gcNavToggle');
        var navCollapse = document.getElementById('gcNavCollapse');
        var iconOpen = document.getElementById('gcNavIconOpen');
        var iconClose = document.getElementById('gcNavIconClose');

        function setMobileMenu(open) {
            if (!navToggle || !navCollapse) return;
            navCollapse.classList.toggle('open', open);
            navToggle.setAttribute('aria-expanded', open ? 'true' : 'false');
            if (iconOpen && iconClose) {
                iconOpen.style.display = open ? 'none' : 'block';
                iconClose.style.display = open ? 'block' : 'none';
            }
        }

        if (navToggle && navCollapse) {
            navToggle.addEventListener('click', function (e) {
                e.stopPropagation();
                setMobileMenu(!navCollapse.classList.contains('open'));
            });
        }

        // Highlight active nav link based on current URL path
        var currentPath = window.location.pathname || '';
        var navLinks = document.querySelectorAll('.gc-nav-link[data-nav-path]');
        for (var i = 0; i < navLinks.length; i++) {
            var target = navLinks[i].getAttribute('data-nav-path');
            if (target && (currentPath.endsWith(target) || currentPath.indexOf(target + '/') !== -1)) {
                navLinks[i].classList.add('active');
            }
        }

        // Admin dropdown toggle
        var dropdown = document.getElementById('adminDropdown');
        var toggle = document.getElementById('adminDropdownToggle');
        var menu = document.getElementById('adminDropdownMenu');
        if (dropdown && toggle && menu) {
            toggle.addEventListener('click', function (e) {
                e.preventDefault();
                e.stopPropagation();
                var isOpen = dropdown.classList.toggle('open');
                toggle.setAttribute('aria-expanded', isOpen ? 'true' : 'false');
                if (isOpen && window.innerWidth >= 768) {
                    menu.style.left = '0';
                    menu.style.right = 'auto';
                    var rect = menu.getBoundingClientRect();
                    if (rect.right > window.innerWidth) {
                        menu.style.left = 'auto';
                        menu.style.right = '0';
                    }
                }
            });
        }

        // Close menus on outside click or Escape
        document.addEventListener('click', function (e) {
            if (dropdown && !dropdown.contains(e.target)) {
                dropdown.classList.remove('open');
                if (toggle) toggle.setAttribute('aria-expanded', 'false');
            }
            if (navCollapse && navToggle && !navCollapse.contains(e.target) && !navToggle.contains(e.target)) {
                setMobileMenu(false);
            }
        });

        document.addEventListener('keydown', function (e) {
            if (e.key === 'Escape') {
                if (dropdown) {
                    dropdown.classList.remove('open');
                    if (toggle) toggle.setAttribute('aria-expanded', 'false');
                }
                setMobileMenu(false);
            }
        });
    })();
</script>
