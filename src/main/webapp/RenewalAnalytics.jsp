<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.util.List"%>
<%@page import="java.util.Map"%>

<%
    Boolean isReportingDbAvailable = (Boolean) request.getAttribute("isReportingDbAvailable");
    String statusMessage = (String) request.getAttribute("statusMessage");
    Integer expire7 = (Integer) request.getAttribute("expire7");
    Integer expire30 = (Integer) request.getAttribute("expire30");
    Integer expire60 = (Integer) request.getAttribute("expire60");
    Integer criticalRiskCount = (Integer) request.getAttribute("criticalRiskCount");
    Integer highRiskCount = (Integer) request.getAttribute("highRiskCount");
    Integer mediumRiskCount = (Integer) request.getAttribute("mediumRiskCount");
    Integer lowRiskCount = (Integer) request.getAttribute("lowRiskCount");
    String avgRiskScore = (String) request.getAttribute("avgRiskScore");
    List<Map<String, Object>> riskList = (List<Map<String, Object>>) request.getAttribute("riskList");

    if (expire7 == null) expire7 = 0;
    if (expire30 == null) expire30 = 0;
    if (expire60 == null) expire60 = 0;
    if (criticalRiskCount == null) criticalRiskCount = 0;
    if (highRiskCount == null) highRiskCount = 0;
    if (mediumRiskCount == null) mediumRiskCount = 0;
    if (lowRiskCount == null) lowRiskCount = 0;
    if (avgRiskScore == null) avgRiskScore = "0.0";
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Renewal Risk Analytics &amp; Churn Forecast - Insurance Pipeline</title>
    <style>
        * { box-sizing: border-box; }
        body {
            font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, Arial, sans-serif;
            background: #f1f5f9;
            color: #1e293b;
            margin: 0;
            padding: 30px;
        }
        .container { max-width: 1200px; margin: auto; }
        .page-header { margin-bottom: 25px; }
        .page-header h1 { font-size: 26px; color: #0f172a; margin: 0 0 6px 0; }
        .page-header p { font-size: 14px; color: #64748b; margin: 0; }

        .notice-banner {
            background: #eff6ff;
            border: 1px solid #bfdbfe;
            color: #1e40af;
            padding: 12px 16px;
            border-radius: 8px;
            font-size: 13.5px;
            margin-bottom: 24px;
        }

        .metric-cards {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(200px, 1fr));
            gap: 16px;
            margin-bottom: 25px;
        }
        .card {
            background: white;
            padding: 20px;
            border-radius: 12px;
            box-shadow: 0 2px 8px rgba(0,0,0,0.06);
            border-top: 4px solid #2563eb;
        }
        .card.red { border-top-color: #dc2626; }
        .card.amber { border-top-color: #d97706; }
        .card.blue { border-top-color: #2563eb; }
        .card.green { border-top-color: #16a34a; }
        .card.purple { border-top-color: #7c3aed; }

        .card-label {
            font-size: 12px;
            font-weight: 600;
            color: #64748b;
            text-transform: uppercase;
            letter-spacing: 0.5px;
        }
        .card-number {
            font-size: 32px;
            font-weight: 800;
            color: #0f172a;
            margin: 6px 0 2px 0;
        }
        .card-sub { font-size: 12px; color: #94a3b8; }

        .section-card {
            background: white;
            border-radius: 12px;
            padding: 24px;
            box-shadow: 0 2px 8px rgba(0,0,0,0.06);
            margin-bottom: 25px;
        }
        .section-title {
            font-size: 18px;
            font-weight: 700;
            color: #0f172a;
            border-left: 4px solid #2563eb;
            padding-left: 10px;
            margin-bottom: 16px;
            display: flex;
            align-items: center;
            justify-content: space-between;
        }

        .risk-bar {
            display: flex;
            height: 16px;
            border-radius: 8px;
            overflow: hidden;
            margin: 15px 0 25px 0;
            background: #e2e8f0;
        }
        .risk-segment { height: 100%; transition: width 0.3s; }
        .risk-critical { background: #ef4444; }
        .risk-high { background: #f59e0b; }
        .risk-medium { background: #3b82f6; }
        .risk-low { background: #10b981; }

        .legend {
            display: flex;
            gap: 20px;
            font-size: 12.5px;
            margin-bottom: 20px;
            flex-wrap: wrap;
        }
        .legend-item { display: flex; align-items: center; gap: 6px; }
        .legend-dot { width: 12px; height: 12px; border-radius: 3px; }

        .table-responsive { overflow-x: auto; }
        table {
            width: 100%;
            border-collapse: collapse;
            font-size: 13px;
        }
        th {
            background: #f8fafc;
            color: #475569;
            text-align: left;
            padding: 10px 12px;
            border-bottom: 2px solid #e2e8f0;
            font-weight: 600;
            white-space: nowrap;
        }
        td {
            padding: 10px 12px;
            border-bottom: 1px solid #e2e8f0;
        }
        tr:hover td { background: #f8fafc; }

        .badge {
            display: inline-block;
            padding: 3px 8px;
            border-radius: 9999px;
            font-size: 11px;
            font-weight: 700;
        }
        .badge-critical { background: #fee2e2; color: #991b1b; }
        .badge-high { background: #ffedd5; color: #9a3412; }
        .badge-medium { background: #e0f2fe; color: #0369a1; }
        .badge-low { background: #dcfce7; color: #166534; }
    </style>
</head>
<body>

<div class="container">
    <jsp:include page="/WEB-INF/navbar.jsp" />

    <div class="page-header">
        <h1>Renewal Risk Analytics &amp; Churn Forecasting</h1>
        <p>Statistical risk modeling generated by Python ETL from payment habits, policy duration, and claims</p>
    </div>

    <% if (statusMessage != null) { %>
        <div class="notice-banner">
            ℹ️ <%= statusMessage %>
        </div>
    <% } %>

    <!-- Metric Score Cards -->
    <div class="metric-cards">
        <div class="card red">
            <div class="card-label">Critical Risk</div>
            <div class="card-number"><%= criticalRiskCount %></div>
            <div class="card-sub">Immediate lapse risk</div>
        </div>
        <div class="card amber">
            <div class="card-label">High Risk</div>
            <div class="card-number"><%= highRiskCount %></div>
            <div class="card-sub">Follow-up needed</div>
        </div>
        <div class="card blue">
            <div class="card-label">Medium Risk</div>
            <div class="card-number"><%= mediumRiskCount %></div>
            <div class="card-sub">Moderate compliance</div>
        </div>
        <div class="card green">
            <div class="card-label">Low Risk</div>
            <div class="card-number"><%= lowRiskCount %></div>
            <div class="card-sub">High renewal retention</div>
        </div>
        <div class="card purple">
            <div class="card-label">Avg Risk Score</div>
            <div class="card-number"><%= avgRiskScore %> / 100</div>
            <div class="card-sub">Portfolio vulnerability</div>
        </div>
        <div class="card">
            <div class="card-label">Expiring in 7 Days</div>
            <div class="card-number" style="color: #ea580c;"><%= expire7 %></div>
            <div class="card-sub"><%= expire30 %> in 30 days &bull; <%= expire60 %> in 60 days</div>
        </div>
    </div>

    <!-- Visual Distribution Bar -->
    <div class="section-card">
        <div class="section-title">
            <span>📊 Portfolio Renewal Risk Distribution</span>
        </div>
        <%
            int totalRisked = criticalRiskCount + highRiskCount + mediumRiskCount + lowRiskCount;
            double pCrit = totalRisked > 0 ? (criticalRiskCount * 100.0 / totalRisked) : 25;
            double pHigh = totalRisked > 0 ? (highRiskCount * 100.0 / totalRisked) : 25;
            double pMed = totalRisked > 0 ? (mediumRiskCount * 100.0 / totalRisked) : 25;
            double pLow = totalRisked > 0 ? (lowRiskCount * 100.0 / totalRisked) : 25;
        %>
        <div class="risk-bar">
            <div class="risk-segment risk-critical" style="width: <%= pCrit %>%;"></div>
            <div class="risk-segment risk-high" style="width: <%= pHigh %>%;"></div>
            <div class="risk-segment risk-medium" style="width: <%= pMed %>%;"></div>
            <div class="risk-segment risk-low" style="width: <%= pLow %>%;"></div>
        </div>

        <div class="legend">
            <div class="legend-item"><div class="legend-dot risk-critical"></div> Critical Risk (<%= String.format("%.1f", pCrit) %>%)</div>
            <div class="legend-item"><div class="legend-dot risk-high"></div> High Risk (<%= String.format("%.1f", pHigh) %>%)</div>
            <div class="legend-item"><div class="legend-dot risk-medium"></div> Medium Risk (<%= String.format("%.1f", pMed) %>%)</div>
            <div class="legend-item"><div class="legend-dot risk-low"></div> Low Risk (<%= String.format("%.1f", pLow) %>%)</div>
        </div>
    </div>

    <!-- Detailed Risk Profiles Table -->
    <div class="section-card">
        <div class="section-title">
            <span>🎯 Actionable Renewal Risk Profiles (renewal_risk_analysis)</span>
            <span style="font-size: 13px; font-weight: 500; color: #64748b;">Sorted by risk urgency</span>
        </div>

        <div class="table-responsive">
            <table>
                <thead>
                    <tr>
                        <th>Policy Number</th>
                        <th>Client</th>
                        <th>Type</th>
                        <th>Expiry Date</th>
                        <th>Days Left</th>
                        <th>Compliance %</th>
                        <th>Missed Payments</th>
                        <th>Risk Score</th>
                        <th>Risk Level</th>
                        <th>Identified Risk Factors</th>
                        <th>Recommended Retention Action</th>
                    </tr>
                </thead>
                <tbody>
                    <% if (riskList != null && !riskList.isEmpty()) {
                        for (Map<String, Object> r : riskList) {
                            String lvl = (String) r.get("riskLevel");
                            String badgeClass = "badge-low";
                            if ("CRITICAL".equalsIgnoreCase(lvl)) badgeClass = "badge-critical";
                            else if ("HIGH".equalsIgnoreCase(lvl)) badgeClass = "badge-high";
                            else if ("MEDIUM".equalsIgnoreCase(lvl)) badgeClass = "badge-medium";
                    %>
                        <tr>
                            <td><strong><%= r.get("policyNumber") %></strong></td>
                            <td><%= r.get("clientName") %></td>
                            <td><%= r.get("policyType") %></td>
                            <td><%= r.get("expiryDate") %></td>
                            <td><strong><%= r.get("daysUntilExpiry") %>d</strong></td>
                            <td><%= r.get("complianceRatio") %>%</td>
                            <td><%= r.get("missedCount") %></td>
                            <td><strong><%= r.get("riskScore") %></strong></td>
                            <td><span class="badge <%= badgeClass %>"><%= lvl %></span></td>
                            <td style="max-width: 250px; font-size: 12px; color: #475569;"><%= r.get("riskFactors") != null ? r.get("riskFactors") : "Standard policy" %></td>
                            <td style="max-width: 280px; font-size: 12px; font-weight: 600; color: #1e3a8a;"><%= r.get("recommendedAction") != null ? r.get("recommendedAction") : "Monitor regular renewals" %></td>
                        </tr>
                    <%  }
                    } else { %>
                        <tr>
                            <td colspan="11" style="text-align: center; color: #94a3b8; padding: 24px;">
                                No renewal risk profiles calculated yet. Execute the Python ETL pipeline (<code>python run_pipeline.py</code>) to run the automated risk model.
                            </td>
                        </tr>
                    <% } %>
                </tbody>
            </table>
        </div>
    </div>
</div>

</body>
</html>