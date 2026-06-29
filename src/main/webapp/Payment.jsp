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
    <<head>

<meta charset="UTF-8">

<title>Payment Management</title>

<style>

body{

font-family:Arial,sans-serif;

background:#f4f6f9;

margin:0;

padding:30px;

}

.container{

width:95%;

margin:auto;

}

.form-card{

background:white;

padding:30px;

border-radius:12px;

box-shadow:
0 2px 8px rgba(0,0,0,0.1);

margin-bottom:30px;

}

.table-card{

background:white;

padding:25px;

border-radius:12px;

box-shadow:
0 2px 8px rgba(0,0,0,0.1);

}

h2{

text-align:center;

color:#333;

margin-bottom:25px;

}

.form-group{

margin-bottom:18px;

}

label{

font-weight:bold;

display:block;

margin-bottom:8px;

color:#444;

}

input,
select{

width:100%;

padding:12px;

border:1px solid #ccc;

border-radius:8px;

font-size:14px;

box-sizing:border-box;

}

button{

background:#007bff;

color:white;

border:none;

padding:14px;

width:100%;

border-radius:8px;

font-size:16px;

font-weight:bold;

cursor:pointer;

}

button:hover{

background:#0056b3;

transition:0.3s;

}

table{

width:100%;

border-collapse:collapse;

margin-top:15px;

}

th{

background:#007bff;

color:white;

padding:12px;

}

td{

padding:12px;

text-align:center;

border-bottom:1px solid #ddd;

}

tr:hover{

background:#f1f1f1;

}

.edit-btn{

background:#28a745;

color:white;

padding:8px 14px;

border-radius:6px;

text-decoration:none;

font-size:14px;

}

.edit-btn:hover{

background:#218838;

}

hr{

border:none;

height:1px;

background:#ddd;

margin:30px 0;

}

</style>

</head>
    <body>

<div class="container">

<div class="form-card">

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

 <div class="form-group">

<label> Policy Number </label>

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
</div>

 <div class="form-group">

<label> Payment Date </label>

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

 </div>

 <div class="form-group">

<label> Payment Amount </label>

<input type="number"
       step="0.01"
       min="0"
       name="payment_amount"
       value="<%= (editPayment != null)
                 ? editPayment.getPaymentAmount()
                 : "" %>"
       required>

 </div>

 <div class="form-group">

<label> Payment Mode </label>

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

 </div>

 <div class="form-group">

<label> Payment Status </label>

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

</div>

 <div class="form-group">

<label> Remark </label>

<input type="text"
       name="remark"
       value="<%= (editPayment != null)
                 ? editPayment.getRemark()
                 : "" %>">

 </div>

<button type="submit"
        name="<%= (editPayment != null) ? "update" : "insert" %>">

    <%= (editPayment != null)
            ? "Update Payment"
            : "Add Payment" %>

</button>

</form>


</div>

<div class="table-card">

<h2>

Payment List

</h2>

<table>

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

    <td> &#8377; <%=payment.getPaymentAmount()%></td>

    <td><%=payment.getPaymentMode()%></td>

    <td><%=payment.getPaymentStatus()%></td>

    <td><%=payment.getRemark()%></td>
    
    <td>
    <a class="edit-btn"
    href="PaymentServlet?editId=<%=payment.getPaymentId()%>">
    Edit
    </a>
</td>

</tr>

<%
    }
}
%>

</table>

</div>

</div>

    </body>
</html>
