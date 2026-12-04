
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
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Policy &amp; Client Search - Insurance Data Pipeline</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/app.css">
</head>
<body>

<jsp:include page="/WEB-INF/navbar.jsp" />

<main class="container search-page">

    <section class="search-card">
        <h2 class="section-heading">Policy &amp; Client Search</h2>

        <form action="SearchServlet" method="GET">
            <div class="search-grid">

                <div class="form-group">
                    <label for="policy_number">Keyword Search</label>
                    <input
                        type="text"
                        id="policy_number"
                        name="policy_number"
                        placeholder="Policy number, client name or mobile"
                        value="<%= (keyword != null) ? keyword : "" %>">
                </div>

                <div class="form-group">
                    <label for="policy_type">Policy Type</label>
                    <select id="policy_type" name="policy_type">
                        <option value="ALL">All Types</option>
                        <option value="Life" <%= "Life".equalsIgnoreCase(policyType) ? "selected" : "" %>>Life</option>
                        <option value="Health" <%= "Health".equalsIgnoreCase(policyType) ? "selected" : "" %>>Health</option>
                        <option value="Term" <%= "Term".equalsIgnoreCase(policyType) ? "selected" : "" %>>Term</option>
                        <option value="Motor" <%= "Motor".equalsIgnoreCase(policyType) ? "selected" : "" %>>Motor</option>
                        <option value="Home" <%= "Home".equalsIgnoreCase(policyType) ? "selected" : "" %>>Home</option>
                    </select>
                </div>

                <div class="form-group">
                    <label for="status">Policy Status</label>
                    <select id="status" name="status">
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
    </section>

    <section class="search-card">
        <h2 class="section-heading">Search Results</h2>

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

                            if ("EXPIRED".equalsIgnoreCase(p.getPolicyStatus())) {
                                statusClass = "badge-expired";
                            } else if ("RENEWED".equalsIgnoreCase(p.getPolicyStatus())) {
                                statusClass = "badge-renewed";
                            } else if ("CANCELLED".equalsIgnoreCase(p.getPolicyStatus())) {
                                statusClass = "badge-cancelled";
                            }
                    %>
                        <tr>
                            <td class="policy-number"><%= p.getPolicyNumber() %></td>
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
                                    <span class="lineage-original">Original</span>
                                <% } %>
                            </td>
                            <td>
                                <a
                                    href="PolicyServlet?editId=<%= p.getPolicyId() %>"
                                    class="search-action">
                                    View / Edit &rarr;
                                </a>
                            </td>
                        </tr>

                    <%  }
                    } else if (keyword != null || policyType != null || status != null) { %>

                        <tr>
                            <td colspan="10" class="empty-state">
                                No matching policy records found. Try adjusting your search criteria.
                            </td>
                        </tr>

                    <% } else { %>

                        <tr>
                            <td colspan="10" class="empty-state">
                                Use the search filters above to find policies by number, client name, policy type or status.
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
