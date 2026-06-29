/*
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
 * Click nbfs://nbhost/SystemFileSystem/Templates/JSP_Servlet/Servlet.java to edit this template
 */
package com.mycompany.insurancerenewalpipeline;

import java.sql.*;
import java.io.IOException;
import java.io.PrintWriter;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

/**
 *
 * @author SHIVAM
 */



@WebServlet(name = "LoginServlet", urlPatterns = {"/LoginServlet"})
public class LoginServlet extends HttpServlet {

    /**
     * Processes requests for both HTTP <code>GET</code> and <code>POST</code>
     * methods.
     *
     * @param request servlet request
     * @param response servlet response
     * @throws ServletException if a servlet-specific error occurs
     * @throws IOException if an I/O error occurs
     */
@Override
protected void doGet(HttpServletRequest request,
                     HttpServletResponse response)

throws ServletException, IOException {

response.sendRedirect("login.html");

}

@Override
protected void doPost(HttpServletRequest request,
                      HttpServletResponse response)

throws ServletException, IOException {

String username =
request.getParameter("user");

String password =
request.getParameter("pass");

try{

Class.forName(
"com.mysql.cj.jdbc.Driver");

Connection con =

DriverManager.getConnection(

"jdbc:mysql://localhost:3306/Insurance_db",

"root",

"2003");

PreparedStatement ps =

con.prepareStatement(

"SELECT * FROM admin " +

"WHERE username=? " +

"AND userpass=?");

ps.setString(1, username);

ps.setString(2, password);

ResultSet rs =
ps.executeQuery();

if(rs.next()){

response.sendRedirect(

"DashboardServlet");

}
else{

response.getWriter().println(

"Invalid Username or Password");

}

con.close();

}
catch(Exception e){

e.printStackTrace();

}

}

}