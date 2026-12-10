<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.util.List"%>
<%@page import="com.mycompany.insurancerenewalpipeline.Policy"%>
<%@page import="com.mycompany.insurancerenewalpipeline.Payment"%>

<%
    Payment editPayment = (Payment) request.getAttribute("editPayment");
    List<Policy> policies = (List<Policy>) request.getAttribute("policies");
    List<Payment> payments = (List<Payment>) request.getAttribute("payments");
    String msg = (String) request.getAttribute("msg");
    String error = (String) request.getAttribute("error");
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Payment Management | Insurance Data Pipeline</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/app.css">
</head>
<body>

<jsp:include page="/WEB-INF/navbar.jsp" />

<main class="container payment-page">

    <% if (msg != null) { %>
        <div class="alert alert-success">
            <% if ("payment_recorded".equals(msg)) { %>
                Payment transaction recorded successfully!
            <% } else if ("payment_updated".equals(msg)) { %>
                Payment record updated successfully!
            <% } else if ("payment_voided".equals(msg)) { %>
                Payment status marked as VOID. Financial collection updated.
            <% } else if ("payment_reversed".equals(msg)) { %>
                Payment marked as REVERSED. Transaction audit trail preserved.
            <% } else { %>
                <%= msg %>
            <% } %>
        </div>
    <% } %>

    <% if (error != null) { %>
    <div class="alert alert-error">
        <% if ("payment_status_locked".equals(error)) { %>
            This payment has already been VOID or REVERSED. Further status changes are not allowed.
        <% } else if ("invalid_amount".equals(error)) { %>
            Payment amount must be greater than zero.
        <% } else if ("invalid_policy".equals(error)) { %>
            The selected policy is invalid.
	<% } else if ("duplicate_transaction_ref".equals(error)) { %>
        This transaction reference already exists. Please enter a unique transaction reference.
        <% } else { %>
            An error occurred while processing the payment. Please check the server logs.
        <% } %>
    </div>
<% } %>

    <!-- RECORD / UPDATE PAYMENT -->

    <section class="card">

        <h2>
            <%= (editPayment != null)
                ? "Edit Payment Record (#" + editPayment.getPaymentId() + ")"
                : "Record Premium Payment" %>
        </h2>

        <form action="PaymentServlet" method="POST">

            <% if (editPayment != null) { %>
                <input type="hidden" name="update" value="true">
                <input type="hidden" name="payment_id" value="<%= editPayment.getPaymentId() %>">
            <% } %>

            <div class="form-grid">

                <div class="form-group">
                    <label>Associated Policy *</label>

                    <% if (editPayment != null) { %>
                        <input type="hidden" name="policy_id" value="<%= editPayment.getPolicyId() %>">
                        <input type="text"
                               value="<%= editPayment.getPolicyNumber() %>"
                               readonly>
                    <% } else { %>
                        <select name="policy_id" required>
                            <option value="">-- Select Active Policy --</option>

                            <% if (policies != null) {
                                for (Policy p : policies) { %>
                                    <option value="<%= p.getPolicyId() %>">
                                        <%= p.getPolicyNumber() %>
                                    </option>
                            <%  }
                               } %>
                        </select>
                    <% } %>
                </div>

                <div class="form-group">
                    <label>Payment Date *</label>
                    <input type="date"
                           name="payment_date"
                           value="<%= editPayment != null
                               ? editPayment.getPaymentDate()
                               : java.time.LocalDate.now().toString() %>"
                           required>
                </div>

                <div class="form-group">
                    <label>Payment Amount (INR) *</label>
                    <input type="number"
                           step="0.01"
                           min="1"
                           name="payment_amount"
                           value="<%= editPayment != null ? editPayment.getPaymentAmount() : "" %>"
                           placeholder="5000.00"
                           required>
                </div>

                <div class="form-group">
                    <label>Payment Mode *</label>
                    <select name="payment_mode" required>
                        <option value="UPI" <%= (editPayment != null && "UPI".equals(editPayment.getPaymentMode())) ? "selected" : "" %>>UPI</option>
                        <option value="Net Banking" <%= (editPayment != null && "Net Banking".equals(editPayment.getPaymentMode())) ? "selected" : "" %>>Net Banking</option>
                        <option value="Debit Card" <%= (editPayment != null && "Debit Card".equals(editPayment.getPaymentMode())) ? "selected" : "" %>>Debit Card</option>
                        <option value="Credit Card" <%= (editPayment != null && "Credit Card".equals(editPayment.getPaymentMode())) ? "selected" : "" %>>Credit Card</option>
                        <option value="Cheque" <%= (editPayment != null && "Cheque".equals(editPayment.getPaymentMode())) ? "selected" : "" %>>Cheque</option>
                        <option value="Cash" <%= (editPayment != null && "Cash".equals(editPayment.getPaymentMode())) ? "selected" : "" %>>Cash</option>
                    </select>
                </div>

                <div class="form-group">
                    <label>Transaction Status *</label>
                    <select name="payment_status" required>
                        <option value="COMPLETED" <%= (editPayment != null && "COMPLETED".equalsIgnoreCase(editPayment.getPaymentStatus())) ? "selected" : "" %>>COMPLETED</option>
                        <option value="PENDING" <%= (editPayment != null && "PENDING".equalsIgnoreCase(editPayment.getPaymentStatus())) ? "selected" : "" %>>PENDING</option>
                        <option value="FAILED" <%= (editPayment != null && "FAILED".equalsIgnoreCase(editPayment.getPaymentStatus())) ? "selected" : "" %>>FAILED</option>
                                           </select>
                </div>

                <div class="form-group">
                    <label>Transaction Reference ID</label>
                    <input type="text"
                           name="transaction_ref"
                           value="<%= editPayment != null && editPayment.getTransactionRef() != null ? editPayment.getTransactionRef() : "" %>"
                           placeholder="e.g. TXN-20261104-001">
                </div>

            </div>

            <div class="form-group payment-remarks">
                <label>Remarks / Notes</label>
                <input type="text"
                       name="remark"
                       value="<%= editPayment != null && editPayment.getRemark() != null ? editPayment.getRemark() : "" %>"
                       placeholder="e.g. Cleared via HDFC Gateway">
            </div>

            <div class="payment-form-actions">
                <button type="submit" class="btn-submit">
                    <%= (editPayment != null)
                        ? "Update Payment Record"
                        : "Post Payment Transaction" %>
                </button>

                <% if (editPayment != null) { %>
                    <a href="PaymentServlet" class="btn-cancel">Cancel Edit</a>
                <% } %>
            </div>

        </form>

    </section>

    <!-- PAYMENT TRANSACTION HISTORY -->

    <section class="card">

        <h2>Payment Transaction History</h2>

<%
    String paymentSearchValue = request.getAttribute("searchFilter") != null
        ? request.getAttribute("searchFilter").toString()
            .replace("&", "&amp;")
            .replace("\"", "&quot;")
            .replace("<", "&lt;")
            .replace(">", "&gt;")
        : "";
%>

<form action="PaymentServlet" method="GET" class="search-bar payment-search-bar">

    <input type="text"
           name="search"
           value="<%= paymentSearchValue %>"
           placeholder="Search payments...">

    <select name="mode">
        <option value="ALL">All Payment Modes</option>
        <option value="UPI" <%= "UPI".equals(request.getAttribute("modeFilter")) ? "selected" : "" %>>UPI</option>
        <option value="Net Banking" <%= "Net Banking".equals(request.getAttribute("modeFilter")) ? "selected" : "" %>>Net Banking</option>
        <option value="Debit Card" <%= "Debit Card".equals(request.getAttribute("modeFilter")) ? "selected" : "" %>>Debit Card</option>
        <option value="Credit Card" <%= "Credit Card".equals(request.getAttribute("modeFilter")) ? "selected" : "" %>>Credit Card</option>
        <option value="Cheque" <%= "Cheque".equals(request.getAttribute("modeFilter")) ? "selected" : "" %>>Cheque</option>
        <option value="Cash" <%= "Cash".equals(request.getAttribute("modeFilter")) ? "selected" : "" %>>Cash</option>
    </select>

    <select name="status">
        <option value="ALL">All Payment Statuses</option>
        <option value="COMPLETED" <%= "COMPLETED".equals(request.getAttribute("statusFilter")) ? "selected" : "" %>>COMPLETED</option>
        <option value="PENDING" <%= "PENDING".equals(request.getAttribute("statusFilter")) ? "selected" : "" %>>PENDING</option>
        <option value="FAILED" <%= "FAILED".equals(request.getAttribute("statusFilter")) ? "selected" : "" %>>FAILED</option>
        <option value="VOID" <%= "VOID".equals(request.getAttribute("statusFilter")) ? "selected" : "" %>>VOID</option>
        <option value="REVERSED" <%= "REVERSED".equals(request.getAttribute("statusFilter")) ? "selected" : "" %>>REVERSED</option>
    </select>

    <button type="submit" class="btn btn-primary">Apply Filters</button>

    <a href="PaymentServlet" class="btn-cancel">Reset</a>

</form>


        <div class="table-responsive">
            <table>
                <thead>
                    <tr>
                        <th>ID</th>
                        <th>Policy</th>
                        <th>Client</th>
                        <th>Date</th>
                        <th>Amount</th>
                        <th>Mode</th>
                        <th>Status</th>
                        <th>Ref / Cheque</th>
                        <th>Remark</th>
                        <th>Actions</th>
                    </tr>
                </thead>

                <tbody>
                    <%
                        if (payments != null && !payments.isEmpty()) {
                            for (Payment pay : payments) {
                                String statusClass = "badge-completed";

                                if ("VOID".equalsIgnoreCase(pay.getPaymentStatus())) {
                                    statusClass = "badge-void";
                                } else if ("REVERSED".equalsIgnoreCase(pay.getPaymentStatus())) {
                                    statusClass = "badge-reversed";
                                } else if ("PENDING".equalsIgnoreCase(pay.getPaymentStatus())) {
                                    statusClass = "badge-pending";
                                } else if ("FAILED".equalsIgnoreCase(pay.getPaymentStatus())) {
                                    statusClass = "badge-failed";
                                }

                                boolean canVoidOrReverse =
                                    !"VOID".equalsIgnoreCase(pay.getPaymentStatus())
                                    && !"REVERSED".equalsIgnoreCase(pay.getPaymentStatus());
                    %>

                    <tr>
                        <td><%= pay.getPaymentId() %></td>

                        <td>
                            <strong><%= pay.getPolicyNumber() %></strong>
                        </td>

                        <td><%= pay.getClientName() %></td>
                        <td><%= pay.getPaymentDate() %></td>

                        <td>
                            INR <%= String.format("%,.2f", pay.getPaymentAmount()) %>
                        </td>

                        <td><%= pay.getPaymentMode() %></td>

                        <td>
                            <span class="badge <%= statusClass %>">
                                <%= pay.getPaymentStatus() %>
                            </span>
                        </td>

                        <td>
                            <%= pay.getTransactionRef() != null
                                ? pay.getTransactionRef()
                                : "-" %>
                        </td>

                        <td>
                            <%= pay.getRemark() != null
                                ? pay.getRemark()
                                : "-" %>
                        </td>

                        <td>
                           <% if (canVoidOrReverse) { %>
    <a href="PaymentServlet?editId=<%= pay.getPaymentId() %>"
       class="action-link btn-edit">
        Edit
    </a>
<% } %>
                            <% if (canVoidOrReverse) { %>

                                <a href="PaymentServlet?voidId=<%= pay.getPaymentId() %>"
                                   class="action-link btn-void"
                                   onclick="return confirm('Mark payment #<%= pay.getPaymentId() %> as VOID? Record is preserved for audit compliance.')">
                                    Void
                                </a>

                                <a href="PaymentServlet?reverseId=<%= pay.getPaymentId() %>"
                                   class="action-link btn-reverse"
                                   onclick="return confirm('Reverse payment #<%= pay.getPaymentId() %>? Record is preserved for audit compliance.')">
                                    Reverse
                                </a>

                            <% } %>
                        </td>
                    </tr>

                    <%
                            }
                        } else {
                    %>

                    <tr>
                        <td colspan="10" style="text-align: center; padding: 28px; color: #858B7C;">
                            No payment records found.
                        </td>
                    </tr>

                    <% } %>
                </tbody>
            </table>
        </div>

        <p class="audit-note">
            Audit Integrity Enforced: Payment records are never physically deleted.
            Transaction adjustments are tracked through VOID and REVERSED status transitions.
        </p>

    </section>

</main>

</body>
</html>
