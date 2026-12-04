<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.util.List"%>
<%@page import="java.util.Map"%>

<%
    Boolean isReportingDbAvailable = (Boolean) request.getAttribute("isReportingDbAvailable");
    String reportingStatusNote = (String) request.getAttribute("reportingStatusNote");
    List<Map<String, Object>> monthlyCollections = (List<Map<String, Object>>) request.getAttribute("monthlyCollections");
    List<Map<String, Object>> expiringPolicies = (List<Map<String, Object>>) request.getAttribute("expiringPolicies");
    List<Map<String, Object>> expiredPolicies = (List<Map<String, Object>>) request.getAttribute("expiredPolicies");
    List<Map<String, Object>> missedPayments = (List<Map<String, Object>>) request.getAttribute("missedPayments");
    List<Map<String, Object>> dataQualityAudit = (List<Map<String, Object>>) request.getAttribute("dataQualityAudit");
    Map<String, Object> lastExec = (Map<String, Object>) request.getAttribute("lastPipelineExecution");
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Reports &amp; Analytics | Insurance Data Pipeline</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/app.css">
</head>
<body>

<jsp:include page="/WEB-INF/navbar.jsp" />

<main class="container reports-page">

    <header class="page-header">
        <h1>Analytical Reports &amp; Star Schema Intelligence</h1>
        <p>
            Live metrics populated from the Python ETL Pipeline into
            <code>insurance_reporting_db</code>
        </p>
    </header>

    <% if (reportingStatusNote != null) { %>
        <div class="notice-alert">
            <%= reportingStatusNote %>
        </div>
    <% } %>

    <!-- 1. LAST ETL PIPELINE EXECUTION -->

    <section class="pipeline-banner">

        <div class="pipeline-header">
            <h3>Last ETL Pipeline Execution</h3>

            <% if (lastExec != null && lastExec.get("status") != null) {
                String st = (String) lastExec.get("status");
                String badgeCls = "SUCCESS".equalsIgnoreCase(st)
                    ? "badge-success"
                    : ("COMPLETED_WITH_ISSUES".equalsIgnoreCase(st)
                        ? "badge-warning" : "badge-danger");
            %>
                <span class="badge <%= badgeCls %>"><%= st %></span>
            <% } else { %>
                <span class="badge badge-info">Awaiting First ETL Run</span>
            <% } %>
        </div>

        <div class="telemetry-row">

            <div class="telemetry-item">
                <div class="label">Execution ID</div>
                <div class="val" style="font-size: 12px; font-family: monospace;">
                    <%= (lastExec != null && lastExec.get("executionId") != null)
                        ? lastExec.get("executionId") : "N/A" %>
                </div>
            </div>

            <div class="telemetry-item">
                <div class="label">Start Time</div>
                <div class="val" style="font-size: 13px;">
                    <%= (lastExec != null && lastExec.get("startTime") != null)
                        ? lastExec.get("startTime") : "Pending" %>
                </div>
            </div>

            <div class="telemetry-item">
                <div class="label">Duration</div>
                <div class="val">
                    <%= (lastExec != null && lastExec.get("duration") != null)
                        ? lastExec.get("duration") + "s" : "-" %>
                </div>
            </div>

            <div class="telemetry-item">
                <div class="label">Extracted Records</div>
                <div class="val">
                    <%= (lastExec != null && lastExec.get("extractedClients") != null)
                        ? ((Integer)lastExec.get("extractedClients")
                            + (Integer)lastExec.get("extractedPolicies")
                            + (Integer)lastExec.get("extractedPayments")) : "0" %>
                </div>
            </div>

            <div class="telemetry-item">
                <div class="label">Accepted / Loaded</div>
                <div class="val">
                    <%= (lastExec != null && lastExec.get("loadedRecords") != null)
                        ? lastExec.get("loadedRecords") : "0" %>
                </div>
            </div>

            <div class="telemetry-item">
                <div class="label">Rejected Audit</div>
                <div class="val">
                    <%= (lastExec != null && lastExec.get("rejectedRecords") != null)
                        ? lastExec.get("rejectedRecords") : "0" %>
                </div>
            </div>

        </div>
    </section>

    <!-- 2. MONTHLY PREMIUM COLLECTIONS -->

    <section class="section-card">

        <div class="section-title">
            <span>Monthly Premium Collections Summary</span>
            <span class="count-badge">
                <%= (monthlyCollections != null) ? monthlyCollections.size() : 0 %> Months
            </span>
        </div>

        <div class="table-responsive">
            <table>
                <thead>
                    <tr>
                        <th>Year</th>
                        <th>Month</th>
                        <th>Net Premium Collected (INR)</th>
                        <th>Completed Payments</th>
                        <th>Void / Reversed Transactions</th>
                        <th>Voided / Reversed Amount (INR)</th>
                    </tr>
                </thead>

                <tbody>
                    <% if (monthlyCollections != null && !monthlyCollections.isEmpty()) {
                        for (Map<String, Object> mc : monthlyCollections) { %>

                        <tr>
                            <td><strong><%= mc.get("year") %></strong></td>
                            <td><%= mc.get("monthName") %></td>
                            <td>
                                <strong>INR <%= String.format("%,.2f", (Double)mc.get("collected")) %></strong>
                            </td>
                            <td><%= mc.get("paymentCount") %></td>
                            <td><%= mc.get("voidCount") %></td>
                            <td>INR <%= String.format("%,.2f", (Double)mc.get("voidAmount")) %></td>
                        </tr>

                    <%  }
                    } else { %>

                        <tr>
                            <td colspan="6" class="empty-state">
                                No monthly summary aggregated. Run the Python ETL pipeline to populate monthly collections.
                            </td>
                        </tr>

                    <% } %>
                </tbody>
            </table>
        </div>
    </section>

    <!-- 3. POLICIES EXPIRING WITHIN 30 DAYS -->

    <section class="section-card">

        <div class="section-title">
            <span>Upcoming Policy Expiries</span>
            <span class="count-badge">
                <%= (expiringPolicies != null) ? expiringPolicies.size() : 0 %> Policies
            </span>
        </div>

        <div class="table-responsive">
            <table>
                <thead>
                    <tr>
                        <th>Policy Number</th>
                        <th>Client Name</th>
                        <th>Mobile</th>
                        <th>Type</th>
                        <th>Expiry Date</th>
                        <th>Days Left</th>
                        <th>Premium</th>
                        <th>Status</th>
                        <th>Action</th>
                    </tr>
                </thead>

                <tbody>
                    <% if (expiringPolicies != null && !expiringPolicies.isEmpty()) {
                        for (Map<String, Object> p : expiringPolicies) {
                            int days = (Integer) p.get("daysToExpiry");
                            String urgencyBadge = days <= 7 ? "badge-danger" : "badge-warning";
                    %>

                        <tr>
                            <td><strong><%= p.get("policyNumber") %></strong></td>
                            <td><%= p.get("clientName") %></td>
                            <td><%= p.get("mobileNo") %></td>
                            <td><%= p.get("policyType") %></td>
                            <td><%= p.get("expiryDate") %></td>
                            <td>
                                <span class="badge <%= urgencyBadge %>">
                                    <%= days %> Days Left
                                </span>
                            </td>
                            <td>INR <%= String.format("%,.2f", (Double)p.get("premiumAmount")) %></td>
                            <td>
                                <span class="badge badge-success">
                                    <%= p.get("policyStatus") %>
                                </span>
                            </td>
                            <td>
                                <a href="PolicyServlet?search=<%= p.get("policyNumber") %>" class="table-link">
                                    View / Renew
                                </a>
                            </td>
                        </tr>

                    <%  }
                    } else { %>

                        <tr>
                            <td colspan="9" class="empty-state">
                                No policies expiring within the next 30 days.
                            </td>
                        </tr>

                    <% } %>
                </tbody>
            </table>
        </div>
    </section>

    <!-- 4. EXPIRED POLICIES -->

    <section class="section-card">

        <div class="section-title">
            <span>Expired / Lapsed Policies</span>
            <span class="count-badge">
                <%= (expiredPolicies != null) ? expiredPolicies.size() : 0 %> Policies
            </span>
        </div>

        <div class="table-responsive">
            <table>
                <thead>
                    <tr>
                        <th>Policy Number</th>
                        <th>Client Name</th>
                        <th>Mobile</th>
                        <th>Email</th>
                        <th>Type</th>
                        <th>Expiry Date</th>
                        <th>Premium</th>
                    </tr>
                </thead>

                <tbody>
                    <% if (expiredPolicies != null && !expiredPolicies.isEmpty()) {
                        for (Map<String, Object> p : expiredPolicies) { %>

                        <tr>
                            <td><strong><%= p.get("policyNumber") %></strong></td>
                            <td><%= p.get("clientName") %></td>
                            <td><%= p.get("mobileNo") %></td>
                            <td><%= p.get("email") %></td>
                            <td><%= p.get("policyType") %></td>
                            <td><%= p.get("expiryDate") %></td>
                            <td>INR <%= String.format("%,.2f", (Double)p.get("premiumAmount")) %></td>
                        </tr>

                    <%  }
                    } else { %>

                        <tr>
                            <td colspan="7" class="empty-state">
                                No expired policies detected.
                            </td>
                        </tr>

                    <% } %>
                </tbody>
            </table>
        </div>
    </section>

    <!-- 5. MISSED PAYMENTS & COMPLIANCE -->

    <section class="section-card">

        <div class="section-title">
            <span>Missed Payments &amp; Compliance Gaps</span>
            <span class="count-badge">
                <%= (missedPayments != null) ? missedPayments.size() : 0 %> At-Risk
            </span>
        </div>

        <div class="table-responsive">
            <table>
                <thead>
                    <tr>
                        <th>Policy Number</th>
                        <th>Client Name</th>
                        <th>Type</th>
                        <th>Missed Payments</th>
                        <th>Compliance Ratio</th>
                        <th>Risk Level</th>
                        <th>Risk Factors</th>
                    </tr>
                </thead>

                <tbody>
                    <% if (missedPayments != null && !missedPayments.isEmpty()) {
                        for (Map<String, Object> mp : missedPayments) {
                            String rLvl = (String) mp.get("riskLevel");
                            String badgeClass = "CRITICAL".equalsIgnoreCase(rLvl)
                                ? "badge-danger"
                                : ("HIGH".equalsIgnoreCase(rLvl) ? "badge-warning" : "badge-info");
                    %>

                        <tr>
                            <td><strong><%= mp.get("policyNumber") %></strong></td>
                            <td><%= mp.get("clientName") %></td>
                            <td><%= mp.get("policyType") %></td>
                            <td><strong><%= mp.get("missedCount") %> Missed</strong></td>
                            <td><%= mp.get("complianceRatio") %>%</td>
                            <td>
                                <span class="badge <%= badgeClass %>"><%= rLvl %></span>
                            </td>
                            <td style="max-width: 320px; white-space: normal;">
                                <%= mp.get("riskFactors") %>
                            </td>
                        </tr>

                    <%  }
                    } else { %>

                        <tr>
                            <td colspan="7" class="empty-state">
                                All active policies currently have 100% payment compliance.
                            </td>
                        </tr>

                    <% } %>
                </tbody>
            </table>
        </div>
    </section>

    <!-- 6. DATA QUALITY AUDIT RESULTS -->

    <section class="section-card">

        <div class="section-title">
            <span>ETL Data Quality Audit Trail</span>
            <span class="count-badge">
                <%= (dataQualityAudit != null) ? dataQualityAudit.size() : 0 %> Audits
            </span>
        </div>

        <div class="table-responsive">
            <table>
                <thead>
                    <tr>
                        <th>Category</th>
                        <th>Table</th>
                        <th>Record ID</th>
                        <th>Field</th>
                        <th>Status</th>
                        <th>Audit Diagnostic / Rejection Reason</th>
                        <th>Timestamp</th>
                    </tr>
                </thead>

                <tbody>
                    <% if (dataQualityAudit != null && !dataQualityAudit.isEmpty()) {
                        for (Map<String, Object> dqa : dataQualityAudit) {
                            String dStatus = (String) dqa.get("status");
                            String dBadge = "ACCEPTED".equalsIgnoreCase(dStatus)
                                ? "badge-success"
                                : ("REJECTED".equalsIgnoreCase(dStatus)
                                    ? "badge-danger" : "badge-warning");
                    %>

                        <tr>
                            <td><strong><%= dqa.get("category") %></strong></td>
                            <td><code><%= dqa.get("tableName") %></code></td>
                            <td><%= dqa.get("recordId") != null ? dqa.get("recordId") : "-" %></td>
                            <td><%= dqa.get("fieldName") != null ? dqa.get("fieldName") : "-" %></td>
                            <td>
                                <span class="badge <%= dBadge %>"><%= dStatus %></span>
                            </td>
                            <td style="max-width: 400px; white-space: normal;">
                                <%= dqa.get("reason") %>
                            </td>
                            <td><%= dqa.get("detectedAt") %></td>
                        </tr>

                    <%  }
                    } else { %>

                        <tr>
                            <td colspan="7" class="empty-state">
                                No data quality audit records logged yet. Run the Python ETL pipeline to trigger automated validation.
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
