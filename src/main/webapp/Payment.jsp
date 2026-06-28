<%-- 
    Document   : Payment
    Created on : 21-Jun-2026, 7:03:37 pm
    Author     : SHIVAM
--%>

<%@page import="java.util.List"%>
<%@page import="com.mycompany.insurancerenewalpipeline.Policy"%>
<%@page import="com.mycompany.insurancerenewalpipeline.Payment"%>
<%
Payment editPayment =
    (Payment) request.getAttribute("editPayment");
%>
<%
    List<Policy> policies =
        (List<Policy>) request.getAttribute("policies");
%>        

<%@page contentType="text/html" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html>
    <head>
        <meta http-equiv="Content-Type" content="text/html; charset=UTF-8">
        <title>Payment Page</title>
    </head>
    <body>
        <h2>Payment Management</h2>

<form action="PaymentServlet" method="post">
    
    <%
if (editPayment != null) {
%>

<input type="hidden"
       name="payment_id"
       value="<%=editPayment.getPaymentId()%>">

<%
}
%>

    Policy Number:<br>

<%
if (editPayment != null) {
%>

<!-- EDIT MODE: show text only -->
<input type="text"
       value="<%= editPayment.getPolicyNumber() %>"
       disabled>

<!-- hidden field to still send policy_id -->
<input type="hidden"
       name="policy_id"
       value="<%= editPayment.getPolicyId() %>">

<%
} else {
%>

<!-- ADD MODE: dropdown -->
<select name="policy_id" required>

    <option value="">--Select Policy--</option>
<% if (policies != null) {
        for (Policy policy : policies) {
    %>

    <option value="<%=policy.getPolicyId()%>">
        <%=policy.getPolicyNumber()%>
    </option>

    <%
        }
    }
    %>

</select>

<%
}
%>
<br><br>

Payment Date:
<Payment Date:<br>

<%
if (editPayment != null) {
%>

<input type="date"
       value="<%= editPayment.getPaymentDate() %>"
       disabled>

<input type="hidden"
       name="payment_date"
       value="<%= editPayment.getPaymentDate() %>">

<%
} else {
%>

<input type="date"
       name="payment_date"
       required>

<%
}
%>

<br><br>

Payment Amount:
<input type="number"
       step="0.01"
       min="0"
       name="payment_amount"
       value="<%= (editPayment != null)
                 ? editPayment.getPaymentAmount()
                 : "" %>"
       required>

<br><br>

Payment Mode:
<select name="payment_mode" required>

<option value="Cash"
<%= (editPayment != null &&
     "Cash".equals(editPayment.getPaymentMode()))
     ? "selected" : "" %>>
Cash
</option>

<option value="UPI"
<%= (editPayment != null &&
     "UPI".equals(editPayment.getPaymentMode()))
     ? "selected" : "" %>>
UPI
</option>

<option value="Cheque"
<%= (editPayment != null &&
     "Cheque".equals(editPayment.getPaymentMode()))
     ? "selected" : "" %>>
Cheque
</option>

<option value="Bank Transfer"
<%= (editPayment != null &&
     "Bank Transfer".equals(editPayment.getPaymentMode()))
     ? "selected" : "" %>>
Bank Transfer
</option>

</select>

<br><br>

Payment Status:
<select name="payment_status" required>

<option value="Successful"
<%= (editPayment != null &&
     "Successful".equals(editPayment.getPaymentStatus()))
     ? "selected" : "" %>>
Successful
</option>

<option value="Pending"
<%= (editPayment != null &&
     "Pending".equals(editPayment.getPaymentStatus()))
     ? "selected" : "" %>>
Pending
</option>

<option value="Failed"
<%= (editPayment != null &&
     "Failed".equals(editPayment.getPaymentStatus()))
     ? "selected" : "" %>>
Failed
</option>

</select>

<br><br>

Remark:
<input type="text"
       name="remark"
       value="<%= (editPayment != null)
                 ? editPayment.getRemark()
                 : "" %>">

<br><br>

<button type="submit"
        name="<%= (editPayment != null) ? "update" : "insert" %>">

    <%= (editPayment != null)
            ? "Update Payment"
            : "Add Payment" %>

</button>

</form>


<hr>

<h2>Payment List</h2>

<table border="1">

<tr>
    <th>Payment ID</th>
    <th>Policy Number</th>
    <th>Client Name</th>
    <th>Payment Date</th>
    <th>Amount</th>
    <th>Mode</th>
    <th>Status</th>
    <th>Remark</th>
    <th>Action</th>
</tr>

<%
List<Payment> payments =
        (List<Payment>) request.getAttribute("payments");

if (payments != null) {

    for (Payment payment : payments) {
%>

<tr>

    <td><%=payment.getPaymentId()%></td>

    <td><%=payment.getPolicyNumber()%></td>

    <td><%=payment.getClientName()%></td>

    <td><%=payment.getPaymentDate()%></td>

    <td><%=payment.getPaymentAmount()%></td>

    <td><%=payment.getPaymentMode()%></td>

    <td><%=payment.getPaymentStatus()%></td>

    <td><%=payment.getRemark()%></td>
    
    <td>
    <a href="PaymentServlet?editId=<%=payment.getPaymentId()%>">
        Edit
    </a>
</td>

</tr>

<%
    }
}
%>

</table>
    </body>
</html>
