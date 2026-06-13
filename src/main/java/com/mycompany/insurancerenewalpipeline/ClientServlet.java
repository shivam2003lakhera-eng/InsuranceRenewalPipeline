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

@WebServlet(name = "ClientServlet", urlPatterns = {"/ClientServlet"})
public class ClientServlet extends HttpServlet {
    
    @Override
        protected void doGet(HttpServletRequest request,
        HttpServletResponse response)
        throws ServletException, IOException {

    response.setContentType("text/html");
    PrintWriter out = response.getWriter();

    try {
        Class.forName("com.mysql.cj.jdbc.Driver");

        Connection con = DriverManager.getConnection(
                "jdbc:mysql://localhost:3306/Insurance_db",
                "root",
                "2003"
        );

        String sql = "SELECT * FROM Client";
        PreparedStatement ps = con.prepareStatement(sql);

        ResultSet rs = ps.executeQuery();

        out.println("<h2>Client List</h2>");
        out.println("<table border='1'>");
        out.println("<tr>"
                + "<th>ID</th>"
                + "<th>Name</th>"
                + "<th>DOB</th>"
                + "<th>Mobile</th>"
                + "<th>Email</th>"
                + "<th>City</th>"
                +"<th>Join Date</th>"
                + "<th>Nominee</th>"
                + "<th>Nominee Relation</th>"
                + "</tr>");

        while (rs.next()) {
            out.println("<tr>");
            out.println("<td>" + rs.getInt("client_id") + "</td>");
            out.println("<td>" + rs.getString("client_name") + "</td>");
            out.println("<td>" + rs.getDate("DOB") + "</td>");
            out.println("<td>" + rs.getString("mobile_no") + "</td>");
            out.println("<td>" + rs.getString("email") + "</td>");
            out.println("<td>" + rs.getString("city") + "</td>");
            out.println("<td>" + rs.getString("join_date") + "</td>");
            out.println("<td>" + rs.getString("nominee") + "</td>");
            out.println("<td>" + rs.getString("nominee_relation") + "</td>");            
            out.println("</tr>");
        }

        out.println("</table>");

        con.close();

    } catch (Exception e) {
        out.println("<h3>Error: " + e.getMessage() + "</h3>");
    }
}

    @Override
    protected void doPost(HttpServletRequest request,
            HttpServletResponse response)
            throws ServletException, IOException {

        response.setContentType("text/html");
        PrintWriter out = response.getWriter();

        // 1. Get form data
        String name = request.getParameter("client_name");
        String dob = request.getParameter("dob");
        String mobile = request.getParameter("mobile_no");
        String email = request.getParameter("email");
        String address = request.getParameter("address");
        String city = request.getParameter("city");
        String nominee = request.getParameter("nominee");
        String relation = request.getParameter("nominee_relation");

        // 2. VALIDATION (DATA QUALITY LAYER)

        if (name == null || name.trim().isEmpty() ||
            dob == null || dob.trim().isEmpty() ||
            mobile == null || mobile.trim().isEmpty() ||
            email == null || email.trim().isEmpty() ||
            city == null || city.trim().isEmpty() ||
            nominee == null || nominee.trim().isEmpty() ||
            relation == null || relation.trim().isEmpty()) {

            out.println("<h3 style='color:red;'>All required fields must be filled!</h3>");
            return;
        }

        if (!mobile.matches("\\d{10}")) {
           out.println("<h3 style='color:red;'>Mobile must be exactly 10 digits (no +91 allowed)</h3>");
           return;
        }

        if (!email.contains("@")) {
            out.println("<h3 style='color:red;'>Invalid email format!</h3>");
            return;
        }

        try {
            // 3. DB CONNECTION
            Class.forName("com.mysql.cj.jdbc.Driver");

            Connection con = DriverManager.getConnection(
                    "jdbc:mysql://localhost:3306/Insurance_db",
                    "root",
                    "2003"
            );

            // 4. SQL INSERT QUERY
            String sql = "INSERT INTO Client "
                    + "(client_name, DOB, mobile_no, email, address, city, join_date, nominee, nominee_relation) "
                    + "VALUES (?, ?, ?, ?, ?, ?, CURDATE(), ?, ?)";

            PreparedStatement ps = con.prepareStatement(sql);

            ps.setString(1, name);
            ps.setString(2, dob);
            ps.setString(3, mobile);
            ps.setString(4, email);
            ps.setString(5, address);
            ps.setString(6, city);
            ps.setString(7, nominee);
            ps.setString(8, relation);

            int i = ps.executeUpdate();

            // 5. RESPONSE
            if (i > 0) {
                out.println("<h2 style='color:green;'>Client Added Successfully!</h2>");
            } else {
                out.println("<h2 style='color:red;'>Failed to Add Client</h2>");
            }

            con.close();

        } catch (Exception e) {
            out.println("<h3 style='color:red;'>Error: " + e.getMessage() + "</h3>");
        }
    }
}