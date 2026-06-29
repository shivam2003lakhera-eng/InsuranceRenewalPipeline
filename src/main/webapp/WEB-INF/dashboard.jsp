<%-- 
    Document   : dashboard.jsp
    Created on : 27-Jun-2026, 7:47:57 pm
    Author     : SHIVAM
--%>

<%@page contentType="text/html"
pageEncoding="UTF-8"%>

<!DOCTYPE html>

<html>

<head>

<title>Dashboard</title>

<style>

body{

font-family:Arial;

background:#f4f6f9;

}

.container{

display:grid;

grid-template-columns:
repeat(3,1fr);

gap:20px;

padding:30px;

}

.card{

background:white;

padding:25px;

border-radius:10px;

box-shadow:

0 2px 8px rgba(0,0,0,0.1);

text-align:center;

}

.number{

font-size:32px;

font-weight:bold;

color:#007bff;

}

.title{

font-size:18px;

margin-top:10px;

}

</style>

</head>

<body>
    
    <h1>Dashboard JSP Loaded</h1>

Clients = ${totalClients}

<h2 align="center">

Insurance Dashboard

</h2>


<div class="container">

<div class="card">

<div class="number">

${totalClients}

</div>

<div class="title">

Total Clients

</div>

</div>



<div class="card">

<div class="number">

${totalPolicies}

</div>

<div class="title">

Total Policies

</div>

</div>



<div class="card">

<div class="number">

${activePolicies}

</div>

<div class="title">

Active Policies

</div>

</div>



<div class="card">

<div class="number">

${expiringPolicies}

</div>

<div class="title">

Expiring Policies

</div>

</div>



<div class="card">

<div class="number">

${totalPayments}

</div>

<div class="title">

Total Payments

</div>

</div>



<div class="card">

<div class="number">

₹ ${premiumCollected}

</div>

<div class="title">

Premium Collected

</div>

</div>

</div>

</body>

</html>
