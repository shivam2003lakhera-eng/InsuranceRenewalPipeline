package com.mycompany.insurancerenewalpipeline;

import jakarta.servlet.RequestDispatcher;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;
import java.sql.*;
import java.time.LocalDate;
import java.util.ArrayList;
import java.util.List;

/**
 * Controller for Policy Management:
 * Add, View, Update, Search, Status Modification, and Policy Renewal.
 * Executes Policy Renewal as an atomic transaction that:
 *  1. Marks the previous policy as 'RENEWED'
 *  2. Creates a new active policy referencing parent_policy_id
 */
@WebServlet(name = "PolicyServlet", urlPatterns = {"/PolicyServlet"})
public class PolicyServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        List<Client> clientList = new ArrayList<>();
        List<Policy> policyList = new ArrayList<>();
        Policy editPolicy = null;
        Policy renewPolicy = null;

        String editId = request.getParameter("editId");
        String renewId = request.getParameter("renewId");
        String cancelId = request.getParameter("cancelId");
        String searchKeyword = request.getParameter("search");
        String statusFilter = request.getParameter("status");

        Connection con = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {
            con = DBConnection.getOperationalConnection();

            // -----------------------------------------------------------------
            // Handle Policy Cancellation (Soft Status Change)
            // -----------------------------------------------------------------
            if (cancelId != null && !cancelId.trim().isEmpty()) {
                handleCancelPolicy(con, Integer.parseInt(cancelId.trim()));
                response.sendRedirect("PolicyServlet?msg=cancelled");
                return;
            }

            // -----------------------------------------------------------------
            // Fetch Active Clients for dropdowns
            // -----------------------------------------------------------------
            String clientSql = "SELECT client_id, client_name FROM Client WHERE status = 'ACTIVE' ORDER BY client_name";
            ps = con.prepareStatement(clientSql);
            rs = ps.executeQuery();
            while (rs.next()) {
                Client client = new Client();
                client.setClientId(rs.getInt("client_id"));
                client.setClientName(rs.getString("client_name"));
                clientList.add(client);
            }
            DBConnection.closeQuietly(rs);
            DBConnection.closeQuietly(ps);

            // -----------------------------------------------------------------
            // Fetch Edit Target
            // -----------------------------------------------------------------
            if (editId != null && !editId.trim().isEmpty()) {
                String editSql = "SELECT p.*, c.client_name FROM Policy p "
                        + "JOIN Client c ON p.client_id = c.client_id WHERE p.policy_id = ?";
                ps = con.prepareStatement(editSql);
                ps.setInt(1, Integer.parseInt(editId.trim()));
                rs = ps.executeQuery();
                if (rs.next()) {
                    editPolicy = mapResultSetToPolicy(rs);
                }
                DBConnection.closeQuietly(rs);
                DBConnection.closeQuietly(ps);
            }

            // -----------------------------------------------------------------
            // Fetch Renewal Target
            // -----------------------------------------------------------------
            if (renewId != null && !renewId.trim().isEmpty()) {
                String renewSql = "SELECT p.*, c.client_name FROM Policy p "
                        + "JOIN Client c ON p.client_id = c.client_id WHERE p.policy_id = ?";
                ps = con.prepareStatement(renewSql);
                ps.setInt(1, Integer.parseInt(renewId.trim()));
                rs = ps.executeQuery();
                if (rs.next()) {
                    renewPolicy = mapResultSetToPolicy(rs);
                }
                DBConnection.closeQuietly(rs);
                DBConnection.closeQuietly(ps);
            }

            // -----------------------------------------------------------------
            // Fetch Policies with Search and Status Filters
            // -----------------------------------------------------------------
            StringBuilder policySql = new StringBuilder(
                    "SELECT p.*, c.client_name FROM Policy p "
                    + "JOIN Client c ON p.client_id = c.client_id WHERE 1=1 ");
            List<Object> params = new ArrayList<>();

            if (searchKeyword != null && !searchKeyword.trim().isEmpty()) {
                policySql.append("AND (p.policy_number LIKE ? OR c.client_name LIKE ? OR p.policy_type LIKE ?) ");
                String kw = "%" + searchKeyword.trim() + "%";
                params.add(kw);
                params.add(kw);
                params.add(kw);
            }

            if (statusFilter != null && !statusFilter.trim().isEmpty() && !statusFilter.equalsIgnoreCase("ALL")) {
                policySql.append("AND p.policy_status = ? ");
                params.add(statusFilter.trim().toUpperCase());
            }

            policySql.append("ORDER BY p.policy_id DESC");

            ps = con.prepareStatement(policySql.toString());
            for (int i = 0; i < params.size(); i++) {
                ps.setObject(i + 1, params.get(i));
            }

            rs = ps.executeQuery();
            while (rs.next()) {
                policyList.add(mapResultSetToPolicy(rs));
            }

            request.setAttribute("clients", clientList);
            request.setAttribute("policies", policyList);
            request.setAttribute("editPolicy", editPolicy);
            request.setAttribute("renewPolicy", renewPolicy);
            request.setAttribute("searchKeyword", searchKeyword);
            request.setAttribute("statusFilter", statusFilter);
            request.setAttribute("msg", request.getParameter("msg"));
            request.setAttribute("error", request.getParameter("error"));

            RequestDispatcher rd = request.getRequestDispatcher("Policy.jsp");
            rd.forward(request, response);

        } catch (Exception e) {
            e.printStackTrace();
            request.setAttribute("error", "Error: " + e.getMessage());
            request.getRequestDispatcher("Policy.jsp").forward(request, response);
        } finally {
            DBConnection.closeQuietly(rs);
            DBConnection.closeQuietly(ps);
            DBConnection.closeQuietly(con);
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String action = request.getParameter("action");
        String isUpdate = request.getParameter("update");

        Connection con = null;

        try {
            con = DBConnection.getOperationalConnection();

            // -----------------------------------------------------------------
            // ACTION: RENEW POLICY (ATOMIC TRANSACTION)
            // -----------------------------------------------------------------
            if ("renew".equalsIgnoreCase(action)) {
                handlePolicyRenewal(request, response, con);
                return;
            }

            // -----------------------------------------------------------------
            // ACTION: UPDATE EXISTING POLICY
            // -----------------------------------------------------------------
            if (isUpdate != null) {
                int policyId = Integer.parseInt(request.getParameter("policy_id"));
                double premiumAmount = Double.parseDouble(request.getParameter("premium_amount"));
                String premiumFrequency = request.getParameter("premium_frequency");
                String expiryDate = request.getParameter("expiry_date");
                String policyStatus = request.getParameter("policy_status");

                if (premiumAmount <= 0) {
                    response.sendRedirect("PolicyServlet?editId=" + policyId + "&error=invalid_premium");
                    return;
                }

                String updateSql = "UPDATE Policy SET premium_amount=?, premium_frequency=?, "
                        + "expiry_date=?, policy_status=? WHERE policy_id=?";
                PreparedStatement ps = con.prepareStatement(updateSql);
                ps.setDouble(1, premiumAmount);
                ps.setString(2, premiumFrequency);
                ps.setDate(3, Date.valueOf(expiryDate));
                ps.setString(4, policyStatus);
                ps.setInt(5, policyId);
                ps.executeUpdate();
                ps.close();

                response.sendRedirect("PolicyServlet?msg=updated");
                return;
            }

            // -----------------------------------------------------------------
            // ACTION: INSERT NEW ORIGINAL POLICY
            // -----------------------------------------------------------------
            String policyNumber = request.getParameter("policy_number");
            int clientId = Integer.parseInt(request.getParameter("client_id"));
            String policyType = request.getParameter("policy_type");
            double premiumAmount = Double.parseDouble(request.getParameter("premium_amount"));
            String premiumFrequency = request.getParameter("premium_frequency");
            String startDateStr = request.getParameter("start_date");
            String expiryDateStr = request.getParameter("expiry_date");
            String policyStatus = request.getParameter("policy_status");

            if (premiumAmount <= 0) {
                response.sendRedirect("PolicyServlet?error=invalid_premium");
                return;
            }

            Date startDate = Date.valueOf(startDateStr);
            Date expiryDate = Date.valueOf(expiryDateStr);

            if (expiryDate.before(startDate)) {
                response.sendRedirect("PolicyServlet?error=expiry_before_start");
                return;
            }

            if (policyStatus == null || policyStatus.trim().isEmpty()) {
                policyStatus = "ACTIVE";
            }

            String insertSql = "INSERT INTO Policy "
                    + "(policy_number, client_id, policy_type, start_date, expiry_date, "
                    + "premium_amount, premium_frequency, policy_status, parent_policy_id) "
                    + "VALUES (?, ?, ?, ?, ?, ?, ?, ?, NULL)";

            PreparedStatement ps = con.prepareStatement(insertSql);
            ps.setString(1, policyNumber.trim());
            ps.setInt(2, clientId);
            ps.setString(3, policyType.trim());
            ps.setDate(4, startDate);
            ps.setDate(5, expiryDate);
            ps.setDouble(6, premiumAmount);
            ps.setString(7, premiumFrequency.trim());
            ps.setString(8, policyStatus.trim());

            ps.executeUpdate();
            ps.close();

            response.sendRedirect("PolicyServlet?msg=inserted");

        } catch (SQLIntegrityConstraintViolationException e) {
            e.printStackTrace();
            response.sendRedirect("PolicyServlet?error=duplicate_policy_number");
        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect("PolicyServlet?error=db_error");
        } finally {
            DBConnection.closeQuietly(con);
        }
    }

    /**
     * Executes atomic Policy Renewal:
     * 1. Marks previous policy as 'RENEWED'.
     * 2. Inserts new active policy with parent_policy_id referencing old policy.
     */
    private void handlePolicyRenewal(HttpServletRequest request, HttpServletResponse response, Connection con)
            throws Exception {

        int oldPolicyId = Integer.parseInt(request.getParameter("old_policy_id"));
        String newPolicyNumber = request.getParameter("new_policy_number");
        double newPremium = Double.parseDouble(request.getParameter("new_premium"));
        String newFrequency = request.getParameter("new_frequency");
        String newStartDateStr = request.getParameter("new_start_date");
        String newExpiryDateStr = request.getParameter("new_expiry_date");

        if (newPremium <= 0) {
            response.sendRedirect("PolicyServlet?renewId=" + oldPolicyId + "&error=invalid_premium");
            return;
        }

        Date newStartDate = Date.valueOf(newStartDateStr);
        Date newExpiryDate = Date.valueOf(newExpiryDateStr);

        if (newExpiryDate.before(newStartDate)) {
            response.sendRedirect("PolicyServlet?renewId=" + oldPolicyId + "&error=expiry_before_start");
            return;
        }

        // Fetch parent details
        PreparedStatement psSelect = con.prepareStatement("SELECT * FROM Policy WHERE policy_id = ?");
        psSelect.setInt(1, oldPolicyId);
        ResultSet rsOld = psSelect.executeQuery();

        if (!rsOld.next()) {
            rsOld.close();
            psSelect.close();
            response.sendRedirect("PolicyServlet?error=policy_not_found");
            return;
        }

        int clientId = rsOld.getInt("client_id");
        String policyType = rsOld.getString("policy_type");
        rsOld.close();
        psSelect.close();

        // Begin Transaction
        con.setAutoCommit(false);
        try {
            // 1. Mark previous policy as RENEWED
            PreparedStatement psUpdateOld = con.prepareStatement(
                    "UPDATE Policy SET policy_status = 'RENEWED' WHERE policy_id = ?");
            psUpdateOld.setInt(1, oldPolicyId);
            psUpdateOld.executeUpdate();
            psUpdateOld.close();

            // 2. Insert new policy record linking parent_policy_id
            PreparedStatement psInsertNew = con.prepareStatement(
                    "INSERT INTO Policy (policy_number, client_id, policy_type, start_date, expiry_date, "
                    + "premium_amount, premium_frequency, policy_status, parent_policy_id) "
                    + "VALUES (?, ?, ?, ?, ?, ?, ?, 'ACTIVE', ?)");

            psInsertNew.setString(1, newPolicyNumber.trim());
            psInsertNew.setInt(2, clientId);
            psInsertNew.setString(3, policyType);
            psInsertNew.setDate(4, newStartDate);
            psInsertNew.setDate(5, newExpiryDate);
            psInsertNew.setDouble(6, newPremium);
            psInsertNew.setString(7, newFrequency);
            psInsertNew.setInt(8, oldPolicyId);

            psInsertNew.executeUpdate();
            psInsertNew.close();

            con.commit();
            con.setAutoCommit(true);

            response.sendRedirect("PolicyServlet?msg=renewed");

        } catch (Exception ex) {
            con.rollback();
            con.setAutoCommit(true);
            throw ex;
        }
    }

    private void handleCancelPolicy(Connection con, int policyId) throws SQLException {
        PreparedStatement ps = null;
        try {
            ps = con.prepareStatement("UPDATE Policy SET policy_status = 'CANCELLED' WHERE policy_id = ?");
            ps.setInt(1, policyId);
            ps.executeUpdate();
        } finally {
            DBConnection.closeQuietly(ps);
        }
    }

    private Policy mapResultSetToPolicy(ResultSet rs) throws SQLException {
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
        return p;
    }
}
