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

/**
 *
 * @author SHIVAM
 */
@WebServlet("/RenewalAnalyticsServlet")
public class RenewalAnalyticsServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request,
            HttpServletResponse response)
            throws ServletException, IOException {

        try {

            Class.forName("com.mysql.cj.jdbc.Driver");

            Connection con = DriverManager.getConnection(
                    "jdbc:mysql://localhost:3306/Insurance_db",
                    "root",
                    "2003");

            Statement st = con.createStatement();

            ResultSet rs;

            rs = st.executeQuery(

            "SELECT COUNT(*) " +
            "FROM Policy " +
            "WHERE expiry_date BETWEEN CURDATE() " +
            "AND DATE_ADD(CURDATE(),INTERVAL 7 DAY)"

            );

            rs.next();

            request.setAttribute(
                    "expire7",
                    rs.getInt(1));


            rs = st.executeQuery(

            "SELECT COUNT(*) " +
            "FROM Policy " +
            "WHERE expiry_date BETWEEN CURDATE() " +
            "AND DATE_ADD(CURDATE(),INTERVAL 30 DAY)"

            );

            rs.next();

            request.setAttribute(
                    "expire30",
                    rs.getInt(1));


            con.close();

            request.getRequestDispatcher(
                    "RenewalAnalytics.jsp")
                    .forward(request,response);

        }

        catch (Exception e) {
               e.printStackTrace();
                response.getWriter().println(e.getMessage());
              }

    }

}