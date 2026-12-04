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
    <title>Payment Management &amp; Audit - Insurance System</title>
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
        .badge-completed { background: #dcfce7; color: #166534; }
        .badge-pending { background: #fef3c7; color: #92400e; }
        .badge-void { background: #fee2e2; color: #991b1b; }
        .badge-reversed { background: #f1f5f9; color: #475569; text-decoration: line-through; }
        .badge-failed { background: #fee2e2; color: #b91c1c; }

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
        .btn-void { background: #fee2e2; color: #991b1b; }
        .btn-void:hover { background: #fecaca; }
        .btn-reverse { background: #ffedd5; color: #9a3412; }
        .btn-reverse:hover { background: #fed7aa; }

        .audit-note {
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
            <% if ("payment_recorded".equals(msg)) { %>Payment transaction recorded successfully!
            <% } else if ("payment_updated".equals(msg)) { %>Payment record updated successfully!
            <% } else if ("payment_voided".equals(msg)) { %>Payment status marked as VOID. Financial collection updated.
            <% } else if ("payment_reversed".equals(msg)) { %>Payment marked as REVERSED. Transaction audit trail preserved.
            <% } else { %><%= msg %><% } %>
        </div>
    <% } %>

    <% if (error != null) { %>
        <div class="alert alert-error">
            Error: <%= error %>
        </div>
    <% } %>

    <!-- RECORD / UPDATE PAYMENT FORM -->
    <div class="card">
        <h2><%= (editPayment != null) ? "Edit Payment Record (#" + editPayment.getPaymentId() + ")" : "Record Premium Payment" %></h2>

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
                        <input type="text" value="<%= editPayment.getPolicyNumber() %>" readonly style="background:#f1f5f9;">
                    <% } else { %>
                        <select name="policy_id" required>
                            <option value="">-- Select Active Policy --</option>
                            <% if (policies != null) {
                                for (Policy p : policies) { %>
                                    <option value="<%= p.getPolicyId() %>"><%= p.getPolicyNumber() %></option>
                            <%  }
                               } %>
                        </select>
                    <% } %>
                </div>

                <div class="form-group">
                    <label>Payment Date *</label>
                    <input type="date" name="payment_date"
                           value="<%= editPayment != null ? editPayment.getPaymentDate() : java.time.LocalDate.now().toString() %>" required>
                </div>

                <div class="form-group">
                    <label>Payment Amount (₹) *</label>
                    <input type="number" step="0.01" min="1" name="payment_amount"
                           value="<%= editPayment != null ? editPayment.getPaymentAmount() : "" %>"
                           placeholder="5000.00" required>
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
                        <option value="VOID" <%= (editPayment != null && "VOID".equalsIgnoreCase(editPayment.getPaymentStatus())) ? "selected" : "" %>>VOID</option>
                        <option value="REVERSED" <%= (editPayment != null && "REVERSED".equalsIgnoreCase(editPayment.getPaymentStatus())) ? "selected" : "" %>>REVERSED</option>
                    </select>
                </div>

                <div class="form-group">
                    <label>Transaction Reference ID</label>
                    <input type="text" name="transaction_ref"
                           value="<%= editPayment != null && editPayment.getTransactionRef() != null ? editPayment.getTransactionRef() : "" %>"
                           placeholder="e.g. TXN-20261104-001">
                </div>
            </div>

            <div class="form-group" style="margin-top: 16px;">
                <label>Remarks / Notes</label>
                <input type="text" name="remark"
                       value="<%= editPayment != null && editPayment.getRemark() != null ? editPayment.getRemark() : "" %>"
                       placeholder="e.g. Cleared via HDFC Gateway">
            </div>

            <button type="submit" class="btn-submit">
                <%= (editPayment != null) ? "Update Payment Record" : "Post Payment Transaction" %>
            </button>
            <% if (editPayment != null) { %>
                <a href="PaymentServlet" class="btn-cancel">Cancel Edit</a>
            <% } %>
        </form>
    </div>

    <!-- PAYMENT HISTORY TABLE -->
    <div class="card">
        <h2>Payment Transaction History</h2>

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
                                if ("VOID".equalsIgnoreCase(pay.getPaymentStatus())) statusClass = "badge-void";
                                else if ("REVERSED".equalsIgnoreCase(pay.getPaymentStatus())) statusClass = "badge-reversed";
                                else if ("PENDING".equalsIgnoreCase(pay.getPaymentStatus())) statusClass = "badge-pending";
                                else if ("FAILED".equalsIgnoreCase(pay.getPaymentStatus())) statusClass = "badge-failed";

                                boolean canVoidOrReverse = !"VOID".equalsIgnoreCase(pay.getPaymentStatus()) && !"REVERSED".equalsIgnoreCase(pay.getPaymentStatus());
                    %>
                    <tr>
                        <td><%= pay.getPaymentId() %></td>
                        <td><strong><%= pay.getPolicyNumber() %></strong></td>
                        <td><%= pay.getClientName() %></td>
                        <td><%= pay.getPaymentDate() %></td>
                        <td>&#8377; <%= String.format("%,.2f", pay.getPaymentAmount()) %></td>
                        <td><%= pay.getPaymentMode() %></td>
                        <td><span class="badge <%= statusClass %>"><%= pay.getPaymentStatus() %></span></td>
                        <td><%= pay.getTransactionRef() != null ? pay.getTransactionRef() : "-" %></td>
                        <td><%= pay.getRemark() != null ? pay.getRemark() : "-" %></td>
                        <td>
                            <a href="PaymentServlet?editId=<%= pay.getPaymentId() %>" class="action-link btn-edit">Edit</a>
                            <% if (canVoidOrReverse) { %>
                                <a href="PaymentServlet?voidId=<%= pay.getPaymentId() %>" class="action-link btn-void"
                                   onclick="return confirm('Mark payment #<%= pay.getPaymentId() %> as VOID? Record is preserved for audit compliance.')">Void</a>
                                <a href="PaymentServlet?reverseId=<%= pay.getPaymentId() %>" class="action-link btn-reverse"
                                   onclick="return confirm('Reverse payment #<%= pay.getPaymentId() %>? Record is preserved for audit compliance.')">Reverse</a>
                            <% } %>
                        </td>
                    </tr>
                    <%
                            }
                        } else {
                    %>
                    <tr>
                        <td colspan="10" style="text-align: center; color: #94a3b8; padding: 24px;">No payment records found.</td>
                    </tr>
                    <% } %>
                </tbody>
            </table>
        </div>
        <p class="audit-note">🔒 Audit Integrity Enforced: Payment records are never physically deleted. Transaction adjustments are tracked via VOID and REVERSED status transitions.</p>
    </div>
</div>

</body>
</html>
