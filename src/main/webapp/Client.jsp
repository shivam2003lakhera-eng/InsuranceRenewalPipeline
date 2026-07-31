<%-- 
    Document   : Client
    Created on : 29-Jun-2026, 12:29:48 am
    Author     : SHIVAM
--%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>

<%@page import="java.util.List"%>

<%@page import="com.mycompany.insurancerenewalpipeline.model.Client"%>

<%

Client editClient =

(Client)

request.getAttribute(

"editClient");

List<Client> clients =

(List<Client>)

request.getAttribute(

"clients");

%>


<!DOCTYPE html>
<html>

<title>Add Client</title>

<meta charset="UTF-8">

<meta name="viewport"
content="width=device-width, initial-scale=1.0">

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

.main-card{

background:white;

padding:30px;

border-radius:12px;

box-shadow:
0 2px 8px rgba(0,0,0,0.1);

overflow:hidden;

}

.table-container{

overflow-x:auto;

width:100%;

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

white-space:nowrap;

}

td{

padding:12px;

text-align:center;

border-bottom:1px solid #ddd;

white-space:nowrap;

}

tr:hover{

background:#f1f1f1;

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

overflow-x:auto;

}

.table-container{

overflow-x:auto;

width:100%;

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

.success-message{

background:#d4edda;

color:#155724;

padding:15px;

border-radius:8px;

margin-bottom:20px;

border:1px solid #c3e6cb;

font-weight:bold;

text-align:center;

}

</style>

    </head>

   <body>

<div class="container">
    
    <div class="main-card">

<%

if(editClient!=null){

%>

<h2>Edit Client</h2>

<%

}else{

%>

<h2>Add New Client</h2>
<%

String msg =

(String)

request.getAttribute(

"msg");

if(msg!=null){

%>

<div class="success-message">

<%=msg.equals("insert")

?

"Client Added Successfully"

:

"Client Updated Successfully"%>

</div>

<%

}

%>

<%

}

%>

<form action="ClientServlet" method="POST">

<div class="form-group">
    

<%

if(editClient!=null){

%>

<input type="hidden"

name="id"

value="<%=editClient.getClientId()%>">

<%

}

%>

<label>Client Name</label>

<input type="text"

value="<%=editClient!=null ?
editClient.getClientName() : ""%>"

<%=editClient!=null ?
"disabled" : ""%>

name="client_name"

required>

</div>


<div class="form-group">

<label>Date of Birth</label>

<input type="date"

value="<%=editClient!=null ?
editClient.getDob() : ""%>"

<%=editClient!=null ?
"disabled" : ""%>

name="dob"

required>

</div>

<% if(editClient!=null){ %>

<div class="form-group">

<label>Join Date</label>

<input type="date"

value="<%=editClient.getJoinDate()%>"

disabled>

</div>

<% } %>


<div class="form-group">

<label>

Mobile Number

</label>

<input type="tel"

name="<%=editClient!=null?
"mobile":"mobile_no"%>"

value="<%=editClient!=null?
editClient.getMobileNo():
""%>"

required>

</div>


<div class="form-group">

<label>

Email

</label>

<input type="email"

name="email"

value="<%=editClient!=null?
editClient.getEmail():
""%>"

required>

</div>

<div class="form-group">

<label>

Address

</label>

<input type="text"

name="address"

value="<%=editClient!=null?
editClient.getAddress():
""%>"

required>

</div>

<div class="form-group">

<label> City </label>

<input type="text"

name="city"

value="<%=editClient!=null?
editClient.getCity():
""%>"

required>

</div>


<div class="form-group">

<label>

Nominee

</label>

<input type="text"

name="nominee"

value="<%=editClient!=null?
editClient.getNominee():
""%>"

required>

</div>


<div class="form-group">

<label>

Nominee Relation

</label>

<input type="text"

name="nominee_relation"

value="<%=editClient!=null?
editClient.getNomineeRelation():
""%>"

required>

</div>


<button type="submit"

name="<%=editClient!=null?

"update"

:

"insert"%>">

<%=editClient!=null?

"Update Client"

:

"Add Client"%>

</button>

</form>

<br><br>
<h2>

Client List

</h2>

<div class="table-card">

<table>

<tr>

<th>ID</th>

<th>Name</th>

<th>DOB</th>

<th>Mobile</th>

<th>Email</th>

<th>Address</th>

<th>City</th>

<th>Join Date</th>

<th>Nominee</th>

<th>Relation</th>

<th>Action</th>

</tr>

<%

if(clients!=null){

for(Client c:clients){

%>

<tr>

<td>

<%=c.getClientId()%>

</td>

<td>

<%=c.getClientName()%>

</td>

<td>

<%=c.getDob()%>

</td>

<td>

<%=c.getMobileNo()%>

</td>

<td>

<%=c.getEmail()%>

</td>

<td>

<%=c.getAddress()%>

</td>

<td>

<%=c.getCity()%>

</td>

<td>

<%=c.getJoinDate()%>

</td>

<td>

<%=c.getNominee()%>

</td>

<td>

<%=c.getNomineeRelation()%>

</td>

<td>

<a href="ClientServlet?editId=<%=c.getClientId()%>"
   class="edit-btn">

Edit

</a>

</td>

</tr>

<%

}

}

%>
</div>

</div>

</body>

</html>