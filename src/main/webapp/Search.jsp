<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.util.List"%>
<%@page import="com.mycompany.insurancerenewalpipeline.Policy"%>

<%
    List<Policy> policies = (List<Policy>) request.getAttribute("policies");
    String keyword = (String) request.getAttribute("keyword");
    String policyType = (String) request.getAttribute("policyType");
    String status = (String) request.getAttribute("status");
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Policy &amp; Client Search - Insurance System</title>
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
        .card {
            background: white;
            border-radius: 12px;
            padding: 24px;
            box-shadow: 0 2px 8px rgba(0,0,0,0.06);
            margin-bottom: 25px;
        }
        h2 { margin-top: 0; color: #0f172a; font-size: 20px; font-weight: 700; margin-bottom: 20px; }
        .search-grid {
            display: grid;
            grid-template-columns: 2fr 1fr 1fr auto;
            gap: 14px;
            align-items: end;
        }
        .form-group {
            display: flex;
            flex-direction: column;
        }
        label {
            font-size: 13px;
            font-weight: 600;
            color: #475569;
            margin-bottom: 6px;
        }
        input, select {
            padding: 10px 12px;
            border: 1.5px solid #cbd5e1;
            border-radius: 8px;
            font-size: 14px;
            width: 100%;
        }
        input:focus, select:focus {
            outline: none;
            border-color: #2563eb;
        }
        .btn-search {
            background: #2563eb;
            color: white;
            border: none;
            padding: 11px 24px;
            border-radius: 8px;
            font-weight: 600;
            cursor: pointer;
        }
        .btn-search:hover { background: #1d4ed8; }
        .table-responsive { overflow-x: auto; }
        table {
            width: 100%;
            border-collapse: collapse;
            font-size: 13.5px;
        }
        th {
            background: #f8fafc;
            color: #475569;
            text-align: left;
            padding: 12px;
            border-bottom: 2px solid #e2e8f0;
            white-space: nowrap;
        }
        td {
            padding: 12px;
            border-bottom: 1px solid #e2e8f0;
            white-space: nowrap;
        }
        tr:hover td { background: #f8fafc; }
        .badge {
            display: inline-block;
            padding: 3px 8px;
            border-radius: 9999px;
            font-size: 11.5px;
            font-weight: 700;
        }
        .badge-active { background: #dcfce7; color: #166534; }
        .badge-expired { background: #fee2e2; color: #991b1b; }
        .badge-renewed { background: #e0e7ff; color: #3730a3; }
        .badge-cancelled { background: #f1f5f9; color: #475569; }
        .badge-parent {
            background: #fef3c7;
            color: #92400e;
            padding: 2px 6px;
            border-radius: 4px;
            font-size: 11px;
            font-weight: 600;
        }
    </style>
</head>
<body>

<div class="container">
    <jsp:include page="/WEB-INF/navbar.jsp" />

    <div class="card">
        <h2>🔍 Multi-Criteria Policy &amp; Client Search</h2>

        <form action="SearchServlet" method="GET">
            <div class="search-grid">
                <div class="form-group">
                    <label>Keyword Search (Policy #, Client Name, Mobile)</label>
                    <input type="text" name="policy_number" placeholder="e.g. POL-LIFE, Rajesh, 9820..."
                           value="<%= (keyword != null) ? keyword : "" %>">
                </div>

                <div class="form-group">
                    <label>Policy Type</label>
                    <select name="policy_type">
                        <option value="ALL">All Types</option>
                        <option value="Life" <%= "Life".equalsIgnoreCase(policyType) ? "selected" : "" %>>Life</option>
                        <option value="Health" <%= "Health".equalsIgnoreCase(policyType) ? "selected" : "" %>>Health</option>
                        <option value="Term" <%= "Term".equalsIgnoreCase(policyType) ? "selected" : "" %>>Term</option>
                        <option value="Motor" <%= "Motor".equalsIgnoreCase(policyType) ? "selected" : "" %>>Motor</option>
                        <option value="Home" <%= "Home".equalsIgnoreCase(policyType) ? "selected" : "" %>>Home</option>
                    </select>
                </div>

                <div class="form-group">
                    <label>Status</label>
                    <select name="status">
                        <option value="ALL">All Statuses</option>
                        <option value="ACTIVE" <%= "ACTIVE".equalsIgnoreCase(status) ? "selected" : "" %>>Active</option>
                        <option value="RENEWED" <%= "RENEWED".equalsIgnoreCase(status) ? "selected" : "" %>>Renewed</option>
                        <option value="EXPIRED" <%= "EXPIRED".equalsIgnoreCase(status) ? "selected" : "" %>>Expired</option>
                        <option value="CANCELLED" <%= "CANCELLED".equalsIgnoreCase(status) ? "selected" : "" %>>Cancelled</option>
                    </select>
                </div>

                <button type="submit" class="btn-search">Search</button>
            </div>
        </form>
    </div>

    <!-- Search Results -->
    <div class="card">
        <h2>Search Results</h2>

        <div class="table-responsive">
            <table>
                <thead>
                    <tr>
                        <th>Policy Number</th>
                        <th>Client Name</th>
                        <th>Type</th>
                        <th>Premium</th>
                        <th>Frequency</th>
                        <th>Start Date</th>
                        <th>Expiry Date</th>
                        <th>Status</th>
                        <th>Lineage</th>
                        <th>Action</th>
                    </tr>
                </thead>
                <tbody>
                    <% if (policies != null && !policies.isEmpty()) {
                        for (Policy p : policies) {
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
                            <td><%= p.getPremiumFrequency() %></td>
                            <td><%= p.getStartDate() %></td>
                            <td><%= p.getExpiryDate() %></td>
                            <td><span class="badge <%= statusClass %>"><%= p.getPolicyStatus() %></span></td>
                            <td>
                                <% if (p.getParentPolicyId() != null && p.getParentPolicyId() > 0) { %>
                                    <span class="badge-parent">🔗 Parent #<%= p.getParentPolicyId() %></span>
                                <% } else { %>
                                    <span style="color:#94a3b8;">Original</span>
                                <% } %>
                            </td>
                            <td>
                                <a href="PolicyServlet?editId=<%= p.getPolicyId() %>" style="color: #2563eb; font-weight:600; text-decoration: none;">View / Edit &rarr;</a>
                            </td>
                        </tr>
                    <%  }
                    } else if (keyword != null || policyType != null || status != null) { %>
                        <tr>
                            <td colspan="10" style="text-align: center; color: #94a3b8; padding: 24px;">No matching policy records found. Try adjusting your search criteria.</td>
                        </tr>
                    <% } else { %>
                        <tr>
                            <td colspan="10" style="text-align: center; color: #94a3b8; padding: 24px;">Use the search box above to query policies by number, client, type, or status.</td>
                        </tr>
                    <% } %>
                </tbody>
            </table>
        </div>
    </div>
</div>

</body>
</html>