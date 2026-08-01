<%-- 
    Document   : Policy
    Created on : 15-Jun-2026, 11:52:28 pm
    Author     : SHIVAM
--%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.util.List"%>
<%@page import="com.mycompany.insurancerenewalpipeline.model.Client"%>
<%@page import="com.mycompany.insurancerenewalpipeline.model.Policy"%>

<%
Policy editPolicy =
        (Policy) request.getAttribute("editPolicy");

List<Client> clients =
        (List<Client>) request.getAttribute("clients");

List<Policy> policies =
        (List<Policy>) request.getAttribute("policies");
%>

<!DOCTYPE html>
<html>
<head>

<meta charset="UTF-8">

<title>Policy Management</title>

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

<%
if (editPolicy != null) {
%>

<h2>Edit Policy</h2>

<%
} else {
%>

<h2>Add New Policy</h2>

<%
}
%>

<form action="PolicyServlet" method="post">

<%
if (editPolicy != null) {
%>

<input type="hidden"
       name="policy_id"
       value="<%=editPolicy.getPolicyId()%>">

<%
}
%>

    <div class="form-group">

<label>

Client Name

</label>

<%
if (editPolicy != null) {
%>

<input type="text"
       value="<%= editPolicy.getClientName() %>"
       disabled>

<br><br>

<input type="hidden"
       name="client_id"
       value="<%= editPolicy.getClientId() %>">

<%
} else {
%>

<select name="client_id" required>

    <option value="">--Select Client--</option>

    <%
    if (clients != null) {
        for (Client client : clients) {
    %>

    <option value="<%=client.getClientId()%>">
        <%=client.getClientName()%>
    </option>
 <%            
     }
     }
    %>
</select>    
    <br><br>
    
    <%
}
%>

    </div>

<div class="form-group">

<label>Old Policy ID (Renewal Only)</label>

<input type="number"
       name="old_policy_id"
       min="1"
       placeholder="Leave blank for new policy"
       value="<%= (editPolicy != null && editPolicy.getOldPolicyId() != 0)
                    ? editPolicy.getOldPolicyId()
                    : "" %>"
       <%= (editPolicy != null) ? "disabled" : "" %>>

<%
if (editPolicy != null) {
%>

<input type="hidden"
       name="old_policy_id"
       value="<%= editPolicy.getOldPolicyId() %>">

<%
}
%>

</div>
    
    <div class="form-group">

<label>

Policy Number

</label>
    <input type="text"
       name="policy_number"
       value="<%= (editPolicy != null) ? editPolicy.getPolicyNumber() : "" %>"
       <%= (editPolicy != null) ? "disabled" : "" %>
       required>
    
    <%
if (editPolicy != null) {
%>

<input type="hidden"
       name="policy_number"
       value="<%= editPolicy.getPolicyNumber() %>">

<%
}
%>

    </div>

    <div class="form-group">

<label> Policy Type </label>

    <select name="policy_type"
        <%= (editPolicy != null) ? "disabled" : "" %>
        required>
        <option value="Life"
    <%= (editPolicy != null &&
         "Life".equals(editPolicy.getPolicyType()))
         ? "selected" : "" %>>
    Life
</option>

<option value="Health"
    <%= (editPolicy != null &&
         "Health".equals(editPolicy.getPolicyType()))
         ? "selected" : "" %>>
    Health
</option>

<option value="Term"
    <%= (editPolicy != null &&
         "Term".equals(editPolicy.getPolicyType()))
         ? "selected" : "" %>>
    Term
</option>

<option value="Vehicle"
    <%= (editPolicy != null &&
         "Vehicle".equals(editPolicy.getPolicyType()))
         ? "selected" : "" %>>
    Vehicle
</option>
    </select>
    
    </div>

    <div class="form-group">

<label>

Premium Amount

</label>

    <input type="number"
       step="0.01"
       min="0"
       name="premium_amount"
       value="<%= (editPolicy != null) ? editPolicy.getPremiumAmount() : "" %>"
       required>

    </div>

    <div class="form-group">

<label>

Premium Frequency

</label>

    <select name="premium_frequency" required>

    <option value="Monthly"
        <%= (editPolicy != null &&
             "Monthly".equals(editPolicy.getPremiumFrequency()))
             ? "selected" : "" %>>
        Monthly
    </option>

    <option value="Quarterly"
        <%= (editPolicy != null &&
             "Quarterly".equals(editPolicy.getPremiumFrequency()))
             ? "selected" : "" %>>
        Quarterly
    </option>

    <option value="Half-Yearly"
        <%= (editPolicy != null &&
             "Half-Yearly".equals(editPolicy.getPremiumFrequency()))
             ? "selected" : "" %>>
        Half-Yearly
    </option>

    <option value="Yearly"
        <%= (editPolicy != null &&
             "Yearly".equals(editPolicy.getPremiumFrequency()))
             ? "selected" : "" %>>
        Yearly
    </option>

</select>
        </div>

    <div class="form-group">

<label>

Start Date

</label>

    <input type="date"
       name="start_date"
       value="<%= (editPolicy != null)
                   ? editPolicy.getStartDate()
                   : "" %>"
      <%= (editPolicy != null) ? "disabled" : "" %>
       required>
    
    <%
if(editPolicy != null){
%>

<input type="hidden"
       name="start_date"
       value="<%= editPolicy.getStartDate() %>">

<%
}
%>

    </div>

  <div class="form-group">

<label>

Expiry Date

</label>

    <input type="date"
       name="expiry_date"
       value="<%= (editPolicy != null) ? editPolicy.getExpiryDate() : "" %>"
       required>
  </div>

   <div class="form-group">

<label>Policy Status</label>

<select name="policy_status" required>

    <option value="ACTIVE"
        <%= (editPolicy != null &&
             "ACTIVE".equals(editPolicy.getPolicyStatus()))
             ? "selected" : "" %>>
        Active
    </option>

    <option value="RENEWED"
        <%= (editPolicy != null &&
             "RENEWED".equals(editPolicy.getPolicyStatus()))
             ? "selected" : "" %>>
        Renewed
    </option>

    <option value="EXPIRED"
        <%= (editPolicy != null &&
             "EXPIRED".equals(editPolicy.getPolicyStatus()))
             ? "selected" : "" %>>
        Expired
    </option>

    <option value="CANCELLED"
        <%= (editPolicy != null &&
             "CANCELLED".equals(editPolicy.getPolicyStatus()))
             ? "selected" : "" %>>
        Cancelled
    </option>

</select>

</div>
    <button type="submit"
        name="<%= (editPolicy != null) ? "update" : "insert" %>">

    <%= (editPolicy != null)
            ? "Update Policy"
            : "Add Policy" %>

</button>

</form>
            
</div>

<div class="table-card">

<h2>

Policy List

</h2>

<table>

    <tr>
        <th>Policy ID</th>
        <th>Policy Number</th>
        <th>Old Policy ID</th>
        <th>Client Name</th>
        <th>Type</th>
        <th>Premium</th>
        <th>Frequency</th>
        <th>Start Date</th>
        <th>Expiry Date</th>
        <th>Status</th>
        <th>Action</th>
    </tr>

    <%
        if (policies != null) {

            for (Policy policy : policies) {
    %>

    <tr>

        <td><%=policy.getPolicyId()%></td>

        <td><%=policy.getPolicyNumber()%></td>
        
        <td><%=policy.getOldPolicyId()%></td>

        <td><%=policy.getClientName()%></td>

        <td><%=policy.getPolicyType()%></td>

        <td> &#8377; <%=policy.getPremiumAmount()%> </td>

        <td><%=policy.getPremiumFrequency()%></td>

        <td><%=policy.getStartDate()%></td>

        <td><%=policy.getExpiryDate()%></td>

        <td><%=policy.getPolicyStatus()%></td>
        
        <td>
        <a class="edit-btn"

        href="PolicyServlet?editId=<%=policy.getPolicyId()%>">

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
