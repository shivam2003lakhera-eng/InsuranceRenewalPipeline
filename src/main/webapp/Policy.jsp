<%-- 
    Document   : Policy
    Created on : 15-Jun-2026, 11:52:28 pm
    Author     : SHIVAM
--%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.util.List"%>
<%@page import="com.mycompany.insurancerenewalpipeline.Client"%>
<%@page import="com.mycompany.insurancerenewalpipeline.Policy"%>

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
</head>
<body>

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

    <label>Client Name:</label><br>

<%
if (editPolicy != null) {
%>

<input type="text"
       value="<%= editPolicy.getClientName() %>"
       disabled>

<br><br>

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
    
    <label>Policy Number:</label><br>
    <input type="text"
       name="policy_number"
       value="<%= (editPolicy != null) ? editPolicy.getPolicyNumber() : "" %>"
       <%= (editPolicy != null) ? "disabled" : "" %>
       required>

    <br><br>

    <label>Policy Type:</label><br>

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

    <br><br>

    <label>Premium Amount:</label><br>

    <input type="number"
       step="0.01"
       min="0"
       name="premium_amount"
       value="<%= (editPolicy != null) ? editPolicy.getPremiumAmount() : "" %>"
       required>

    <br><br>

    <label>Premium Frequency:</label><br>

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
    <br><br>

    <label>Start Date:</label><br>

    <input type="date"
       name="start_date"
       value="<%= (editPolicy != null)
                   ? editPolicy.getStartDate()
                   : "" %>"
      <%= (editPolicy != null) ? "disabled" : "" %>
       required>

    <br><br>

    <label>Expiry Date:</label><br>

    <input type="date"
       name="expiry_date"
       value="<%= (editPolicy != null) ? editPolicy.getExpiryDate() : "" %>"
       required>
    <br><br>

    <label>Policy Status:</label><br>

    <select name="policy_status" required>

    <option value="Active"
        <%= (editPolicy != null &&
             "Active".equals(editPolicy.getPolicyStatus()))
             ? "selected" : "" %>>
        Active
    </option>

    <option value="Lapsed"
        <%= (editPolicy != null &&
             "Lapsed".equals(editPolicy.getPolicyStatus()))
             ? "selected" : "" %>>
        Lapsed
    </option>

    <option value="Expired"
        <%= (editPolicy != null &&
             "Expired".equals(editPolicy.getPolicyStatus()))
             ? "selected" : "" %>>
        Expired
    </option>

    <option value="Closed"
        <%= (editPolicy != null &&
             "Closed".equals(editPolicy.getPolicyStatus()))
             ? "selected" : "" %>>
        Closed
    </option>

</select>

    <br><br>

    <button type="submit"
        name="<%= (editPolicy != null) ? "update" : "insert" %>">

    <%= (editPolicy != null)
            ? "Update Policy"
            : "Add Policy" %>

</button>

</form>

<hr>

<h2>Policy List</h2>

<table border="1">

    <tr>
        <th>Policy ID</th>
        <th>Policy Number</th>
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

        <td><%=policy.getClientName()%></td>

        <td><%=policy.getPolicyType()%></td>

        <td><%=policy.getPremiumAmount()%></td>

        <td><%=policy.getPremiumFrequency()%></td>

        <td><%=policy.getStartDate()%></td>

        <td><%=policy.getExpiryDate()%></td>

        <td><%=policy.getPolicyStatus()%></td>
        
        <td>
        <a href="PolicyServlet?editId=<%=policy.getPolicyId()%>">
          Edit </a>
        </td>

    </tr>

    <%
            }
        }
    %>

</table>

</body>
</html>
