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
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Client Management - Insurance System</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/app.css">
</head>
<body>

<jsp:include page="/WEB-INF/navbar.jsp" />

<main class="container client-page">

    <header class="page-header">
        <div>
            <h1>Client Management</h1>
            <p>Manage client profiles, contact information and account status</p>
        </div>
    </header>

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

    <!-- Add / Edit Client -->
    <section class="card">

        <h2>
            <%= (editClient != null)
                ? "Edit Client (ID: " + editClient.getClientId() + ")"
                : "Register New Client" %>
        </h2>

        <form action="ClientServlet" method="POST">

            <% if (editClient != null) { %>
                <input type="hidden" name="update" value="true">
                <input type="hidden" name="id" value="<%= editClient.getClientId() %>">
            <% } %>

            <div class="form-grid">

                <div class="form-group">
                    <label>Client Full Name *</label>
                    <input type="text" name="client_name"
                           value="<%= editClient != null ? editClient.getClientName() : "" %>"
                           <%= editClient != null ? "readonly style='background:#E9ECE3;'" : "" %>
                           required placeholder="e.g. Rahul Sharma">
                </div>

                <div class="form-group">
                    <label>Date of Birth *</label>
                    <input type="date" name="dob"
                           value="<%= editClient != null ? editClient.getDob() : "" %>"
                           <%= editClient != null ? "readonly style='background:#E9ECE3;'" : "" %>
                           required>
                </div>

                <div class="form-group">
                    <label>Mobile Number (10 Digits) *</label>
                    <input type="tel"
                           name="<%= editClient != null ? "mobile" : "mobile_no" %>"
                           value="<%= editClient != null ? editClient.getMobileNo() : "" %>"
                           pattern="[0-9]{10}" placeholder="9820123456" required>
                </div>

                <div class="form-group">
                    <label>Email Address *</label>
                    <input type="email" name="email"
                           value="<%= editClient != null ? editClient.getEmail() : "" %>"
                           placeholder="client@example.com" required>
                </div>

                <div class="form-group">
                    <label>City *</label>
                    <input type="text" name="city"
                           value="<%= editClient != null ? editClient.getCity() : "" %>"
                           placeholder="Mumbai" required>
                </div>

                <div class="form-group">
                    <label>Nominee Name *</label>
                    <input type="text" name="nominee"
                           value="<%= editClient != null ? editClient.getNominee() : "" %>"
                           placeholder="Nominee Full Name" required>
                </div>

                <div class="form-group">
                    <label>Nominee Relationship *</label>
                    <input type="text" name="nominee_relation"
                           value="<%= editClient != null ? editClient.getNomineeRelation() : "" %>"
                           placeholder="e.g. Spouse, Father, Mother" required>
                </div>

                <div class="form-group">
                    <label>Client Status *</label>
                    <select name="status" required>
                        <option value="ACTIVE"
                            <%= (editClient != null && "ACTIVE".equalsIgnoreCase(editClient.getStatus())) ? "selected" : "" %>>
                            ACTIVE
                        </option>
                        <option value="INACTIVE"
                            <%= (editClient != null && "INACTIVE".equalsIgnoreCase(editClient.getStatus())) ? "selected" : "" %>>
                            INACTIVE
                        </option>
                    </select>
                </div>

                <div class="form-group">
                    <label>Address *</label>
                    <input type="text" name="address"
                           value="<%= editClient != null ? editClient.getAddress() : "" %>"
                           placeholder="Flat/House No, Street, Landmark" required>
                </div>

            </div>

            <div class="form-actions">
                <button type="submit" class="btn btn-primary">
                    <%= (editClient != null) ? "Save Client Changes" : "Register Client" %>
                </button>

                <% if (editClient != null) { %>
                    <a href="ClientServlet" class="btn btn-secondary">Cancel Edit</a>
                <% } %>
            </div>

        </form>
    </section>

    <!-- Client Directory -->
    <section class="card">

        <div class="section-title">
            <h2>Client Directory</h2>
        </div>

        <form action="ClientServlet" method="GET" class="search-bar">

            <input type="text" name="search"
                   placeholder="Search by name, mobile, email, or city..."
                   value="<%= (searchKeyword != null) ? searchKeyword : "" %>">

            <select name="status">
                <option value="ALL"
                    <%= ("ALL".equalsIgnoreCase(statusFilter) || statusFilter == null) ? "selected" : "" %>>
                    All Statuses
                </option>
                <option value="ACTIVE"
                    <%= ("ACTIVE".equalsIgnoreCase(statusFilter)) ? "selected" : "" %>>
                    Active Only
                </option>
                <option value="INACTIVE"
                    <%= ("INACTIVE".equalsIgnoreCase(statusFilter)) ? "selected" : "" %>>
                    Inactive Only
                </option>
            </select>

            <button type="submit">Apply Filters</button>

            <% if (searchKeyword != null || statusFilter != null) { %>
                <a href="ClientServlet" class="btn btn-secondary">Reset</a>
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
                            <a href="ClientServlet?editId=<%= c.getClientId() %>"
                               class="action-link btn-edit">Edit</a>

                            <% if (isActive) { %>
                                <a href="ClientServlet?toggleId=<%= c.getClientId() %>"
                                   class="action-link btn-toggle-deact"
                                   onclick="return confirm('Deactivate this client? Soft-delete will mark them INACTIVE.')">
                                    Deactivate
                                </a>
                            <% } else { %>
                                <a href="ClientServlet?toggleId=<%= c.getClientId() %>"
                                   class="action-link btn-toggle-act"
                                   onclick="return confirm('Reactivate this client?')">
                                    Activate
                                </a>
                            <% } %>
                        </td>
                    </tr>

                    <%
                            }
                        } else {
                    %>

                    <tr>
                        <td colspan="10" class="empty-state">
                            No client records match the criteria.
                        </td>
                    </tr>

                    <% } %>
                </tbody>
            </table>
        </div>

        <p class="notice-banner">
            Audit Compliance: Client records are never physically purged from
            the operational database to preserve policy history and regulatory traceability.
        </p>

    </section>

</main>

</body>
</html>
