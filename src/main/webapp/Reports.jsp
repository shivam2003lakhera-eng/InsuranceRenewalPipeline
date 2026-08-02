<%-- 
    Document   : Reports
    Created on : 28-Jun-2026, 12:35:06 am
    Author     : SHIVAM
--%>

<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import= "java.util.*"%>

<%@page import= "com.mycompany.insurancerenewalpipeline.Policy"%>
<!DOCTYPE html>
<html>
    <head>
        <meta http-equiv="Content-Type" content="text/html; charset=UTF-8">
        <title>Report</title>
        
 <style>

body{
    font-family: Arial, sans-serif;
    background:#f4f6f9;
    margin:0;
    padding:30px;
}

.container{
    width:90%;
    margin:auto;
}

h2{
    text-align:center;
    color:#333;
    margin-bottom:30px;
}

.report-card{

    background:white;

    padding:25px;

    border-radius:10px;

    box-shadow:
    0 2px 8px rgba(0,0,0,0.1);

}

table{

    width:100%;

    border-collapse:collapse;

}

th{

    background:#007bff;

    color:white;

    padding:14px;

    text-align:center;

}

td{

    padding:12px;

    text-align:center;

    border-bottom:1px solid #ddd;

}

tr:hover{

    background:#f1f1f1;

}

.no-data{

    color:red;

    font-weight:bold;

    padding:20px;

}

.title{

    font-size:24px;

    text-align:center;

    margin-bottom:25px;

    color:#333;

}
.container{

width:95%;

margin:auto;

}

.section{

background:white;

padding:25px;

margin-bottom:30px;

border-radius:12px;

box-shadow:
0 2px 8px rgba(0,0,0,0.1);

}

.section-title{

font-size:24px;

font-weight:bold;

margin-bottom:20px;

color:#333;

border-left:5px solid #007bff;

padding-left:12px;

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

.chart-placeholder{

height:250px;

display:flex;

align-items:center;

justify-content:center;

background:#f8f9fa;

border:2px dashed #007bff;

border-radius:8px;

font-size:22px;

color:#777;

}

</style>

    </head>
 <body>

<div class="container">

<h1 style="text-align:center;
color:#333;
margin-bottom:30px;">

Insurance Reports & Analytics

</h1>


<div class="section">

<div class="section-title">

Expiring Policies Report

</div>

<table>

<tr>

<th>Policy Number</th>

<th>Type</th>

<th>Premium</th>

<th>Frequency</th>

<th>Expiry Date</th>

<th>Status</th>

</tr>

<%
 List<Policy> policies =
(List<Policy>)
request.getAttribute(
"policies");

if(policies != null &&
!policies.isEmpty()){

for(Policy p : policies){

%>

<tr>

<td>

<%=p.getPolicyNumber()%>

</td>

<td>

<%=p.getPolicyType()%>

</td>

<td>

&#8377;
<%=p.getPremiumAmount()%>

</td>

<td>

<%=p.getPremiumFrequency()%>

</td>

<td>

<%=p.getExpiryDate()%>

</td>

<td>

<%=p.getPolicyStatus()%>

</td>

</tr>

<%

}

}

else{

%>

<tr>

<td colspan="6">

No Policies Found

</td>

</tr>

<%

}

%>

</table>

</div>


<div class="section">

<div class="section-title">

Premium Collection Report

</div>

<table>

<tr>

<th>Month</th>

<th>Collected Premium</th>

</tr>

<tr>

<td colspan="2">

Coming in Phase 3

</td>

</tr>

</table>

</div>


<div class="section">

<div class="section-title">

Policy Frequency Report

</div>

<table>

<tr>

<th>Frequency</th>

<th>Total Policies</th>

</tr>

<tr>

<td colspan="2">

Coming in Phase 3

</td>

</tr>

</table>

</div>


<div class="section">

<div class="section-title">

Pending Payments Report

</div>

<table>

<tr>

<th>Payment ID</th>

<th>Policy</th>

<th>Amount</th>

<th>Status</th>

</tr>

<tr>

<td colspan="4">

Coming in Phase 3

</td>

</tr>

</table>

</div>


<div class="section">

<div class="section-title">

Charts (Phase 4)

</div>

<div class="chart-placeholder">

📈 Premium Trend Chart

</div>

<br>

<div class="chart-placeholder">

📊 Policy Distribution Chart

</div>

<br>

<div class="chart-placeholder">

📉 Renewal Forecast Chart

</div>

</div>

</div>

</body>
</html>
