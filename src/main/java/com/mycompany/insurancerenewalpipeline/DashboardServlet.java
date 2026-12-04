package com.mycompany.insurancerenewalpipeline;

import jakarta.servlet.RequestDispatcher;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;

/**
 * Controller for Operational Dashboard:
 * Gathers live operational database statistics from insurance_db.
 */
@WebServlet(name = "DashboardServlet", urlPatterns = {"/DashboardServlet"})
public class DashboardServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        Connection con = null;
        Statement st = null;
        ResultSet rs = null;

        try {
            con = DBConnection.getOperationalConnection();
            st = con.createStatement();

            // Total Clients & Active / Inactive breakdown
            rs = st.executeQuery("SELECT COUNT(*), "
                    + "SUM(CASE WHEN status = 'ACTIVE' THEN 1 ELSE 0 END), "
                    + "SUM(CASE WHEN status = 'INACTIVE' THEN 1 ELSE 0 END) FROM Client");
            if (rs.next()) {
                request.setAttribute("totalClients", rs.getInt(1));
                request.setAttribute("activeClients", rs.getInt(2));
                request.setAttribute("inactiveClients", rs.getInt(3));
            }
            rs.close();

            // Total Policies & Status breakdown
            rs = st.executeQuery("SELECT COUNT(*), "
                    + "SUM(CASE WHEN policy_status = 'ACTIVE' THEN 1 ELSE 0 END), "
                    + "SUM(CASE WHEN policy_status = 'EXPIRED' THEN 1 ELSE 0 END), "
                    + "SUM(CASE WHEN policy_status = 'RENEWED' THEN 1 ELSE 0 END), "
                    + "SUM(CASE WHEN policy_status = 'CANCELLED' THEN 1 ELSE 0 END) FROM Policy");
            if (rs.next()) {
                request.setAttribute("totalPolicies", rs.getInt(1));
                request.setAttribute("activePolicies", rs.getInt(2));
                request.setAttribute("expiredPolicies", rs.getInt(3));
                request.setAttribute("renewedPolicies", rs.getInt(4));
                request.setAttribute("cancelledPolicies", rs.getInt(5));
            }
            rs.close();

            // Expiring in 7 Days and 30 Days
            rs = st.executeQuery("SELECT "
                    + "SUM(CASE WHEN expiry_date BETWEEN CURDATE() AND DATE_ADD(CURDATE(), INTERVAL 7 DAY) AND policy_status = 'ACTIVE' THEN 1 ELSE 0 END), "
                    + "SUM(CASE WHEN expiry_date BETWEEN CURDATE() AND DATE_ADD(CURDATE(), INTERVAL 30 DAY) AND policy_status = 'ACTIVE' THEN 1 ELSE 0 END) "
                    + "FROM Policy");
            if (rs.next()) {
                request.setAttribute("expiring7Days", rs.getInt(1));
                request.setAttribute("expiringPolicies", rs.getInt(2));
            }
            rs.close();

            // Payments Summary: Total, Completed amount, Void/Reversed count
            rs = st.executeQuery("SELECT COUNT(*), "
                    + "IFNULL(SUM(CASE WHEN payment_status = 'COMPLETED' THEN payment_amount ELSE 0 END), 0), "
                    + "SUM(CASE WHEN payment_status IN ('VOID', 'REVERSED') THEN 1 ELSE 0 END) "
                    + "FROM Payment");
            if (rs.next()) {
                request.setAttribute("totalPayments", rs.getInt(1));
                request.setAttribute("premiumCollected", rs.getDouble(2));
                request.setAttribute("voidReversedCount", rs.getInt(3));
            }
            rs.close();

            // Recent 5 Policies
            List<Policy> recentPolicies = new ArrayList<>();
            rs = st.executeQuery("SELECT p.*, c.client_name FROM Policy p "
                    + "JOIN Client c ON p.client_id = c.client_id "
                    + "ORDER BY p.policy_id DESC LIMIT 5");
            while (rs.next()) {
                Policy p = new Policy();
                p.setPolicyId(rs.getInt("policy_id"));
                p.setPolicyNumber(rs.getString("policy_number"));
                p.setClientName(rs.getString("client_name"));
                p.setPolicyType(rs.getString("policy_type"));
                p.setPremiumAmount(rs.getDouble("premium_amount"));
                p.setExpiryDate(rs.getString("expiry_date"));
                p.setPolicyStatus(rs.getString("policy_status"));
                recentPolicies.add(p);
            }
            request.setAttribute("recentPolicies", recentPolicies);
            rs.close();

            // Forward to Dashboard.jsp
            RequestDispatcher rd = request.getRequestDispatcher("Dashboard.jsp");
            rd.forward(request, response);

        } catch (Exception e) {
            e.printStackTrace();
            request.setAttribute("error", "Database connection or query failed: " + e.getMessage());
            request.getRequestDispatcher("Dashboard.jsp").forward(request, response);
        } finally {
            DBConnection.closeQuietly(rs);
            DBConnection.closeQuietly(st);
            DBConnection.closeQuietly(con);
        }
    }
}