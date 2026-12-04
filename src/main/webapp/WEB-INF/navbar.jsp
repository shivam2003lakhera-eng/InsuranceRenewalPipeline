<%@page contentType="text/html" pageEncoding="UTF-8"%>
<style>
    .top-nav {
        background: #1e293b;
        color: #f8fafc;
        padding: 12px 24px;
        display: flex;
        justify-content: space-between;
        align-items: center;
        box-shadow: 0 4px 12px rgba(0, 0, 0, 0.15);
        margin: -30px -30px 25px -30px;
        border-bottom: 2px solid #3b82f6;
    }
    .nav-brand {
        display: flex;
        align-items: center;
        gap: 10px;
        font-weight: 700;
        font-size: 18px;
        color: #ffffff;
        text-decoration: none;
        letter-spacing: 0.3px;
    }
    .nav-brand span.shield {
        background: #2563eb;
        color: white;
        padding: 4px 8px;
        border-radius: 6px;
        font-size: 14px;
    }
    .nav-links {
        display: flex;
        align-items: center;
        gap: 14px;
        list-style: none;
        margin: 0;
        padding: 0;
    }
    .nav-links a {
        color: #cbd5e1;
        text-decoration: none;
        font-size: 13.5px;
        font-weight: 500;
        padding: 7px 12px;
        border-radius: 6px;
        transition: all 0.2s;
    }
    .nav-links a:hover, .nav-links a.active {
        color: #ffffff;
        background: rgba(255, 255, 255, 0.1);
    }
    .nav-links a.active {
        background: #2563eb;
        color: white;
    }
    .nav-user {
        display: flex;
        align-items: center;
        gap: 12px;
        font-size: 13px;
    }
    .user-pill {
        background: #334155;
        padding: 4px 10px;
        border-radius: 9999px;
        color: #93c5fd;
        font-weight: 600;
    }
    .logout-btn {
        background: #dc2626 !important;
        color: white !important;
        padding: 6px 12px !important;
        border-radius: 6px !important;
        font-weight: 600 !important;
        text-decoration: none;
    }
    .logout-btn:hover {
        background: #b91c1c !important;
    }
</style>

<div class="top-nav">
    <a href="DashboardServlet" class="nav-brand">
        <span class="shield">🛡️</span>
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
        <span class="user-pill">Admin: <%= (session.getAttribute("adminFullName") != null) ? session.getAttribute("adminFullName") : (session.getAttribute("adminUser") != null ? session.getAttribute("adminUser") : "Administrator") %></span>
        <a href="LogoutServlet" class="logout-btn">Logout</a>
    </div>
</div>
