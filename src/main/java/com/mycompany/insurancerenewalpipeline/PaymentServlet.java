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
 * Controller for Payment Management:
 * Process Premium Payments, Payment History, and VOID / REVERSED Transaction Status Handling.
 * Enforces audit history preservation (records are never deleted).
 */
@WebServlet(name = "PaymentServlet", urlPatterns = {"/PaymentServlet"})
public class PaymentServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        List<Policy> policyList = new ArrayList<>();
        List<Payment> paymentList = new ArrayList<>();
        Payment editPayment = null;

        String editId = request.getParameter("editId");
        String voidId = request.getParameter("voidId");
        String reverseId = request.getParameter("reverseId");
        String policyFilter = request.getParameter("policy_id");
	String searchFilter = request.getParameter("search");
	String modeFilter = request.getParameter("mode");
	String statusFilter = request.getParameter("status");

        Connection con = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {
            con = DBConnection.getOperationalConnection();

            // -----------------------------------------------------------------
            // Handle VOID Action
            // -----------------------------------------------------------------
            if (voidId != null && !voidId.trim().isEmpty()) {
    boolean updated = handleUpdatePaymentStatus(
            con,
            Integer.parseInt(voidId.trim()),
            "VOID",
            "Payment voided by administrator"
    );

    response.sendRedirect(updated
            ? "PaymentServlet?msg=payment_voided"
            : "PaymentServlet?error=payment_status_locked");
    return;
}

            // -----------------------------------------------------------------
            // Handle REVERSED Action
            // -----------------------------------------------------------------
            if (reverseId != null && !reverseId.trim().isEmpty()) {
    boolean updated = handleUpdatePaymentStatus(
            con,
            Integer.parseInt(reverseId.trim()),
            "REVERSED",
            "Payment reversed / refunded"
    );

    response.sendRedirect(updated
            ? "PaymentServlet?msg=payment_reversed"
            : "PaymentServlet?error=payment_status_locked");
    return;
}

            // -----------------------------------------------------------------
            // Fetch Active/Eligible Policies for Dropdown
            // -----------------------------------------------------------------
            String policySql = "SELECT p.policy_id, p.policy_number, p.premium_amount, c.client_name "
                    + "FROM Policy p JOIN Client c ON p.client_id = c.client_id "
                    + "WHERE p.policy_status IN ('ACTIVE', 'PENDING_RENEWAL') ORDER BY p.policy_id DESC";

            ps = con.prepareStatement(policySql);
            rs = ps.executeQuery();
            while (rs.next()) {
                Policy policy = new Policy();
                policy.setPolicyId(rs.getInt("policy_id"));
                policy.setPolicyNumber(rs.getString("policy_number") + " (" + rs.getString("client_name") + " - ₹" + rs.getDouble("premium_amount") + ")");
                policyList.add(policy);
            }
            DBConnection.closeQuietly(rs);
            DBConnection.closeQuietly(ps);

            // -----------------------------------------------------------------
            // Fetch Edit Target
            // -----------------------------------------------------------------
            if (editId != null && !editId.trim().isEmpty()) {
                String editSql = "SELECT p.*, po.policy_number, c.client_name "
                        + "FROM Payment p "
                        + "JOIN Policy po ON p.policy_id = po.policy_id "
                        + "JOIN Client c ON p.client_id = c.client_id "
                        + "WHERE p.payment_id = ?";
                ps = con.prepareStatement(editSql);
                ps.setInt(1, Integer.parseInt(editId.trim()));
                rs = ps.executeQuery();
                if (rs.next()) {
                    editPayment = mapResultSetToPayment(rs);
                }
                DBConnection.closeQuietly(rs);
                DBConnection.closeQuietly(ps);
            }

            // -----------------------------------------------------------------
            // Fetch Payment History (Filtered or All)
            // -----------------------------------------------------------------
            StringBuilder paymentSql = new StringBuilder(
                    "SELECT p.*, po.policy_number, c.client_name "
                    + "FROM Payment p "
                    + "JOIN Policy po ON p.policy_id = po.policy_id "
                    + "JOIN Client c ON p.client_id = c.client_id WHERE 1=1 ");

            List<Object> params = new ArrayList<>();

            if (searchFilter != null && !searchFilter.trim().isEmpty()) {                String searchValue = "%" + searchFilter.trim() + "%";

    paymentSql.append(
        "AND (CAST(p.payment_id AS CHAR) LIKE ? "
        + "OR CAST(p.policy_id AS CHAR) LIKE ? "
        + "OR po.policy_number LIKE ? "
        + "OR CAST(p.client_id AS CHAR) LIKE ? "
        + "OR c.client_name LIKE ? "
        + "OR CAST(p.payment_date AS CHAR) LIKE ? "
        + "OR CAST(p.payment_amount AS CHAR) LIKE ? "
        + "OR p.payment_mode LIKE ? "
        + "OR p.payment_status LIKE ? "
        + "OR p.transaction_ref LIKE ? "
        + "OR p.remark LIKE ?) "
    );

    for (int i = 0; i < 11; i++) {
        params.add(searchValue);
    }
}

if (modeFilter != null && !modeFilter.trim().isEmpty()
        && !modeFilter.equalsIgnoreCase("ALL")) {
    paymentSql.append("AND p.payment_mode = ? ");
    params.add(modeFilter.trim());
}

if (statusFilter != null && !statusFilter.trim().isEmpty()
        && !statusFilter.equalsIgnoreCase("ALL")) {
    paymentSql.append("AND p.payment_status = ? ");
    params.add(statusFilter.trim().toUpperCase());
}

            paymentSql.append("ORDER BY p.payment_date DESC, p.payment_id DESC");

            ps = con.prepareStatement(paymentSql.toString());
            for (int i = 0; i < params.size(); i++) {
                ps.setObject(i + 1, params.get(i));
            }

            rs = ps.executeQuery();
            while (rs.next()) {
                paymentList.add(mapResultSetToPayment(rs));
            }

            request.setAttribute("policies", policyList);
            request.setAttribute("payments", paymentList);
            request.setAttribute("editPayment", editPayment);
            request.setAttribute("msg", request.getParameter("msg"));
            request.setAttribute("error", request.getParameter("error"));
	    request.setAttribute("searchFilter", searchFilter);
	    request.setAttribute("modeFilter", modeFilter);
	    request.setAttribute("statusFilter", statusFilter);

            RequestDispatcher rd = request.getRequestDispatcher("Payment.jsp");
            rd.forward(request, response);

        } catch (Exception e) {
            e.printStackTrace();
            request.setAttribute("error", "Error: " + e.getMessage());
            request.getRequestDispatcher("Payment.jsp").forward(request, response);
        } finally {
            DBConnection.closeQuietly(rs);
            DBConnection.closeQuietly(ps);
            DBConnection.closeQuietly(con);
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        Connection con = null;

        try {
            con = DBConnection.getOperationalConnection();

            int policyId = Integer.parseInt(request.getParameter("policy_id"));
            String paymentDate = request.getParameter("payment_date");
            double paymentAmount = Double.parseDouble(request.getParameter("payment_amount"));
            String paymentMode = request.getParameter("payment_mode");
            String paymentStatus = request.getParameter("payment_status");
            String remark = request.getParameter("remark");
            String transactionRef = request.getParameter("transaction_ref");

            if (paymentAmount <= 0) {
                response.sendRedirect("PaymentServlet?error=invalid_amount");
                return;
            }

            if (paymentStatus == null || paymentStatus.trim().isEmpty()) {
                paymentStatus = "COMPLETED";
            }

            // Look up client_id associated with policy_id
            PreparedStatement cps = con.prepareStatement("SELECT client_id FROM Policy WHERE policy_id = ?");
            cps.setInt(1, policyId);
            ResultSet crs = cps.executeQuery();
            int clientId = 0;
            if (crs.next()) {
                clientId = crs.getInt("client_id");
            }
            crs.close();
            cps.close();

            if (clientId == 0) {
                response.sendRedirect("PaymentServlet?error=invalid_policy");
                return;
            }
	// -----------------------------------------------------------------
// Transaction Reference Validation
// -----------------------------------------------------------------

boolean isUpdate = request.getParameter("update") != null;
int paymentId = 0;

if (isUpdate) {
    paymentId = Integer.parseInt(request.getParameter("payment_id"));
}

// Normalize transaction reference
if (transactionRef != null) {
    transactionRef = transactionRef.trim();

    if (transactionRef.isEmpty()) {
        transactionRef = null;
    }
}

// Generate reference for new payments when not provided
if (!isUpdate && transactionRef == null) {
    transactionRef = "TXN-" + System.currentTimeMillis();
}

// Check whether another payment already uses this reference
if (transactionRef != null) {

    String duplicateSql =
            "SELECT payment_id FROM Payment "
            + "WHERE transaction_ref = ? AND payment_id <> ?";

    try (PreparedStatement checkPs = con.prepareStatement(duplicateSql)) {

        checkPs.setString(1, transactionRef);
        checkPs.setInt(2, paymentId);

        try (ResultSet checkRs = checkPs.executeQuery()) {

            if (checkRs.next()) {
                response.sendRedirect(
                        "PaymentServlet?error=duplicate_transaction_ref");
                return;
            }
        }
    }
}

            // -----------------------------------------------------------------
            // Update Existing Payment
            // -----------------------------------------------------------------
            if (request.getParameter("update") != null) {

                String sql = "UPDATE Payment SET payment_date=?, payment_amount=?, payment_mode=?, "
                        + "payment_status=?, remark=?, transaction_ref=? WHERE payment_id=?";

                PreparedStatement ps = con.prepareStatement(sql);
                ps.setDate(1, Date.valueOf(paymentDate));
                ps.setDouble(2, paymentAmount);
                ps.setString(3, paymentMode);
                ps.setString(4, paymentStatus);
                ps.setString(5, remark);
                ps.setString(6, transactionRef);
                ps.setInt(7, paymentId);
                ps.executeUpdate();
                ps.close();

                response.sendRedirect("PaymentServlet?msg=payment_updated");
                return;
            }

            // -----------------------------------------------------------------
            // Record New Payment
            // -----------------------------------------------------------------

            String insertSql = "INSERT INTO Payment "
                    + "(policy_id, client_id, payment_date, payment_amount, payment_mode, payment_status, remark, transaction_ref) "
                    + "VALUES (?, ?, ?, ?, ?, ?, ?, ?)";

            PreparedStatement ps = con.prepareStatement(insertSql);
            ps.setInt(1, policyId);
            ps.setInt(2, clientId);
            ps.setDate(3, Date.valueOf(paymentDate));
            ps.setDouble(4, paymentAmount);
            ps.setString(5, paymentMode);
            ps.setString(6, paymentStatus);
            ps.setString(7, remark);
            ps.setString(8, transactionRef);

            ps.executeUpdate();
            ps.close();

            response.sendRedirect("PaymentServlet?msg=payment_recorded");

        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect("PaymentServlet?error=db_error");
        } finally {
            DBConnection.closeQuietly(con);
        }
    }

    private boolean handleUpdatePaymentStatus(
        Connection con, int paymentId, String newStatus, String remarkNote)
        throws SQLException {

    String sql = "UPDATE Payment SET payment_status = ?, "
            + "remark = CONCAT(IFNULL(remark,''), ' [', ?, ']') "
            + "WHERE payment_id = ? "
            + "AND UPPER(payment_status) NOT IN ('VOID', 'REVERSED')";

    try (PreparedStatement ps = con.prepareStatement(sql)) {
        ps.setString(1, newStatus);
        ps.setString(2, remarkNote);
        ps.setInt(3, paymentId);

        return ps.executeUpdate() == 1;
    }
}

    private Payment mapResultSetToPayment(ResultSet rs) throws SQLException {
        Payment p = new Payment();
        p.setPaymentId(rs.getInt("payment_id"));
        p.setPolicyId(rs.getInt("policy_id"));
        p.setPolicyNumber(rs.getString("policy_number"));
        p.setClientId(rs.getInt("client_id"));
        p.setClientName(rs.getString("client_name"));
        p.setPaymentDate(rs.getString("payment_date"));
        p.setPaymentAmount(rs.getDouble("payment_amount"));
        p.setPaymentMode(rs.getString("payment_mode"));
        p.setPaymentStatus(rs.getString("payment_status"));
        p.setRemark(rs.getString("remark"));
        try {
            p.setTransactionRef(rs.getString("transaction_ref"));
        } catch (SQLException ignore) {
        }
        return p;
    }
}