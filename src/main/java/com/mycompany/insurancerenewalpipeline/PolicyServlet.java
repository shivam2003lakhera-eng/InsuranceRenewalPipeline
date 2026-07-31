/*
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
 * Click nbfs://nbhost/SystemFileSystem/Templates/JSP_Servlet/Servlet.java to edit this template
 */
package com.mycompany.insurancerenewalpipeline;

import com.mycompany.insurancerenewalpipeline.model.Policy;
import com.mycompany.insurancerenewalpipeline.model.Client;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

import java.io.IOException;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;

@WebServlet(name = "PolicyServlet", urlPatterns = {"/PolicyServlet"})
public class PolicyServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request,
                         HttpServletResponse response)
            throws ServletException, IOException {

        List<Client> clientList = new ArrayList<>();
        List<Policy> policyList = new ArrayList<>();
        
        Policy editPolicy = null;

        String editId = request.getParameter("editId");

        try {
            Class.forName("com.mysql.cj.jdbc.Driver");

            Connection con = DriverManager.getConnection(
                    "jdbc:mysql://localhost:3306/Insurance_db",
                    "root",
                    "2003"
            );

            /*
             * Fetch Clients
             */
            String clientSql =
                    "SELECT client_id, client_name " +
                    "FROM Client " +
                    "ORDER BY client_name";

            PreparedStatement cps = con.prepareStatement(clientSql);

            ResultSet crs = cps.executeQuery();

            while (crs.next()) {

                Client client = new Client();

                client.setClientId(crs.getInt("client_id"));
                client.setClientName(crs.getString("client_name"));

                clientList.add(client);
            }
            
            if (editId != null) {

            String editSql =
            "SELECT p.*, c.client_name " +
            "FROM Policy p " +
            "JOIN Client c " +
            "ON p.client_id = c.client_id " +
            "WHERE p.policy_id=?";

    PreparedStatement eps =
            con.prepareStatement(editSql);

    eps.setInt(1, Integer.parseInt(editId));

    ResultSet ers = eps.executeQuery();

    if (ers.next()) {

        editPolicy = new Policy();

        editPolicy.setPolicyId(
                ers.getInt("policy_id"));

        editPolicy.setPolicyNumber(
                ers.getString("policy_number"));

        editPolicy.setClientId(
                ers.getInt("client_id"));

        editPolicy.setClientName(
                ers.getString("client_name"));

        editPolicy.setPolicyType(
                ers.getString("policy_type"));

        editPolicy.setPremiumAmount(
                ers.getDouble("premium_amount"));

        editPolicy.setPremiumFrequency(
                ers.getString("premium_frequency"));

        editPolicy.setStartDate(
                ers.getString("start_date"));

        editPolicy.setExpiryDate(
                ers.getString("expiry_date"));

        editPolicy.setPolicyStatus(
                ers.getString("policy_status"));
    }
}

            /*
             * Fetch Policies
             */
            String policySql =
                    "SELECT p.*, c.client_name " +
                    "FROM Policy p " +
                    "JOIN Client c " +
                    "ON p.client_id = c.client_id " +
                    "ORDER BY p.policy_id";

            PreparedStatement pps = con.prepareStatement(policySql);

            ResultSet prs = pps.executeQuery();

            while (prs.next()) {

                Policy policy = new Policy();

                policy.setPolicyId(
                        prs.getInt("policy_id"));

                policy.setPolicyNumber(
                        prs.getString("policy_number"));

                policy.setClientId(
                        prs.getInt("client_id"));

                policy.setClientName(
                        prs.getString("client_name"));

                policy.setPolicyType(
                        prs.getString("policy_type"));

                policy.setPremiumAmount(
                        prs.getDouble("premium_amount"));

                policy.setPremiumFrequency(
                        prs.getString("premium_frequency"));

                policy.setStartDate(
                        prs.getString("start_date"));

                policy.setExpiryDate(
                        prs.getString("expiry_date"));

                policy.setPolicyStatus(
                        prs.getString("policy_status"));

                policyList.add(policy);
            }

            con.close();

        } catch (Exception e) {
            e.printStackTrace();
        }

        request.setAttribute("clients", clientList);
        request.setAttribute("policies", policyList);
        
        request.setAttribute("editPolicy", editPolicy);

        request.getRequestDispatcher("Policy.jsp")
               .forward(request, response);
    }
    
        @Override
        protected void doPost(HttpServletRequest request,
                      HttpServletResponse response)
        throws ServletException, IOException {

    try {

        Class.forName("com.mysql.cj.jdbc.Driver");

        Connection con = DriverManager.getConnection(
                "jdbc:mysql://localhost:3306/Insurance_db",
                "root",
                "2003"
        );
        
        if (request.getParameter("update") != null) {

    int policyId = Integer.parseInt(
            request.getParameter("policy_id"));

    double premiumAmount = Double.parseDouble(
            request.getParameter("premium_amount"));

    String premiumFrequency =
            request.getParameter("premium_frequency");

    String expiryDate =
            request.getParameter("expiry_date");

    String policyStatus =
            request.getParameter("policy_status");

    String sql =
        "UPDATE Policy SET " +
        "premium_amount=?, " +
        "premium_frequency=?, " +
        "expiry_date=?, " +
        "policy_status=? " +
        "WHERE policy_id=?";

    PreparedStatement ps =
            con.prepareStatement(sql);

    ps.setDouble(1, premiumAmount);
    ps.setString(2, premiumFrequency);
    ps.setDate(3, Date.valueOf(expiryDate));
    ps.setString(4, policyStatus);
    ps.setInt(5, policyId);

    ps.executeUpdate();

    con.close();

    response.sendRedirect("PolicyServlet");

    return;
}

        // Get form values
        String policyNumber = request.getParameter("policy_number");

        int clientId = Integer.parseInt(
                request.getParameter("client_id"));

        String policyType = request.getParameter("policy_type");

        double premiumAmount = Double.parseDouble(
                request.getParameter("premium_amount"));

        String premiumFrequency =
                request.getParameter("premium_frequency");

        String startDate = request.getParameter("start_date");

        String expiryDate = request.getParameter("expiry_date");

        String policyStatus = request.getParameter("policy_status");

        // Insert query
        String sql =
                "INSERT INTO Policy " +
                "(policy_number, client_id, policy_type, " +
                "start_date, expiry_date, premium_amount, " +
                "premium_frequency, policy_status) " +
                "VALUES (?, ?, ?, ?, ?, ?, ?, ?)";

        PreparedStatement ps = con.prepareStatement(sql);

        ps.setString(1, policyNumber);
        ps.setInt(2, clientId);
        ps.setString(3, policyType);

        /*
         * Convert String → SQL Date
         */
        ps.setDate(4, Date.valueOf(startDate));
        ps.setDate(5, Date.valueOf(expiryDate));

        ps.setDouble(6, premiumAmount);
        ps.setString(7, premiumFrequency);
        ps.setString(8, policyStatus);

        int rows = ps.executeUpdate();

        con.close();

        if (rows > 0) {

            /*
             * Reload page so new policy appears
             */
            response.sendRedirect("PolicyServlet");

        } else {

            response.getWriter().println(
                    "<h3>Policy insertion failed.</h3>");
        }

    } catch (Exception e) {

        response.setContentType("text/html");

        response.getWriter().println(
                "<h3 style='color:red;'>Error: "
                        + e.getMessage()
                        + "</h3>");
    }
}


}
