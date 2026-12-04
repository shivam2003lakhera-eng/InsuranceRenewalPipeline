<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.util.List"%>
<%@page import="com.mycompany.insurancerenewalpipeline.Client"%>

<%
    Client editClient = (Client) request.getAttribute("editClient");
    List<Client> clients = (List<Client>) request.getAttribute("clients");
    String msg = (String) request.getAttribute("msg");
    String error = (String) request.getAttribute("error");
    String searchKeyword = (String) request.getAttribute("searchKeyword");
    String statusFilter = (String) request.getAttribute("statusFilter");
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Client Management - Insurance System</title>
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

        .table-responsive {
            overflow-x: auto;
        }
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
        .badge-inactive { background: #fee2e2; color: #991b1b; }
        .action-link {
            padding: 4px 10px;
            border-radius: 6px;
            text-decoration: none;
            font-size: 12px;
            font-weight: 600;
            margin-right: 6px;
            display: inline-block;
        }
        .btn-edit { background: #e0f2fe; color: #0369a1; }
        .btn-edit:hover { background: #bae6fd; }
        .btn-toggle-deact { background: #fee2e2; color: #991b1b; }
        .btn-toggle-deact:hover { background: #fecaca; }
        .btn-toggle-act { background: #dcfce7; color: #166534; }
        .btn-toggle-act:hover { background: #bbf7d0; }
        .notice-banner {
            font-size: 12px;
            color: #64748b;
            margin-top: 15px;
            font-style: italic;
        }
    </style>
</head>
<body>

<div class="container">
    <jsp:include page="/WEB-INF/navbar.jsp" />

    <% if (msg != null) { %>
        <div class="alert alert-success">
            <% if ("insert".equals(msg)) { %>Client created successfully!
            <% } else if ("update".equals(msg)) { %>Client updated successfully!
            <% } else if ("status_updated".equals(msg)) { %>Client status toggled successfully!
            <% } else { %><%= msg %><% } %>
        </div>
    <% } %>

    <% if (error != null) { %>
        <div class="alert alert-error">
            Error: <%= error %>
        </div>
    <% } %>

    <!-- Form Panel: Add / Edit Client -->
    <div class="card">
        <h2><%= (editClient != null) ? "Edit Client (ID: " + editClient.getClientId() + ")" : "Add New Client" %></h2>

        <form action="ClientServlet" method="POST">
            <% if (editClient != null) { %>
                <input type="hidden" name="update" value="true">
                <input type="hidden" name="id" value="<%= editClient.getClientId() %>">
            <% } %>

            <div class="form-grid">
                <div class="form-group">
                    <label>Client Full Name *</label>
                    <input type="text" name="client_name" value="<%= editClient != null ? editClient.getClientName() : "" %>"
                           <%= editClient != null ? "readonly style='background:#f1f5f9;'" : "" %> required placeholder="e.g. Rahul Sharma">
                </div>

                <div class="form-group">
                    <label>Date of Birth *</label>
                    <input type="date" name="dob" value="<%= editClient != null ? editClient.getDob() : "" %>"
                           <%= editClient != null ? "readonly style='background:#f1f5f9;'" : "" %> required>
                </div>

                <div class="form-group">
                    <label>Mobile Number (10 Digits) *</label>
                    <input type="tel" name="<%= editClient != null ? "mobile" : "mobile_no" %>"
                           value="<%= editClient != null ? editClient.getMobileNo() : "" %>"
                           pattern="[0-9]{10}" placeholder="9820123456" required>
                </div>

                <div class="form-group">
                    <label>Email Address *</label>
                    <input type="email" name="email" value="<%= editClient != null ? editClient.getEmail() : "" %>"
                           placeholder="client@example.com" required>
                </div>

                <div class="form-group">
                    <label>City *</label>
                    <input type="text" name="city" value="<%= editClient != null ? editClient.getCity() : "" %>"
                           placeholder="Mumbai" required>
                </div>

                <div class="form-group">
                    <label>Nominee Name *</label>
                    <input type="text" name="nominee" value="<%= editClient != null ? editClient.getNominee() : "" %>"
                           placeholder="Nominee Full Name" required>
                </div>

                <div class="form-group">
                    <label>Nominee Relationship *</label>
                    <input type="text" name="nominee_relation" value="<%= editClient != null ? editClient.getNomineeRelation() : "" %>"
                           placeholder="e.g. Spouse, Father, Mother" required>
                </div>

                <div class="form-group">
                    <label>Client Status *</label>
                    <select name="status" required>
                        <option value="ACTIVE" <%= (editClient != null && "ACTIVE".equalsIgnoreCase(editClient.getStatus())) ? "selected" : "" %>>ACTIVE</option>
                        <option value="INACTIVE" <%= (editClient != null && "INACTIVE".equalsIgnoreCase(editClient.getStatus())) ? "selected" : "" %>>INACTIVE</option>
                    </select>
                </div>
            </div>

            <div class="form-group" style="margin-top: 16px;">
                <label>Address *</label>
                <input type="text" name="address" value="<%= editClient != null ? editClient.getAddress() : "" %>"
                       placeholder="Flat/House No, Street, Landmark" required>
            </div>

            <button type="submit" class="btn-submit">
                <%= (editClient != null) ? "Save Client Changes" : "Register Client" %>
            </button>
            <% if (editClient != null) { %>
                <a href="ClientServlet" class="btn-cancel">Cancel Edit</a>
            <% } %>
        </form>
    </div>

    <!-- Client Directory List -->
    <div class="card">
        <h2>Client Directory</h2>

        <form action="ClientServlet" method="GET" class="search-bar">
            <input type="text" name="search" placeholder="Search by name, mobile, email, or city..."
                   value="<%= (searchKeyword != null) ? searchKeyword : "" %>">
            <select name="status">
                <option value="ALL" <%= ("ALL".equalsIgnoreCase(statusFilter) || statusFilter == null) ? "selected" : "" %>>All Statuses</option>
                <option value="ACTIVE" <%= ("ACTIVE".equalsIgnoreCase(statusFilter)) ? "selected" : "" %>>Active Only</option>
                <option value="INACTIVE" <%= ("INACTIVE".equalsIgnoreCase(statusFilter)) ? "selected" : "" %>>Inactive Only</option>
            </select>
            <button type="submit">Filter</button>
            <% if (searchKeyword != null || statusFilter != null) { %>
                <a href="ClientServlet" class="btn-cancel" style="padding: 10px 14px; margin: 0;">Reset</a>
            <% } %>
        </form>

        <div class="table-responsive">
            <table>
                <thead>
                    <tr>
                        <th>ID</th>
                        <th>Name</th>
                        <th>DOB</th>
                        <th>Mobile</th>
                        <th>Email</th>
                        <th>City</th>
                        <th>Joined</th>
                        <th>Nominee</th>
                        <th>Status</th>
                        <th>Actions</th>
                    </tr>
                </thead>
                <tbody>
                    <%
                        if (clients != null && !clients.isEmpty()) {
                            for (Client c : clients) {
                                boolean isActive = c.isActive();
                    %>
                    <tr>
                        <td><%= c.getClientId() %></td>
                        <td><strong><%= c.getClientName() %></strong></td>
                        <td><%= c.getDob() %></td>
                        <td><%= c.getMobileNo() %></td>
                        <td><%= c.getEmail() %></td>
                        <td><%= c.getCity() %></td>
                        <td><%= c.getJoinDate() %></td>
                        <td><%= c.getNominee() %> (<%= c.getNomineeRelation() %>)</td>
                        <td>
                            <span class="badge <%= isActive ? "badge-active" : "badge-inactive" %>">
                                <%= c.getStatus() %>
                            </span>
                        </td>
                        <td>
                            <a href="ClientServlet?editId=<%= c.getClientId() %>" class="action-link btn-edit">Edit</a>
                            <% if (isActive) { %>
                                <a href="ClientServlet?toggleId=<%= c.getClientId() %>"
                                   class="action-link btn-toggle-deact"
                                   onclick="return confirm('Deactivate this client? Soft-delete will mark them INACTIVE.')">Deactivate</a>
                            <% } else { %>
                                <a href="ClientServlet?toggleId=<%= c.getClientId() %>"
                                   class="action-link btn-toggle-act"
                                   onclick="return confirm('Reactivate this client?')">Activate</a>
                            <% } %>
                        </td>
                    </tr>
                    <%
                            }
                        } else {
                    %>
                    <tr>
                        <td colspan="10" style="text-align: center; color: #94a3b8; padding: 24px;">No client records match the criteria.</td>
                    </tr>
                    <% } %>
                </tbody>
            </table>
        </div>
        <p class="notice-banner">🔒 Audit Compliance: Client records are never physically purged from the operational database to preserve policy history and regulatory traceability.</p>
    </div>
</div>

</body>
</html>