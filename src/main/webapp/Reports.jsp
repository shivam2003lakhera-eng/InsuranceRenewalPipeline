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
    <title>Star Schema Reports &amp; Analytics - Insurance Pipeline</title>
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

        .pipeline-banner {
            background: #ffffff;
            border: 1px solid #e2e8f0;
            border-left: 5px solid #2563eb;
            border-radius: 12px;
            padding: 20px 24px;
            margin-bottom: 25px;
            box-shadow: 0 2px 8px rgba(0,0,0,0.06);
        }
        .pipeline-header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 12px;
        }
        .pipeline-header h3 { margin: 0; font-size: 16px; color: #1e293b; }
        .telemetry-row {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(130px, 1fr));
            gap: 12px;
            font-size: 13px;
        }
        .telemetry-item {
            background: #f8fafc;
            padding: 10px;
            border-radius: 8px;
            border: 1px solid #e2e8f0;
        }
        .telemetry-item .label { color: #64748b; font-size: 11px; text-transform: uppercase; font-weight: 600; }
        .telemetry-item .val { font-size: 16px; font-weight: 700; color: #0f172a; margin-top: 2px; }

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
        .section-title span.count-badge {
            background: #e2e8f0;
            font-size: 12px;
            font-weight: 600;
            padding: 2px 8px;
            border-radius: 9999px;
            color: #475569;
        }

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
            white-space: nowrap;
        }
        tr:hover td { background: #f8fafc; }

        .badge {
            display: inline-block;
            padding: 3px 8px;
            border-radius: 9999px;
            font-size: 11px;
            font-weight: 700;
        }
        .badge-success { background: #dcfce7; color: #166534; }
        .badge-warning { background: #fef3c7; color: #92400e; }
        .badge-danger { background: #fee2e2; color: #991b1b; }
        .badge-info { background: #e0f2fe; color: #0369a1; }
        .badge-purple { background: #f3e8ff; color: #6b21a8; }

        .notice-alert {
            background: #eff6ff;
            border: 1px solid #bfdbfe;
            color: #1e40af;
            padding: 12px 16px;
            border-radius: 8px;
            font-size: 13.5px;
            margin-bottom: 20px;
        }
    </style>
</head>
<body>

<div class="container">
    <jsp:include page="/WEB-INF/navbar.jsp" />

    <div class="page-header">
        <h1>Analytical Reports &amp; Star Schema Intelligence</h1>
        <p>Live metrics populated from the Python ETL Pipeline into <code>insurance_reporting_db</code></p>
    </div>

    <% if (reportingStatusNote != null) { %>
        <div class="notice-alert">
            ℹ️ <%= reportingStatusNote %>
        </div>
    <% } %>

    <!-- 1. LAST ETL PIPELINE EXECUTION TELEMETRY -->
    <div class="pipeline-banner">
        <div class="pipeline-header">
            <h3>⚡ Last Successful ETL Pipeline Execution</h3>
            <% if (lastExec != null && lastExec.get("status") != null) {
                String st = (String) lastExec.get("status");
                String badgeCls = "SUCCESS".equalsIgnoreCase(st) ? "badge-success" : ("COMPLETED_WITH_ISSUES".equalsIgnoreCase(st) ? "badge-warning" : "badge-danger");
            %>
                <span class="badge <%= badgeCls %>"><%= st %></span>
            <% } else { %>
                <span class="badge badge-info">Awaiting 1st ETL Run</span>
            <% } %>
        </div>

        <div class="telemetry-row">
            <div class="telemetry-item">
                <div class="label">Execution ID</div>
                <div class="val" style="font-size: 12px; font-family: monospace;"><%= (lastExec != null && lastExec.get("executionId") != null) ? lastExec.get("executionId") : "N/A" %></div>
            </div>
            <div class="telemetry-item">
                <div class="label">Start Time</div>
                <div class="val" style="font-size: 13px;"><%= (lastExec != null && lastExec.get("startTime") != null) ? lastExec.get("startTime") : "Pending" %></div>
            </div>
            <div class="telemetry-item">
                <div class="label">Duration</div>
                <div class="val"><%= (lastExec != null && lastExec.get("duration") != null) ? lastExec.get("duration") + "s" : "-" %></div>
            </div>
            <div class="telemetry-item">
                <div class="label">Extracted Records</div>
                <div class="val">
                    <%= (lastExec != null && lastExec.get("extractedClients") != null) ?
                        ((Integer)lastExec.get("extractedClients") + (Integer)lastExec.get("extractedPolicies") + (Integer)lastExec.get("extractedPayments")) : "0" %>
                </div>
            </div>
            <div class="telemetry-item">
                <div class="label">Accepted / Loaded</div>
                <div class="val" style="color:#16a34a;"><%= (lastExec != null && lastExec.get("loadedRecords") != null) ? lastExec.get("loadedRecords") : "0" %></div>
            </div>
            <div class="telemetry-item">
                <div class="label">Rejected Audit</div>
                <div class="val" style="color:#dc2626;"><%= (lastExec != null && lastExec.get("rejectedRecords") != null) ? lastExec.get("rejectedRecords") : "0" %></div>
            </div>
        </div>
    </div>

    <!-- 2. MONTHLY PREMIUM COLLECTIONS -->
    <div class="section-card">
        <div class="section-title">
            <span>📈 Monthly Premium Collections Summary (fact_payment Aggregates)</span>
            <span class="count-badge"><%= (monthlyCollections != null) ? monthlyCollections.size() : 0 %> Months</span>
        </div>
        <div class="table-responsive">
            <table>
                <thead>
                    <tr>
                        <th>Year</th>
                        <th>Month</th>
                        <th>Net Premium Collected (₹)</th>
                        <th>Completed Payments</th>
                        <th>Void / Reversed Txns</th>
                        <th>Voided / Reversed Amount (₹)</th>
                    </tr>
                </thead>
                <tbody>
                    <% if (monthlyCollections != null && !monthlyCollections.isEmpty()) {
                        for (Map<String, Object> mc : monthlyCollections) { %>
                        <tr>
                            <td><strong><%= mc.get("year") %></strong></td>
                            <td><%= mc.get("monthName") %></td>
                            <td style="font-weight: 700; color: #166534;">&#8377; <%= String.format("%,.2f", (Double)mc.get("collected")) %></td>
                            <td><%= mc.get("paymentCount") %></td>
                            <td><%= mc.get("voidCount") %></td>
                            <td style="color: #991b1b;">&#8377; <%= String.format("%,.2f", (Double)mc.get("voidAmount")) %></td>
                        </tr>
                    <%  }
                    } else { %>
                        <tr><td colspan="6" style="text-align: center; color: #94a3b8; padding: 20px;">No monthly summary aggregated. Run the Python ETL pipeline to populate monthly collections.</td></tr>
                    <% } %>
                </tbody>
            </table>
        </div>
    </div>

    <!-- 3. POLICIES EXPIRING WITHIN 30 DAYS -->
    <div class="section-card">
        <div class="section-title">
            <span>⏳ Upcoming Policy Expiries (Expiring within 30 Days)</span>
            <span class="count-badge"><%= (expiringPolicies != null) ? expiringPolicies.size() : 0 %> Policies</span>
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
                            <td><span class="badge <%= urgencyBadge %>"><%= days %> Days Left</span></td>
                            <td>&#8377; <%= String.format("%,.2f", (Double)p.get("premiumAmount")) %></td>
                            <td><span class="badge badge-success"><%= p.get("policyStatus") %></span></td>
                            <td><a href="PolicyServlet?search=<%= p.get("policyNumber") %>" style="color: #2563eb; font-weight:600; text-decoration: none;">View / Renew &rarr;</a></td>
                        </tr>
                    <%  }
                    } else { %>
                        <tr><td colspan="9" style="text-align: center; color: #94a3b8; padding: 20px;">No policies expiring within the next 30 days.</td></tr>
                    <% } %>
                </tbody>
            </table>
        </div>
    </div>

    <!-- 4. EXPIRED POLICIES REPORT -->
    <div class="section-card">
        <div class="section-title">
            <span>⚠️ Expired / Lapsed Policies (Intervention Required)</span>
            <span class="count-badge"><%= (expiredPolicies != null) ? expiredPolicies.size() : 0 %> Policies</span>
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
                            <td style="color: #dc2626;"><%= p.get("expiryDate") %></td>
                            <td>&#8377; <%= String.format("%,.2f", (Double)p.get("premiumAmount")) %></td>
                        </tr>
                    <%  }
                    } else { %>
                        <tr><td colspan="7" style="text-align: center; color: #94a3b8; padding: 20px;">No expired policies detected.</td></tr>
                    <% } %>
                </tbody>
            </table>
        </div>
    </div>

    <!-- 5. MISSED PAYMENTS & COMPLIANCE -->
    <div class="section-card">
        <div class="section-title">
            <span>❌ Missed Payments &amp; Compliance Gaps</span>
            <span class="count-badge"><%= (missedPayments != null) ? missedPayments.size() : 0 %> At-Risk</span>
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
                            String badgeClass = "CRITICAL".equalsIgnoreCase(rLvl) ? "badge-danger" : ("HIGH".equalsIgnoreCase(rLvl) ? "badge-warning" : "badge-info");
                    %>
                        <tr>
                            <td><strong><%= mp.get("policyNumber") %></strong></td>
                            <td><%= mp.get("clientName") %></td>
                            <td><%= mp.get("policyType") %></td>
                            <td style="color: #dc2626; font-weight: 700;"><%= mp.get("missedCount") %> Missed</td>
                            <td><%= mp.get("complianceRatio") %>%</td>
                            <td><span class="badge <%= badgeClass %>"><%= rLvl %></span></td>
                            <td style="max-width: 320px; white-space: normal; font-size: 12px; color: #475569;"><%= mp.get("riskFactors") %></td>
                        </tr>
                    <%  }
                    } else { %>
                        <tr><td colspan="7" style="text-align: center; color: #94a3b8; padding: 20px;">All active policies currently have 100% payment compliance.</td></tr>
                    <% } %>
                </tbody>
            </table>
        </div>
    </div>

    <!-- 6. DATA QUALITY AUDIT RESULTS -->
    <div class="section-card">
        <div class="section-title">
            <span>🔍 ETL Data Quality Audit Trail (Accepted &amp; Rejected Records)</span>
            <span class="count-badge"><%= (dataQualityAudit != null) ? dataQualityAudit.size() : 0 %> Audits</span>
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
                            String dBadge = "ACCEPTED".equalsIgnoreCase(dStatus) ? "badge-success" : ("REJECTED".equalsIgnoreCase(dStatus) ? "badge-danger" : "badge-warning");
                    %>
                        <tr>
                            <td><strong><%= dqa.get("category") %></strong></td>
                            <td><code><%= dqa.get("tableName") %></code></td>
                            <td><%= dqa.get("recordId") != null ? dqa.get("recordId") : "-" %></td>
                            <td><%= dqa.get("fieldName") != null ? dqa.get("fieldName") : "-" %></td>
                            <td><span class="badge <%= dBadge %>"><%= dStatus %></span></td>
                            <td style="max-width: 400px; white-space: normal; font-size: 12px;"><%= dqa.get("reason") %></td>
                            <td style="font-size: 11px; color: #64748b;"><%= dqa.get("detectedAt") %></td>
                        </tr>
                    <%  }
                    } else { %>
                        <tr><td colspan="7" style="text-align: center; color: #94a3b8; padding: 20px;">No data quality audit records logged yet. Run the Python ETL pipeline to trigger automated validation.</td></tr>
                    <% } %>
                </tbody>
            </table>
        </div>
    </div>
</div>

</body>
</html>
