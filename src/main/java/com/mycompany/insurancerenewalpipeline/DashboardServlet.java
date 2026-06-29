/*
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
 * Click nbfs://nbhost/SystemFileSystem/Templates/JSP_Servlet/Servlet.java to edit this template
 */
package com.mycompany.insurancerenewalpipeline;

import java.io.IOException;
import java.io.PrintWriter;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.Statement;
import java.sql.ResultSet;
import jakarta.servlet.RequestDispatcher;

@WebServlet("/DashboardServlet")
public class DashboardServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request,
                         HttpServletResponse response)
            throws ServletException, IOException {

        try {
            System.out.println("DashboardServlet called");

            Class.forName("com.mysql.cj.jdbc.Driver");

            Connection con =
                    DriverManager.getConnection(
                    "jdbc:mysql://localhost:3306/Insurance_db",
                    "root",
                    "2003");

            Statement st = con.createStatement();

            ResultSet rs;

            rs = st.executeQuery(
                    "SELECT COUNT(*) FROM Client");

            rs.next();

            request.setAttribute(
                    "totalClients",
                    rs.getInt(1));



            rs = st.executeQuery(
                    "SELECT COUNT(*) FROM Policy");

            rs.next();

            request.setAttribute(
                    "totalPolicies",
                    rs.getInt(1));



            rs = st.executeQuery(
                    "SELECT COUNT(*) " +
                    "FROM Policy " +
                    "WHERE policy_status='Active'");

            rs.next();

            request.setAttribute(
                    "activePolicies",
                    rs.getInt(1));



            rs = st.executeQuery(

              "SELECT COUNT(*) " +

              "FROM Policy " +

              "WHERE expiry_date BETWEEN " +

              "CURDATE() AND " +

              "DATE_ADD(CURDATE(), " +

              "INTERVAL 30 DAY)"

            );

            rs.next();

            request.setAttribute(
                    "expiringPolicies",
                    rs.getInt(1));



            rs = st.executeQuery(
                    "SELECT COUNT(*) " +
                    "FROM Payment");

            rs.next();

            request.setAttribute(
                    "totalPayments",
                    rs.getInt(1));



            rs = st.executeQuery(

                    "SELECT IFNULL(" +

                    "SUM(payment_amount),0) " +

                    "FROM Payment"

            );

            rs.next();

            request.setAttribute(
                    "premiumCollected",
                    rs.getDouble(1));



            con.close();

            RequestDispatcher rd =
                    request.getRequestDispatcher(
                            "Dashboard.jsp");

            rd.forward(request,
                    response);

        }

        catch (Exception e) {
               e.printStackTrace();
                response.getWriter().println(e.getMessage());
              }

    }

}