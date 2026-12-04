<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.util.List"%>
<%@page import="com.mycompany.insurancerenewalpipeline.Policy"%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Operational Dashboard - Insurance Management System</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/app.css">
</head>
<body>

<jsp:include page="/WEB-INF/navbar.jsp" />

<main class="container">

    <header class="dashboard-header">
        <h1>Operational Dashboard</h1>
        <p>Live transactional statistics and pipeline management</p>
    </header>

    <!-- Live Database Metrics -->
    <section class="metrics-grid">

        <article class="metric-card">
            <div class="metric-label">Total Clients</div>
            <div class="metric-value">${totalClients}</div>
            <div class="metric-sub">
                ${activeClients} Active &bull; ${inactiveClients} Inactive
            </div>
        </article>

        <article class="metric-card purple">
            <div class="metric-label">Total Policies</div>
            <div class="metric-value">${totalPolicies}</div>
            <div class="metric-sub">
                ${activePolicies} Active &bull;
                ${renewedPolicies} Renewed &bull;
                ${expiredPolicies} Expired
            </div>
        </article>

        <article class="metric-card yellow">
            <div class="metric-label">Expiring in 30 Days</div>
            <div class="metric-value">${expiringPolicies}</div>
            <div class="metric-sub">
                ${expiring7Days} Expiring within 7 days
            </div>
        </article>

        <article class="metric-card green">
            <div class="metric-label">Net Premium Collected</div>
            <div class="metric-value">
                &#8377; ${String.format("%,.2f", premiumCollected)}
            </div>
            <div class="metric-sub">
                ${totalPayments} Total Transactions
                (${voidReversedCount} Void/Reversed)
            </div>
        </article>

    </section>

    <!-- Management Modules -->
    <section class="dashboard-panel">

        <div class="panel-header">
            <h2>Management &amp; Analytical Modules</h2>
        </div>

        <div class="action-grid">

            <a href="ClientServlet" class="action-btn">
                Client Management
            </a>

            <a href="PolicyServlet" class="action-btn green">
                Policy Management
            </a>

            <a href="PaymentServlet" class="action-btn purple">
                Payment Records
            </a>

            <a href="RenewalAnalyticsServlet" class="action-btn amber">
                Renewal Risk Analytics
            </a>

            <a href="ReportServlet" class="action-btn">
                Star Schema Reports
            </a>

            <a href="Search.jsp" class="action-btn green">
                Policy Search
            </a>

        </div>

    </section>

    <!-- Recent Policies -->
    <section class="dashboard-panel">

        <div class="panel-header">
            <h2>Recent Policies</h2>
            <a href="PolicyServlet" class="panel-link">View All &rarr;</a>
        </div>

        <div class="table-wrapper">
            <table class="dashboard-table">

                <thead>
                    <tr>
                        <th>Policy Number</th>
                        <th>Client Name</th>
                        <th>Type</th>
                        <th>Premium</th>
                        <th>Expiry Date</th>
                        <th>Status</th>
                    </tr>
                </thead>

                <tbody>
                    <%
                        List<Policy> recent = (List<Policy>) request.getAttribute("recentPolicies");

                        if (recent != null && !recent.isEmpty()) {
                            for (Policy p : recent) {
                                String statusClass = "badge-active";

                                if ("EXPIRED".equalsIgnoreCase(p.getPolicyStatus())) {
                                    statusClass = "badge-expired";
                                } else if ("RENEWED".equalsIgnoreCase(p.getPolicyStatus())) {
                                    statusClass = "badge-renewed";
                                } else if ("CANCELLED".equalsIgnoreCase(p.getPolicyStatus())) {
                                    statusClass = "badge-cancelled";
                                }
                    %>

                    <tr>
                        <td><strong><%= p.getPolicyNumber() %></strong></td>
                        <td><%= p.getClientName() %></td>
                        <td><%= p.getPolicyType() %></td>
                        <td>&#8377; <%= String.format("%,.2f", p.getPremiumAmount()) %></td>
                        <td><%= p.getExpiryDate() %></td>
                        <td>
                            <span class="badge <%= statusClass %>">
                                <%= p.getPolicyStatus() %>
                            </span>
                        </td>
                    </tr>

                    <%
                            }
                        } else {
                    %>

                    <tr>
                        <td colspan="6" class="empty-state">
                            No policies found.
                        </td>
                    </tr>

                    <% } %>
                </tbody>

            </table>
        </div>

    </section>

</main>

</body>
</html>
