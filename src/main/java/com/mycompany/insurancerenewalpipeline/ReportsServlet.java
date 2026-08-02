/*
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
 * Click nbfs://nbhost/SystemFileSystem/Templates/JSP_Servlet/Servlet.java to edit this template
 */
package com.mycompany.insurancerenewalpipeline;

import com.mycompany.insurancerenewalpipeline.model.Policy;
import java.io.IOException;
import java.sql.*;
import java.util.ArrayList;
import java.sql.Connection;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

@WebServlet("/ReportServlet")
public class ReportsServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request,
            HttpServletResponse response)
            throws ServletException, IOException {

        ArrayList<Policy> policies =
                new ArrayList<>();

        try {

            Class.forName(
                    "com.mysql.cj.jdbc.Driver");

            Connection con =
                    DriverManager.getConnection(

            "jdbc:mysql://localhost:3306/Insurance_db",

            "root",

            "2003");

            String sql =

            "SELECT * " +

            "FROM Policy " +

            "WHERE expiry_date BETWEEN " +

            "CURDATE() " +

            "AND DATE_ADD(CURDATE(), " +

            "INTERVAL 30 DAY) " +

            "ORDER BY expiry_date";

            Statement st =
                    con.createStatement();

            ResultSet rs =
                    st.executeQuery(sql);

            while(rs.next()){

                Policy p =
                        new Policy();

                p.setPolicyId(
                        rs.getInt(
                        "policy_id"));

                p.setPolicyNumber(
                        rs.getString(
                        "policy_number"));

                p.setPolicyType(
                        rs.getString(
                        "policy_type"));

                p.setPremiumAmount(
                        rs.getDouble(
                        "premium_amount"));

                p.setPremiumFrequency(
                        rs.getString(
                        "premium_frequency"));

                p.setExpiryDate(
                        rs.getString(
                        "expiry_date"));
                
                p.setPolicyStatus(
                        rs.getString(
                        "policy_status"));

                policies.add(p);

            }

            request.setAttribute(
                    "policies",
                    policies);

            con.close();

            request.getRequestDispatcher(

            "Reports.jsp")

            .forward(

            request,

            response);

        }

        catch (Exception e) {
               e.printStackTrace();
                response.getWriter().println(e.getMessage());
              }

    }

}