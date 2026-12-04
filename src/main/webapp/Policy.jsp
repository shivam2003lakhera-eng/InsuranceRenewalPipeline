<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.util.List"%>
<%@page import="java.time.LocalDate"%>
<%@page import="com.mycompany.insurancerenewalpipeline.Client"%>
<%@page import="com.mycompany.insurancerenewalpipeline.Policy"%>

<%
    Policy editPolicy = (Policy) request.getAttribute("editPolicy");
    Policy renewPolicy = (Policy) request.getAttribute("renewPolicy");
    List<Client> clients = (List<Client>) request.getAttribute("clients");
    List<Policy> policies = (List<Policy>) request.getAttribute("policies");
    String msg = (String) request.getAttribute("msg");
    String error = (String) request.getAttribute("error");
    String searchKeyword = (String) request.getAttribute("searchKeyword");
    String statusFilter = (String) request.getAttribute("statusFilter");
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Policy Management &amp; Renewal - Insurance System</title>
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
        .form-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(240px, 1fr));
            gap: 16px;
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
        }
        input:focus, select:focus {
            outline: none;
            border-color: #2563eb;
        }
        .btn-submit {
            background: #2563eb;
            color: white;
            border: none;
            padding: 12px 20px;
            border-radius: 8px;
            font-size: 14px;
            font-weight: 600;
            cursor: pointer;
            margin-top: 20px;
        }
        .btn-submit:hover { background: #1d4ed8; }
        .btn-renew {
            background: #059669;
        }
        .btn-renew:hover { background: #047857; }
        .btn-cancel {
            background: #64748b;
            color: white;
            text-decoration: none;
            padding: 12px 20px;
            border-radius: 8px;
            font-size: 14px;
            font-weight: 600;
            margin-left: 10px;
            display: inline-block;
        }
        .alert {
            padding: 12px 16px;
            border-radius: 8px;
            margin-bottom: 20px;
            font-size: 14px;
            font-weight: 500;
        }
        .alert-success { background: #dcfce7; color: #166534; border: 1px solid #bbf7d0; }
        .alert-error { background: #fee2e2; color: #991b1b; border: 1px solid #fecaca; }

        .search-bar {
            display: flex;
            gap: 12px;
            margin-bottom: 18px;
            align-items: center;
        }
        .search-bar input { flex: 1; }
        .search-bar select { width: 160px; }
        .search-bar button {
            background: #0284c7;
            color: white;
            border: none;
            padding: 10px 18px;
            border-radius: 8px;
            font-weight: 600;
            cursor: pointer;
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
            padding: 12px 10px;
            border-bottom: 2px solid #e2e8f0;
            white-space: nowrap;
        }
        td {
            padding: 12px 10px;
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
        .action-link {
            padding: 4px 8px;
            border-radius: 6px;
            text-decoration: none;
            font-size: 11.5px;
            font-weight: 600;
            margin-right: 4px;
            display: inline-block;
        }
        .btn-edit { background: #e0f2fe; color: #0369a1; }
        .btn-action-renew { background: #d1fae5; color: #065f46; }
        .btn-action-cancel { background: #fee2e2; color: #991b1b; }
        .renewal-banner {
            background: #ecfdf5;
            border: 1px solid #a7f3d0;
            color: #065f46;
            padding: 14px;
            border-radius: 8px;
            margin-bottom: 20px;
            font-size: 13.5px;
        }
    </style>
</head>
<body>

<div class="container">
    <jsp:include page="/WEB-INF/navbar.jsp" />

    <% if (msg != null) { %>
        <div class="alert alert-success">
            <% if ("inserted".equals(msg)) { %>New policy created successfully!
            <% } else if ("updated".equals(msg)) { %>Policy details updated successfully!
            <% } else if ("renewed".equals(msg)) { %>Policy renewed successfully! The new policy record is linked via parent_policy_id and previous policy marked RENEWED.
            <% } else if ("cancelled".equals(msg)) { %>Policy cancelled successfully.
            <% } else { %><%= msg %><% } %>
        </div>
    <% } %>

    <% if (error != null) { %>
        <div class="alert alert-error">
            Error: <%= error %>
        </div>
    <% } %>

    <!-- RENEWAL FORM (If renewId selected) -->
    <% if (renewPolicy != null) {
        String suggestedNewNumber = renewPolicy.getPolicyNumber();
        if (suggestedNewNumber.contains("-R")) {
            int rIdx = suggestedNewNumber.lastIndexOf("-R");
            try {
                int cycle = Integer.parseInt(suggestedNewNumber.substring(rIdx + 2));
                suggestedNewNumber = suggestedNewNumber.substring(0, rIdx + 2) + (cycle + 1);
            } catch (Exception e) {
                suggestedNewNumber = suggestedNewNumber + "-R1";
            }
        } else {
            suggestedNewNumber = suggestedNewNumber + "-R1";
        }

        String nextStartDate = renewPolicy.getExpiryDate();
        String nextExpiryDate = "";
        try {
            LocalDate exp = LocalDate.parse(nextStartDate);
            nextExpiryDate = exp.plusYears(1).toString();
        } catch (Exception e) {
            nextExpiryDate = nextStartDate;
        }
    %>
    <div class="card" style="border: 2px solid #059669;">
        <div class="renewal-banner">
            <strong>🔄 Policy Renewal Flow</strong>: You are creating a renewed policy linked to Parent Policy <strong>#<%= renewPolicy.getPolicyNumber() %> (ID: <%= renewPolicy.getPolicyId() %>)</strong>.
            This operation is executed as an atomic database transaction.
        </div>
        <h2>Renew Policy for <%= renewPolicy.getClientName() %></h2>

        <form action="PolicyServlet" method="POST">
            <input type="hidden" name="action" value="renew">
            <input type="hidden" name="old_policy_id" value="<%= renewPolicy.getPolicyId() %>">

            <div class="form-grid">
                <div class="form-group">
                    <label>Client</label>
                    <input type="text" value="<%= renewPolicy.getClientName() %>" readonly style="background:#f1f5f9;">
                </div>

                <div class="form-group">
                    <label>Policy Type</label>
                    <input type="text" value="<%= renewPolicy.getPolicyType() %>" readonly style="background:#f1f5f9;">
                </div>

                <div class="form-group">
                    <label>New Renewed Policy Number *</label>
                    <input type="text" name="new_policy_number" value="<%= suggestedNewNumber %>" required>
                </div>

                <div class="form-group">
                    <label>Renewal Premium Amount (₹) *</label>
                    <input type="number" step="0.01" min="1" name="new_premium" value="<%= renewPolicy.getPremiumAmount() %>" required>
                </div>

                <div class="form-group">
                    <label>Payment Frequency *</label>
                    <select name="new_frequency" required>
                        <option value="Monthly" <%= "Monthly".equals(renewPolicy.getPremiumFrequency()) ? "selected" : "" %>>Monthly</option>
                        <option value="Quarterly" <%= "Quarterly".equals(renewPolicy.getPremiumFrequency()) ? "selected" : "" %>>Quarterly</option>
                        <option value="Semi-Annual" <%= "Semi-Annual".equals(renewPolicy.getPremiumFrequency()) ? "selected" : "" %>>Semi-Annual</option>
                        <option value="Annual" <%= "Annual".equals(renewPolicy.getPremiumFrequency()) ? "selected" : "" %>>Annual</option>
                    </select>
                </div>

                <div class="form-group">
                    <label>Renewal Effective Start Date *</label>
                    <input type="date" name="new_start_date" value="<%= nextStartDate %>" required>
                </div>

                <div class="form-group">
                    <label>New Expiry Date *</label>
                    <input type="date" name="new_expiry_date" value="<%= nextExpiryDate %>" required>
                </div>
            </div>

            <button type="submit" class="btn-submit btn-renew">Complete Policy Renewal Transaction</button>
            <a href="PolicyServlet" class="btn-cancel">Cancel</a>
        </form>
    </div>
    <% } %>

    <!-- ADD / EDIT POLICY FORM -->
    <% if (renewPolicy == null) { %>
    <div class="card">
        <h2><%= (editPolicy != null) ? "Edit Policy (" + editPolicy.getPolicyNumber() + ")" : "Add New Policy" %></h2>

        <form action="PolicyServlet" method="POST">
            <% if (editPolicy != null) { %>
                <input type="hidden" name="update" value="true">
                <input type="hidden" name="policy_id" value="<%= editPolicy.getPolicyId() %>">
            <% } %>

            <div class="form-grid">
                <div class="form-group">
                    <label>Insured Client *</label>
                    <% if (editPolicy != null) { %>
                        <input type="text" value="<%= editPolicy.getClientName() %>" readonly style="background:#f1f5f9;">
                    <% } else { %>
                        <select name="client_id" required>
                            <option value="">-- Select Active Client --</option>
                            <% if (clients != null) {
                                for (Client c : clients) { %>
                                    <option value="<%= c.getClientId() %>"><%= c.getClientName() %> (ID: <%= c.getClientId() %>)</option>
                            <%  }
                               } %>
                        </select>
                    <% } %>
                </div>

                <div class="form-group">
                    <label>Policy Number *</label>
                    <input type="text" name="policy_number"
                           value="<%= editPolicy != null ? editPolicy.getPolicyNumber() : "" %>"
                           <%= editPolicy != null ? "readonly style='background:#f1f5f9;'" : "" %>
                           placeholder="e.g. POL-LIFE-2026-101" required>
                </div>

                <div class="form-group">
                    <label>Policy Type *</label>
                    <% if (editPolicy != null) { %>
                        <input type="text" value="<%= editPolicy.getPolicyType() %>" readonly style="background:#f1f5f9;">
                    <% } else { %>
                        <select name="policy_type" required>
                            <option value="Life">Life Insurance</option>
                            <option value="Health">Health Insurance</option>
                            <option value="Term">Term Insurance</option>
                            <option value="Motor">Motor Insurance</option>
                            <option value="Home">Home Insurance</option>
                        </select>
                    <% } %>
                </div>

                <div class="form-group">
                    <label>Premium Amount (₹) *</label>
                    <input type="number" step="0.01" min="1" name="premium_amount"
                           value="<%= editPolicy != null ? editPolicy.getPremiumAmount() : "" %>"
                           placeholder="12000.00" required>
                </div>

                <div class="form-group">
                    <label>Premium Frequency *</label>
                    <select name="premium_frequency" required>
                        <option value="Annual" <%= (editPolicy != null && "Annual".equals(editPolicy.getPremiumFrequency())) ? "selected" : "" %>>Annual</option>
                        <option value="Semi-Annual" <%= (editPolicy != null && "Semi-Annual".equals(editPolicy.getPremiumFrequency())) ? "selected" : "" %>>Semi-Annual</option>
                        <option value="Quarterly" <%= (editPolicy != null && "Quarterly".equals(editPolicy.getPremiumFrequency())) ? "selected" : "" %>>Quarterly</option>
                        <option value="Monthly" <%= (editPolicy != null && "Monthly".equals(editPolicy.getPremiumFrequency())) ? "selected" : "" %>>Monthly</option>
                    </select>
                </div>

                <div class="form-group">
                    <label>Policy Start Date *</label>
                    <input type="date" name="start_date"
                           value="<%= editPolicy != null ? editPolicy.getStartDate() : "" %>"
                           <%= editPolicy != null ? "readonly style='background:#f1f5f9;'" : "" %> required>
                </div>

                <div class="form-group">
                    <label>Policy Expiry Date *</label>
                    <input type="date" name="expiry_date"
                           value="<%= editPolicy != null ? editPolicy.getExpiryDate() : "" %>" required>
                </div>

                <div class="form-group">
                    <label>Policy Status *</label>
                    <select name="policy_status" required>
                        <option value="ACTIVE" <%= (editPolicy != null && "ACTIVE".equalsIgnoreCase(editPolicy.getPolicyStatus())) ? "selected" : "" %>>ACTIVE</option>
                        <option value="PENDING_RENEWAL" <%= (editPolicy != null && "PENDING_RENEWAL".equalsIgnoreCase(editPolicy.getPolicyStatus())) ? "selected" : "" %>>PENDING_RENEWAL</option>
                        <option value="EXPIRED" <%= (editPolicy != null && "EXPIRED".equalsIgnoreCase(editPolicy.getPolicyStatus())) ? "selected" : "" %>>EXPIRED</option>
                        <option value="RENEWED" <%= (editPolicy != null && "RENEWED".equalsIgnoreCase(editPolicy.getPolicyStatus())) ? "selected" : "" %>>RENEWED</option>
                        <option value="CANCELLED" <%= (editPolicy != null && "CANCELLED".equalsIgnoreCase(editPolicy.getPolicyStatus())) ? "selected" : "" %>>CANCELLED</option>
                    </select>
                </div>
            </div>

            <button type="submit" class="btn-submit">
                <%= (editPolicy != null) ? "Save Policy Updates" : "Issue Policy" %>
            </button>
            <% if (editPolicy != null) { %>
                <a href="PolicyServlet" class="btn-cancel">Cancel Edit</a>
            <% } %>
        </form>
    </div>
    <% } %>

    <!-- POLICY REPOSITORY LIST -->
    <div class="card">
        <h2>Policy Directory &amp; Renewal Lineage</h2>

        <form action="PolicyServlet" method="GET" class="search-bar">
            <input type="text" name="search" placeholder="Search by policy number, client, or type..."
                   value="<%= (searchKeyword != null) ? searchKeyword : "" %>">
            <select name="status">
                <option value="ALL" <%= ("ALL".equalsIgnoreCase(statusFilter) || statusFilter == null) ? "selected" : "" %>>All Statuses</option>
                <option value="ACTIVE" <%= ("ACTIVE".equalsIgnoreCase(statusFilter)) ? "selected" : "" %>>Active</option>
                <option value="RENEWED" <%= ("RENEWED".equalsIgnoreCase(statusFilter)) ? "selected" : "" %>>Renewed</option>
                <option value="EXPIRED" <%= ("EXPIRED".equalsIgnoreCase(statusFilter)) ? "selected" : "" %>>Expired</option>
                <option value="PENDING_RENEWAL" <%= ("PENDING_RENEWAL".equalsIgnoreCase(statusFilter)) ? "selected" : "" %>>Pending Renewal</option>
                <option value="CANCELLED" <%= ("CANCELLED".equalsIgnoreCase(statusFilter)) ? "selected" : "" %>>Cancelled</option>
            </select>
            <button type="submit">Filter</button>
            <% if (searchKeyword != null || statusFilter != null) { %>
                <a href="PolicyServlet" class="btn-cancel" style="padding: 10px 14px; margin: 0;">Reset</a>
            <% } %>
        </form>

        <div class="table-responsive">
            <table>
                <thead>
                    <tr>
                        <th>ID</th>
                        <th>Policy Number</th>
                        <th>Client</th>
                        <th>Type</th>
                        <th>Premium</th>
                        <th>Frequency</th>
                        <th>Start Date</th>
                        <th>Expiry Date</th>
                        <th>Status</th>
                        <th>Parent Policy</th>
                        <th>Actions</th>
                    </tr>
                </thead>
                <tbody>
                    <%
                        if (policies != null && !policies.isEmpty()) {
                            for (Policy p : policies) {
                                String statusClass = "badge-active";
                                if ("EXPIRED".equalsIgnoreCase(p.getPolicyStatus())) statusClass = "badge-expired";
                                else if ("RENEWED".equalsIgnoreCase(p.getPolicyStatus())) statusClass = "badge-renewed";
                                else if ("CANCELLED".equalsIgnoreCase(p.getPolicyStatus())) statusClass = "badge-cancelled";
                    %>
                    <tr>
                        <td><%= p.getPolicyId() %></td>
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
                            <a href="PolicyServlet?editId=<%= p.getPolicyId() %>" class="action-link btn-edit">Edit</a>
                            <% if (!"RENEWED".equalsIgnoreCase(p.getPolicyStatus()) && !"CANCELLED".equalsIgnoreCase(p.getPolicyStatus())) { %>
                                <a href="PolicyServlet?renewId=<%= p.getPolicyId() %>" class="action-link btn-action-renew">Renew</a>
                                <a href="PolicyServlet?cancelId=<%= p.getPolicyId() %>" class="action-link btn-action-cancel"
                                   onclick="return confirm('Cancel policy <%= p.getPolicyNumber() %>? Soft-deletion marks status as CANCELLED.')">Cancel</a>
                            <% } %>
                        </td>
                    </tr>
                    <%
                            }
                        } else {
                    %>
                    <tr>
                        <td colspan="11" style="text-align: center; color: #94a3b8; padding: 24px;">No policy records found.</td>
                    </tr>
                    <% } %>
                </tbody>
            </table>
        </div>
    </div>
</div>

</body>
</html>
