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
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Policy Management - Insurance System</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/app.css">
</head>
<body>

<jsp:include page="/WEB-INF/navbar.jsp" />

<main class="container policy-page">

    <header class="page-header">
        <div>
            <h1>Policy Management</h1>
            <p>Manage insurance policies, renewals and policy lifecycle records</p>
        </div>
    </header>

    <% if (msg != null) { %>
        <div class="alert alert-success">
            <% if ("inserted".equals(msg)) { %>
                New policy created successfully!
            <% } else if ("updated".equals(msg)) { %>
                Policy details updated successfully!
            <% } else if ("renewed".equals(msg)) { %>
                Policy renewed successfully! The new policy record is linked via parent_policy_id and previous policy marked RENEWED.
            <% } else if ("cancelled".equals(msg)) { %>
                Policy cancelled successfully.
            <% } else { %>
                <%= msg %>
            <% } %>
        </div>
    <% } %>

    <% if (error != null) { %>
        <div class="alert alert-error">
            Error: <%= error %>
        </div>
    <% } %>

    <!-- POLICY RENEWAL FORM -->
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

    <section class="card">

        <div class="renewal-banner">
            <strong>Policy Renewal</strong>
            <p>
                You are creating a renewed policy linked to Parent Policy
                <strong>#<%= renewPolicy.getPolicyNumber() %>
                (ID: <%= renewPolicy.getPolicyId() %>)</strong>.
            </p>
            <p>This operation is executed as an atomic database transaction.</p>
        </div>

        <h2>Renew Policy for <%= renewPolicy.getClientName() %></h2>

        <form action="PolicyServlet" method="POST">

            <input type="hidden" name="action" value="renew">
            <input type="hidden" name="old_policy_id" value="<%= renewPolicy.getPolicyId() %>">

            <div class="form-grid">

                <div class="form-group">
                    <label>Client</label>
                    <input type="text" value="<%= renewPolicy.getClientName() %>" readonly>
                </div>

                <div class="form-group">
                    <label>Policy Type</label>
                    <input type="text" value="<%= renewPolicy.getPolicyType() %>" readonly>
                </div>

                <div class="form-group">
                    <label>New Renewed Policy Number *</label>
                    <input type="text" name="new_policy_number"
                           value="<%= suggestedNewNumber %>" required>
                </div>

                <div class="form-group">
                    <label>Renewal Premium Amount (INR) *</label>
                    <input type="number" step="0.01" min="1"
                           name="new_premium"
                           value="<%= renewPolicy.getPremiumAmount() %>" required>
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
                    <input type="date" name="new_start_date"
                           value="<%= nextStartDate %>" required>
                </div>

                <div class="form-group">
                    <label>New Expiry Date *</label>
                    <input type="date" name="new_expiry_date"
                           value="<%= nextExpiryDate %>" required>
                </div>

            </div>

            <button type="submit" class="btn btn-primary btn-submit btn-renew">
                Complete Policy Renewal
            </button>

            <a href="PolicyServlet" class="btn btn-secondary btn-cancel">
                Cancel
            </a>

        </form>

    </section>

    <% } %>

    <!-- ADD / EDIT POLICY FORM -->
    <% if (renewPolicy == null) { %>

    <section class="card">

        <h2>
            <%= (editPolicy != null)
                ? "Edit Policy (" + editPolicy.getPolicyNumber() + ")"
                : "Issue New Policy" %>
        </h2>

        <form action="PolicyServlet" method="POST">

            <% if (editPolicy != null) { %>
                <input type="hidden" name="update" value="true">
                <input type="hidden" name="policy_id" value="<%= editPolicy.getPolicyId() %>">
            <% } %>

            <div class="form-grid">

                <div class="form-group">
                    <label>Insured Client *</label>

                    <% if (editPolicy != null) { %>

                        <input type="text" value="<%= editPolicy.getClientName() %>" readonly>

                    <% } else { %>

                        <select name="client_id" required>
                            <option value="">-- Select Active Client --</option>

                            <% if (clients != null) {
                                for (Client c : clients) { %>
                                    <option value="<%= c.getClientId() %>">
                                        <%= c.getClientName() %> (ID: <%= c.getClientId() %>)
                                    </option>
                            <%  }
                               } %>

                        </select>

                    <% } %>
                </div>

                <div class="form-group">
                    <label>Policy Number *</label>
                    <input type="text" name="policy_number"
                           value="<%= editPolicy != null ? editPolicy.getPolicyNumber() : "" %>"
                           <%= editPolicy != null ? "readonly" : "" %>
                           placeholder="e.g. POL-LIFE-2026-101" required>
                </div>

                <div class="form-group">
                    <label>Policy Type *</label>

                    <% if (editPolicy != null) { %>

                        <input type="text" value="<%= editPolicy.getPolicyType() %>" readonly>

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
                    <label>Premium Amount (INR) *</label>
                    <input type="number" step="0.01" min="1"
                           name="premium_amount"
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
                           <%= editPolicy != null ? "readonly" : "" %> required>
                </div>

                <div class="form-group">
                    <label>Policy Expiry Date *</label>
                    <input type="date" name="expiry_date"
                           value="<%= editPolicy != null ? editPolicy.getExpiryDate() : "" %>"
                           required>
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

            <button type="submit" class="btn btn-primary btn-submit">
                <%= (editPolicy != null) ? "Save Policy Updates" : "Issue Policy" %>
            </button>

            <% if (editPolicy != null) { %>
                <a href="PolicyServlet" class="btn btn-secondary btn-cancel">
                    Cancel Edit
                </a>
            <% } %>

        </form>

    </section>

    <% } %>

    <!-- POLICY DIRECTORY -->
    <section class="card">

        <h2>Policy Directory &amp; Renewal Lineage</h2>

        <form action="PolicyServlet" method="GET" class="search-bar policy-search-bar">

            <input type="text" name="search"
                   placeholder="Search by policy number, client, or type..."
                   value="<%= (searchKeyword != null) ? searchKeyword : "" %>">

            <select name="status">
                <option value="ALL" <%= ("ALL".equalsIgnoreCase(statusFilter) || statusFilter == null) ? "selected" : "" %>>All Statuses</option>
                <option value="ACTIVE" <%= ("ACTIVE".equalsIgnoreCase(statusFilter)) ? "selected" : "" %>>Active</option>
                <option value="RENEWED" <%= ("RENEWED".equalsIgnoreCase(statusFilter)) ? "selected" : "" %>>Renewed</option>
                <option value="EXPIRED" <%= ("EXPIRED".equalsIgnoreCase(statusFilter)) ? "selected" : "" %>>Expired</option>
                <option value="PENDING_RENEWAL" <%= ("PENDING_RENEWAL".equalsIgnoreCase(statusFilter)) ? "selected" : "" %>>Pending Renewal</option>
                <option value="CANCELLED" <%= ("CANCELLED".equalsIgnoreCase(statusFilter)) ? "selected" : "" %>>Cancelled</option>
            </select>

            <button type="submit" class="btn btn-primary">Apply Filters</button>

            <% if (searchKeyword != null || statusFilter != null) { %>
                <a href="PolicyServlet" class="btn btn-secondary btn-cancel">
                    Reset
                </a>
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

                                if ("EXPIRED".equalsIgnoreCase(p.getPolicyStatus())) {
                                    statusClass = "badge-expired";
                                } else if ("RENEWED".equalsIgnoreCase(p.getPolicyStatus())) {
                                    statusClass = "badge-renewed";
                                } else if ("CANCELLED".equalsIgnoreCase(p.getPolicyStatus())) {
                                    statusClass = "badge-cancelled";
                                }
                    %>

                    <tr>
                        <td><%= p.getPolicyId() %></td>
                        <td><strong><%= p.getPolicyNumber() %></strong></td>
                        <td><%= p.getClientName() %></td>
                        <td><%= p.getPolicyType() %></td>
                        <td>INR <%= String.format("%,.2f", p.getPremiumAmount()) %></td>
                        <td><%= p.getPremiumFrequency() %></td>
                        <td><%= p.getStartDate() %></td>
                        <td><%= p.getExpiryDate() %></td>

                        <td>
                            <span class="badge <%= statusClass %>">
                                <%= p.getPolicyStatus() %>
                            </span>
                        </td>

                        <td>
                            <% if (p.getParentPolicyId() != null && p.getParentPolicyId() > 0) { %>
                                <span class="badge-parent">
                                    Parent #<%= p.getParentPolicyId() %>
                                </span>
                            <% } else { %>
                                <span class="text-muted">Original</span>
                            <% } %>
                        </td>

                        <td>
                            <a href="PolicyServlet?editId=<%= p.getPolicyId() %>"
                               class="action-link btn-edit">Edit</a>

                            <% if (!"RENEWED".equalsIgnoreCase(p.getPolicyStatus())
                                  && !"CANCELLED".equalsIgnoreCase(p.getPolicyStatus())) { %>

                                <a href="PolicyServlet?renewId=<%= p.getPolicyId() %>"
                                   class="action-link btn-action-renew">Renew</a>

                                <a href="PolicyServlet?cancelId=<%= p.getPolicyId() %>"
                                   class="action-link btn-action-cancel"
                                   onclick="return confirm('Cancel policy <%= p.getPolicyNumber() %>? Soft-deletion marks status as CANCELLED.')">
                                    Cancel
                                </a>

                            <% } %>
                        </td>
                    </tr>

                    <%
                            }
                        } else {
                    %>

                    <tr>
                        <td colspan="11" class="empty-state">
                            No policy records found.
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
