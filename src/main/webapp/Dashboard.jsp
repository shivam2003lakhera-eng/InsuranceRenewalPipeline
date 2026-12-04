<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.util.List"%>
<%@page import="com.mycompany.insurancerenewalpipeline.Policy"%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Operational Dashboard - Insurance Management System</title>
    <style>
        * {
            box-sizing: border-box;
        }
        body {
            font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, Arial, sans-serif;
            background: #f1f5f9;
            color: #1e293b;
            margin: 0;
            padding: 30px;
        }
        .container {
            max-width: 1200px;
            margin: auto;
        }
        .header-title {
            margin-bottom: 25px;
        }
        .header-title h1 {
            font-size: 26px;
            color: #0f172a;
            font-weight: 700;
        }
        .header-title p {
            font-size: 14px;
            color: #64748b;
            margin-top: 4px;
        }
        .metrics-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(260px, 1fr));
            gap: 20px;
            margin-bottom: 30px;
        }
        .metric-card {
            background: white;
            padding: 22px;
            border-radius: 12px;
            box-shadow: 0 2px 8px rgba(0,0,0,0.06);
            border-left: 4px solid #3b82f6;
            transition: transform 0.2s, box-shadow 0.2s;
        }
        .metric-card:hover {
            transform: translateY(-2px);
            box-shadow: 0 6px 14px rgba(0,0,0,0.1);
        }
        .metric-card.green { border-left-color: #10b981; }
        .metric-card.yellow { border-left-color: #f59e0b; }
        .metric-card.red { border-left-color: #ef4444; }
        .metric-card.purple { border-left-color: #8b5cf6; }

        .metric-label {
            font-size: 13px;
            font-weight: 600;
            text-transform: uppercase;
            letter-spacing: 0.5px;
            color: #64748b;
        }
        .metric-value {
            font-size: 32px;
            font-weight: 800;
            color: #0f172a;
            margin: 8px 0;
        }
        .metric-sub {
            font-size: 12px;
            color: #94a3b8;
        }
        .card-panel {
            background: white;
            border-radius: 12px;
            padding: 24px;
            box-shadow: 0 2px 8px rgba(0,0,0,0.06);
            margin-bottom: 30px;
        }
        .panel-header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 18px;
            border-bottom: 1px solid #e2e8f0;
            padding-bottom: 12px;
        }
        .panel-header h2 {
            font-size: 18px;
            font-weight: 700;
            color: #1e293b;
            margin: 0;
        }
        .action-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(200px, 1fr));
            gap: 16px;
        }
        .action-btn {
            display: block;
            background: #2563eb;
            color: white;
            text-align: center;
            padding: 16px;
            border-radius: 10px;
            text-decoration: none;
            font-weight: 600;
            font-size: 14px;
            transition: all 0.2s;
        }
        .action-btn:hover {
            background: #1d4ed8;
            transform: translateY(-2px);
        }
        .action-btn.green { background: #059669; }
        .action-btn.green:hover { background: #047857; }
        .action-btn.purple { background: #7c3aed; }
        .action-btn.purple:hover { background: #6d28d9; }
        .action-btn.amber { background: #d97706; }
        .action-btn.amber:hover { background: #b45309; }

        table {
            width: 100%;
            border-collapse: collapse;
            font-size: 14px;
        }
        th {
            background: #f8fafc;
            color: #475569;
            text-align: left;
            padding: 12px 14px;
            border-bottom: 2px solid #e2e8f0;
            font-weight: 600;
        }
        td {
            padding: 12px 14px;
            border-bottom: 1px solid #e2e8f0;
        }
        tr:hover td {
            background: #f8fafc;
        }
        .badge {
            display: inline-block;
            padding: 4px 10px;
            border-radius: 9999px;
            font-size: 12px;
            font-weight: 600;
        }
        .badge-active { background: #dcfce7; color: #166534; }
        .badge-expired { background: #fee2e2; color: #991b1b; }
        .badge-renewed { background: #e0e7ff; color: #3730a3; }
        .badge-cancelled { background: #f1f5f9; color: #475569; }
    </style>
</head>
<body>

<div class="container">
    <jsp:include page="/WEB-INF/navbar.jsp" />

    <div class="header-title">
        <h1>Operational Dashboard</h1>
        <p>Live transactional statistics &amp; pipeline management</p>
    </div>

    <!-- Live Database Metric Cards -->
    <div class="metrics-grid">
        <div class="metric-card">
            <div class="metric-label">Total Clients</div>
            <div class="metric-value">${totalClients}</div>
            <div class="metric-sub">${activeClients} Active &bull; ${inactiveClients} Inactive</div>
        </div>

        <div class="metric-card purple">
            <div class="metric-label">Total Policies</div>
            <div class="metric-value">${totalPolicies}</div>
            <div class="metric-sub">${activePolicies} Active &bull; ${renewedPolicies} Renewed &bull; ${expiredPolicies} Expired</div>
        </div>

        <div class="metric-card yellow">
            <div class="metric-label">Expiring in 30 Days</div>
            <div class="metric-value">${expiringPolicies}</div>
            <div class="metric-sub">${expiring7Days} Expiring within 7 days</div>
        </div>

        <div class="metric-card green">
            <div class="metric-label">Net Premium Collected</div>
            <div class="metric-value">&#8377; ${String.format("%,.2f", premiumCollected)}</div>
            <div class="metric-sub">${totalPayments} Total Txns (${voidReversedCount} Void/Reversed)</div>
        </div>
    </div>

    <!-- Quick Navigation Modules -->
    <div class="card-panel">
        <div class="panel-header">
            <h2>Management &amp; Analytical Modules</h2>
        </div>
        <div class="action-grid">
            <a href="ClientServlet" class="action-btn">
                👤 Client Management
            </a>
            <a href="PolicyServlet" class="action-btn green">
                📄 Policy Management
            </a>
            <a href="PaymentServlet" class="action-btn purple">
                💳 Payment Records
            </a>
            <a href="RenewalAnalyticsServlet" class="action-btn amber">
                ⚡ Renewal Risk Analytics
            </a>
            <a href="ReportServlet" class="action-btn">
                📊 Star Schema Reports
            </a>
            <a href="Search.jsp" class="action-btn green">
                🔍 Policy Search
            </a>
        </div>
    </div>

    <!-- Recent Policies Section -->
    <div class="card-panel">
        <div class="panel-header">
            <h2>Recent Policies</h2>
            <a href="PolicyServlet" style="font-size: 13px; color: #2563eb; text-decoration: none; font-weight: 600;">View All &rarr;</a>
        </div>
        <table>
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
                            if ("EXPIRED".equalsIgnoreCase(p.getPolicyStatus())) statusClass = "badge-expired";
                            else if ("RENEWED".equalsIgnoreCase(p.getPolicyStatus())) statusClass = "badge-renewed";
                            else if ("CANCELLED".equalsIgnoreCase(p.getPolicyStatus())) statusClass = "badge-cancelled";
                %>
                <tr>
                    <td><strong><%= p.getPolicyNumber() %></strong></td>
                    <td><%= p.getClientName() %></td>
                    <td><%= p.getPolicyType() %></td>
                    <td>&#8377; <%= String.format("%,.2f", p.getPremiumAmount()) %></td>
                    <td><%= p.getExpiryDate() %></td>
                    <td><span class="badge <%= statusClass %>"><%= p.getPolicyStatus() %></span></td>
                </tr>
                <%
                        }
                    } else {
                %>
                <tr>
                    <td colspan="6" style="text-align: center; color: #94a3b8; padding: 20px;">No policies found.</td>
                </tr>
                <% } %>
            </tbody>
        </table>
    </div>
</div>

</body>
</html>
