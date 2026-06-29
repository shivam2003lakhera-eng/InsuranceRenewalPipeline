<%-- 
    Document   : dashboard.jsp
    Created on : 27-Jun-2026, 7:47:57 pm
    Author     : SHIVAM
--%>

<%@page contentType="text/html" pageEncoding="UTF-8"%>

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

.dashboard-title{

text-align:center;

font-size:32px;

font-weight:bold;

color:#333;

margin-top:20px;

}

.navigation{

background:white;

margin:30px;

padding:30px;

border-radius:12px;

box-shadow:
0 2px 8px rgba(0,0,0,0.1);

}

.navigation-title{

text-align:center;

font-size:24px;

font-weight:bold;

color:#333;

margin-bottom:25px;

}

.menu{

display:grid;

grid-template-columns:
repeat(3,1fr);

gap:20px;

}

.menu-card{

background:#007bff;

padding:25px;

border-radius:12px;

text-decoration:none;

text-align:center;

color:white;

transition:0.3s;

}

.menu-card:hover{

background:#0056b3;

transform:translateY(-4px);

}

.menu-card h3{

margin:0;

color:white;

}

.menu-card p{

margin-top:10px;

font-size:14px;

color:#e8e8e8;
}
</style>

</head>

<body>

<h2 class="dashboard-title">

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

</div>


<div class="navigation">

<div class="navigation-title">

Quick Access

</div>

<div class="menu">

<a href="ClientServlet" class="menu-card">

<h3>Clients</h3>

<p>Manage Client Records</p>

</a>


<a href="PolicyServlet" class="menu-card">

<h3>Policies</h3>

<p>Manage Insurance Policies</p>

</a>


<a href="PaymentServlet" class="menu-card">

<h3>Payments</h3>

<p>Manage Payment Records</p>

</a>


<a href="RenewalAnalyticsServlet"
class="menu-card">

<h3>Analytics</h3>

<p>Renewal Analysis</p>

</a>


<a href="ReportServlet"
class="menu-card">

<h3>Reports</h3>

<p>Reports & Insights</p>

</a>


<a href="SearchServlet"
class="menu-card">

<h3>Search</h3>

<p>Search Policies</p>

</a>

</div>

</div>

</body>

</html>
