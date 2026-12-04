package com.mycompany.insurancerenewalpipeline;

import jakarta.servlet.RequestDispatcher;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.ArrayList;
import java.util.List;

/**
 * Controller for Multi-Criteria Policy & Client Search.
 */
@WebServlet(name = "SearchServlet", urlPatterns = {"/SearchServlet"})
public class SearchServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String keyword = request.getParameter("policy_number");
        String policyType = request.getParameter("policy_type");
        String status = request.getParameter("status");

        List<Policy> policies = new ArrayList<>();
        Connection con = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {
            con = DBConnection.getOperationalConnection();

            StringBuilder sql = new StringBuilder(
                    "SELECT p.*, c.client_name FROM Policy p "
                    + "JOIN Client c ON p.client_id = c.client_id WHERE 1=1 ");
            List<Object> params = new ArrayList<>();

            if (keyword != null && !keyword.trim().isEmpty()) {
                sql.append("AND (p.policy_number LIKE ? OR c.client_name LIKE ? OR c.mobile_no LIKE ?) ");
                String kw = "%" + keyword.trim() + "%";
                params.add(kw);
                params.add(kw);
                params.add(kw);
            }

            if (policyType != null && !policyType.trim().isEmpty() && !policyType.equalsIgnoreCase("ALL")) {
                sql.append("AND p.policy_type = ? ");
                params.add(policyType.trim());
            }

            if (status != null && !status.trim().isEmpty() && !status.equalsIgnoreCase("ALL")) {
                sql.append("AND p.policy_status = ? ");
                params.add(status.trim().toUpperCase());
            }

            sql.append("ORDER BY p.policy_id DESC");

            ps = con.prepareStatement(sql.toString());
            for (int i = 0; i < params.size(); i++) {
                ps.setObject(i + 1, params.get(i));
            }

            rs = ps.executeQuery();
            while (rs.next()) {
                Policy p = new Policy();
                p.setPolicyId(rs.getInt("policy_id"));
                p.setPolicyNumber(rs.getString("policy_number"));
                p.setClientId(rs.getInt("client_id"));
                p.setClientName(rs.getString("client_name"));
                p.setPolicyType(rs.getString("policy_type"));
                p.setPremiumAmount(rs.getDouble("premium_amount"));
                p.setPremiumFrequency(rs.getString("premium_frequency"));
                p.setStartDate(rs.getString("start_date"));
                p.setExpiryDate(rs.getString("expiry_date"));
                p.setPolicyStatus(rs.getString("policy_status"));

                int parentId = rs.getInt("parent_policy_id");
                if (!rs.wasNull()) {
                    p.setParentPolicyId(parentId);
                }
                policies.add(p);
            }

            request.setAttribute("policies", policies);
            request.setAttribute("keyword", keyword);
            request.setAttribute("policyType", policyType);
            request.setAttribute("status", status);

            RequestDispatcher rd = request.getRequestDispatcher("Search.jsp");
            rd.forward(request, response);

        } catch (Exception e) {
            e.printStackTrace();
            request.setAttribute("error", "Search error: " + e.getMessage());
            request.getRequestDispatcher("Search.jsp").forward(request, response);
        } finally {
            DBConnection.closeQuietly(rs);
            DBConnection.closeQuietly(ps);
            DBConnection.closeQuietly(con);
        }
    }
}