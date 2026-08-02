<%-- 
    Document   : RenewalAnalytics
    Created on : 27-Jun-2026, 9:26:05 pm
    Author     : SHIVAM
--%>

<%@page contentType="text/html" pageEncoding="UTF-8"%>

<!DOCTYPE html>

<html>

<head>

<meta charset="UTF-8">

<title>

Renewal Analytics

</title>

<style>

body{

font-family:Arial,sans-serif;

background:#f4f6f9;

margin:0;

padding:30px;

}

.container{

width:90%;

margin:auto;

}

.title{

text-align:center;

font-size:32px;

font-weight:bold;

color:#333;

margin-bottom:30px;

}

.cards{

display:grid;

grid-template-columns:
repeat(2,1fr);

gap:25px;

}

.card{

background:white;

padding:30px;

border-radius:12px;

box-shadow:

0 2px 8px rgba(0,0,0,0.1);

text-align:center;

}

.number{

font-size:42px;

font-weight:bold;

color:#007bff;

margin-bottom:15px;

}

.label{

font-size:18px;

color:#555;

}

.card:hover{

transform:translateY(-3px);

transition:0.3s;

}

</style>

</head>

<body>

<div class="container">

<div class="title">

Renewal Analytics

</div>

<div class="cards">

<div class="card">

<div class="number">

${expire7}

</div>

<div class="label">

Policies Expiring in 7 Days

</div>

</div>


<div class="card">

<div class="number">

${expire30}

</div>

<div class="label">

Policies Expiring in 30 Days

</div>

</div>

</div>

</div>

</body>

</html>