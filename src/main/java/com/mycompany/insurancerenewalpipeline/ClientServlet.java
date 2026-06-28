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

    // ================= VIEW + EDIT =================
    @Override
    protected void doGet(HttpServletRequest request,
                         HttpServletResponse response)
            throws ServletException, IOException {

        response.setContentType("text/html");
        PrintWriter out = response.getWriter();

        String editId = request.getParameter("editId");

        try {
            Class.forName("com.mysql.cj.jdbc.Driver");

            Connection con = DriverManager.getConnection(
                    "jdbc:mysql://localhost:3306/Insurance_db",
                    "root",
                    "2003"
            );

            // ================= EDIT FORM =================
            if (editId != null) {

                int id = Integer.parseInt(editId);

                PreparedStatement ps = con.prepareStatement(
                        "SELECT * FROM Client WHERE client_id=?"
                );

                ps.setInt(1, id);
                ResultSet rs = ps.executeQuery();

                if (rs.next()) {

                    out.println("<h2>Edit Client</h2>");
                    out.println("<form method='post' action='ClientServlet'>");

                    out.println("<input type='hidden' name='id' value='" + id + "'/>");
                    
                    out.println("Client ID: <input type='text' value='" +
                            rs.getInt("client_id") + "' disabled/><br><br>");

                    out.println("Name: <input name='name' value='" +
                            rs.getString("client_name") + "'/><br><br>");
                    
                    out.println("Date of Birth: <input type='date' name='dob' value='" +
                            rs.getString("dob") + "'/><br><br>");

                    out.println("Mobile: <input name='mobile' value='" +
                            rs.getString("mobile_no") + "'/><br><br>");

                    out.println("Email: <input name='email' value='" +
                            rs.getString("email") + "'/><br><br>");
                    
                    out.println("Join Date: <input type='date' value='" +
                            rs.getDate("join_date") + "' disabled/><br><br>");
                    
                    out.println("Address: <input name='address' value='" +
                            rs.getString("address") + "'/><br><br>");

                    out.println("City: <input name='city' value='" +
                            rs.getString("city") + "'/><br><br>");
                    
                    out.println("Nominee: <input name='nominee' value='" +
                            rs.getString("nominee") + "'/><br><br>");

                    out.println("Nominee Relation: <input name='nominee_relation' value='" +
                            rs.getString("nominee_relation") + "'/><br><br>");

                    out.println("<button type='submit' name='update'>Update</button>");

                    out.println("</form>");
                }

                con.close();
                return;
            }

            // ================= CLIENT LIST =================
            PreparedStatement ps = con.prepareStatement("SELECT * FROM Client");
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
                    + "<th>Join Date</th>"
                    + "<th>Nominee</th>"
                    + "<th>Relation</th>"
                    + "<th>Action</th>"
                    + "</tr>");

            while (rs.next()) {

                out.println("<tr>");

                out.println("<td>" + rs.getInt("client_id") + "</td>");
                out.println("<td>" + rs.getString("client_name") + "</td>");
                out.println("<td>" + rs.getDate("DOB") + "</td>");
                out.println("<td>" + rs.getString("mobile_no") + "</td>");
                out.println("<td>" + rs.getString("email") + "</td>");
                out.println("<td>" + rs.getString("city") + "</td>");
                out.println("<td>" + rs.getDate("join_date") + "</td>");
                out.println("<td>" + rs.getString("nominee") + "</td>");
                out.println("<td>" + rs.getString("nominee_relation") + "</td>");

                out.println("<td><a href='ClientServlet?editId="
                        + rs.getInt("client_id") + "'>Edit</a></td>");

                out.println("</tr>");
            }

            out.println("</table>");

            con.close();

        } catch (Exception e) {
            out.println("<h3>Error: " + e.getMessage() + "</h3>");
        }
    }

    // ================= INSERT + UPDATE =================
    @Override
    protected void doPost(HttpServletRequest request,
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

            // ================= UPDATE =================
            if (request.getParameter("update") != null) {

                int id = Integer.parseInt(request.getParameter("id"));
                String name = request.getParameter("name");
                String dob = request.getParameter("dob");
                String mobile = request.getParameter("mobile");
                String email = request.getParameter("email");
                String join_date = request.getParameter("join_date");
                String address = request.getParameter("address");
                String city = request.getParameter("city");
                String nominee = request.getParameter("nominee");
                String relation = request.getParameter("nominee_relation");
               
                PreparedStatement ps = con.prepareStatement(
                        "UPDATE Client SET client_name=?, dob=?, mobile_no=?, email=?, address=?, city=?, nominee=?, nominee_relation=? WHERE client_id=?"
                );

                ps.setString(1, name);
                ps.setDate(2, Date.valueOf(dob));
                ps.setString(3, mobile);
                ps.setString(4, email);
                ps.setString(5, address);
                ps.setString(6, city);
                ps.setString(7, nominee);
                ps.setString(8, relation);
                ps.setInt(9, id);

                int i = ps.executeUpdate();

                if (i > 0) {
                    out.println("<h3 style='color:green;'>Client Updated Successfully</h3>");
                } else {
                    out.println("<h3 style='color:red;'>Update Failed</h3>");
                }

                con.close();
                return;
            }

            // ================= INSERT =================
            String name = request.getParameter("client_name");
            String dob = request.getParameter("dob");
            String mobile = request.getParameter("mobile_no");
            String email = request.getParameter("email");
            String address = request.getParameter("address");
            String city = request.getParameter("city");
            String nominee = request.getParameter("nominee");
            String relation = request.getParameter("nominee_relation");

            PreparedStatement ps = con.prepareStatement(
                    "INSERT INTO Client " +
                    "(client_name, DOB, mobile_no, email, address, city, join_date, nominee, nominee_relation) " +
                    "VALUES (?, ?, ?, ?, ?, ?, CURDATE(), ?, ?)"
            );

            ps.setString(1, name);
            ps.setString(2, dob);
            ps.setString(3, mobile);
            ps.setString(4, email);
            ps.setString(5, address);
            ps.setString(6, city);
            ps.setString(7, nominee);
            ps.setString(8, relation);

            int i = ps.executeUpdate();

            if (i > 0) {
                out.println("<h3 style='color:green;'>Client Added Successfully</h3>");
            } else {
                out.println("<h3 style='color:red;'>Insert Failed</h3>");
            }

            con.close();

        } catch (Exception e) {
            out.println("<h3 style='color:red;'>Error: " + e.getMessage() + "</h3>");
        }
    }
}