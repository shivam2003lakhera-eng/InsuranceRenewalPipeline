<%@page contentType="text/html" pageEncoding="UTF-8"%>

<link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/app.css">

<nav class="top-nav" aria-label="Main navigation">

    <a href="DashboardServlet" class="nav-brand">
        <span class="shield">IR</span>
        <span>Insurance Data Pipeline</span>
    </a>

    <ul class="nav-links">
        <li><a href="DashboardServlet">Dashboard</a></li>
        <li><a href="ClientServlet">Clients</a></li>
        <li><a href="PolicyServlet">Policies</a></li>
        <li><a href="PaymentServlet">Payments</a></li>
        <li><a href="RenewalAnalyticsServlet">Renewal Risk</a></li>
        <li><a href="ReportServlet">Reports &amp; Pipeline</a></li>
        <li><a href="Search.jsp">Search</a></li>
    </ul>

    <div class="nav-user">
        <span class="user-pill">
            Admin:
            <%= (session.getAttribute("adminFullName") != null)
                ? session.getAttribute("adminFullName")
                : (session.getAttribute("adminUser") != null
                    ? session.getAttribute("adminUser")
                    : "Administrator") %>
        </span>

        <a href="LogoutServlet" class="logout-btn">Logout</a>
    </div>

</nav>
