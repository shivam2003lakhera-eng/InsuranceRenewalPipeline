package com.mycompany.insurancerenewalpipeline;

import jakarta.servlet.RequestDispatcher;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;
import java.sql.*;
import java.util.ArrayList;
import java.util.regex.Pattern;

/**
 * Controller for Client Management:
 * Add, View, Update, Search, and Status Toggle (ACTIVE / INACTIVE).
 * Implements strict server-side validation and soft deletion.
 */
@WebServlet(name = "ClientServlet", urlPatterns = {"/ClientServlet"})
public class ClientServlet extends HttpServlet {

    private static final Pattern PHONE_PATTERN = Pattern.compile("^[0-9]{10}$");
    private static final Pattern EMAIL_PATTERN = Pattern.compile("^[A-Za-z0-9+_.-]+@(.+)$");

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String editId = request.getParameter("editId");
        String toggleId = request.getParameter("toggleId");
        String searchKeyword = request.getParameter("search");
        String statusFilter = request.getParameter("status");

        Connection con = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {
            con = DBConnection.getOperationalConnection();

            // -----------------------------------------------------------------
            // Toggle ACTIVE / INACTIVE Status (Soft-Deletion Protocol)
            // -----------------------------------------------------------------
            if (toggleId != null && !toggleId.trim().isEmpty()) {
                handleToggleStatus(con, Integer.parseInt(toggleId.trim()));
                response.sendRedirect("ClientServlet?msg=status_updated");
                return;
            }

            // -----------------------------------------------------------------
            // Fetch Edit Target if requested
            // -----------------------------------------------------------------
            if (editId != null && !editId.trim().isEmpty()) {
                ps = con.prepareStatement("SELECT * FROM Client WHERE client_id = ?");
                ps.setInt(1, Integer.parseInt(editId.trim()));
                rs = ps.executeQuery();
                if (rs.next()) {
                    Client editClient = mapResultSetToClient(rs);
                    request.setAttribute("editClient", editClient);
                }
                DBConnection.closeQuietly(rs);
                DBConnection.closeQuietly(ps);
            }

            // -----------------------------------------------------------------
            // Fetch Client List with Search & Status Filtering
            // -----------------------------------------------------------------
            StringBuilder sql = new StringBuilder("SELECT * FROM Client WHERE 1=1 ");
            ArrayList<Object> params = new ArrayList<>();

            if (searchKeyword != null && !searchKeyword.trim().isEmpty()) {
                sql.append("AND (client_name LIKE ? OR mobile_no LIKE ? OR email LIKE ? OR city LIKE ?) ");
                String kw = "%" + searchKeyword.trim() + "%";
                params.add(kw);
                params.add(kw);
                params.add(kw);
                params.add(kw);
            }

            if (statusFilter != null && !statusFilter.trim().isEmpty() && !statusFilter.equalsIgnoreCase("ALL")) {
                sql.append("AND status = ? ");
                params.add(statusFilter.trim().toUpperCase());
            }

            sql.append("ORDER BY client_id DESC");

            ps = con.prepareStatement(sql.toString());
            for (int i = 0; i < params.size(); i++) {
                ps.setObject(i + 1, params.get(i));
            }

            rs = ps.executeQuery();
            ArrayList<Client> clients = new ArrayList<>();
            while (rs.next()) {
                clients.add(mapResultSetToClient(rs));
            }

            request.setAttribute("clients", clients);
            request.setAttribute("searchKeyword", searchKeyword);
            request.setAttribute("statusFilter", statusFilter);

            String msg = request.getParameter("msg");
            request.setAttribute("msg", msg);

            RequestDispatcher rd = request.getRequestDispatcher("Client.jsp");
            rd.forward(request, response);

        } catch (Exception e) {
            e.printStackTrace();
            request.setAttribute("errorMessage", "Error processing client request: " + e.getMessage());
            request.getRequestDispatcher("Client.jsp").forward(request, response);
        } finally {
            DBConnection.closeQuietly(rs);
            DBConnection.closeQuietly(ps);
            DBConnection.closeQuietly(con);
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String isUpdate = request.getParameter("update");

        Connection con = null;
        PreparedStatement ps = null;

        try {
            con = DBConnection.getOperationalConnection();

            // -----------------------------------------------------------------
            // Update Client
            // -----------------------------------------------------------------
            if (isUpdate != null) {
                int id = Integer.parseInt(request.getParameter("id"));
                String mobile = request.getParameter("mobile");
                String email = request.getParameter("email");
                String address = request.getParameter("address");
                String city = request.getParameter("city");
                String nominee = request.getParameter("nominee");
                String relation = request.getParameter("nominee_relation");
                String status = request.getParameter("status");

                // Validation
                String validationError = validateClientData(mobile, email, address, city, nominee, relation);
                if (validationError != null) {
                    response.sendRedirect("ClientServlet?editId=" + id + "&error=" + validationError);
                    return;
                }

                if (status == null || status.trim().isEmpty()) {
                    status = "ACTIVE";
                }

                String updateSql = "UPDATE Client SET mobile_no=?, email=?, address=?, city=?, nominee=?, nominee_relation=?, status=? WHERE client_id=?";
                ps = con.prepareStatement(updateSql);
                ps.setString(1, mobile.trim());
                ps.setString(2, email.trim());
                ps.setString(3, address.trim());
                ps.setString(4, city.trim());
                ps.setString(5, nominee.trim());
                ps.setString(6, relation.trim());
                ps.setString(7, status.trim().toUpperCase());
                ps.setInt(8, id);

                ps.executeUpdate();
                response.sendRedirect("ClientServlet?msg=update");
                return;
            }

            // -----------------------------------------------------------------
            // Insert New Client
            // -----------------------------------------------------------------
            String name = request.getParameter("client_name");
            String dob = request.getParameter("dob");
            String mobile = request.getParameter("mobile_no");
            String email = request.getParameter("email");
            String address = request.getParameter("address");
            String city = request.getParameter("city");
            String nominee = request.getParameter("nominee");
            String relation = request.getParameter("nominee_relation");
            String status = request.getParameter("status");

            if (name == null || name.trim().isEmpty() || dob == null || dob.trim().isEmpty()) {
                response.sendRedirect("ClientServlet?error=missing_required_fields");
                return;
            }

            String validationError = validateClientData(mobile, email, address, city, nominee, relation);
            if (validationError != null) {
                response.sendRedirect("ClientServlet?error=" + validationError);
                return;
            }

            if (status == null || status.trim().isEmpty()) {
                status = "ACTIVE";
            }

            String insertSql = "INSERT INTO Client "
                    + "(client_name, dob, mobile_no, email, address, city, join_date, nominee, nominee_relation, status) "
                    + "VALUES (?, ?, ?, ?, ?, ?, CURDATE(), ?, ?, ?)";

            ps = con.prepareStatement(insertSql);
            ps.setString(1, name.trim());
            ps.setDate(2, Date.valueOf(dob.trim()));
            ps.setString(3, mobile.trim());
            ps.setString(4, email.trim());
            ps.setString(5, address.trim());
            ps.setString(6, city.trim());
            ps.setString(7, nominee.trim());
            ps.setString(8, relation.trim());
            ps.setString(9, status.trim().toUpperCase());

            ps.executeUpdate();
            response.sendRedirect("ClientServlet?msg=insert");

        } catch (SQLIntegrityConstraintViolationException e) {
            e.printStackTrace();
            response.sendRedirect("ClientServlet?error=duplicate_mobile_or_constraint");
        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect("ClientServlet?error=db_error");
        } finally {
            DBConnection.closeQuietly(ps);
            DBConnection.closeQuietly(con);
        }
    }

    private void handleToggleStatus(Connection con, int clientId) throws SQLException {
        PreparedStatement psSelect = null;
        PreparedStatement psUpdate = null;
        ResultSet rs = null;
        try {
            psSelect = con.prepareStatement("SELECT status FROM Client WHERE client_id = ?");
            psSelect.setInt(1, clientId);
            rs = psSelect.executeQuery();
            if (rs.next()) {
                String currentStatus = rs.getString("status");
                String newStatus = "ACTIVE".equalsIgnoreCase(currentStatus) ? "INACTIVE" : "ACTIVE";

                psUpdate = con.prepareStatement("UPDATE Client SET status = ? WHERE client_id = ?");
                psUpdate.setString(1, newStatus);
                psUpdate.setInt(2, clientId);
                psUpdate.executeUpdate();
            }
        } finally {
            DBConnection.closeQuietly(rs);
            DBConnection.closeQuietly(psSelect);
            DBConnection.closeQuietly(psUpdate);
        }
    }

    private String validateClientData(String mobile, String email, String address, String city, String nominee, String relation) {
        if (mobile == null || !PHONE_PATTERN.matcher(mobile.trim()).matches()) {
            return "invalid_phone_must_be_10_digits";
        }
        if (email == null || !EMAIL_PATTERN.matcher(email.trim()).matches()) {
            return "invalid_email_format";
        }
        if (address == null || address.trim().isEmpty() || city == null || city.trim().isEmpty()) {
            return "address_and_city_required";
        }
        if (nominee == null || nominee.trim().isEmpty()) {
            return "nominee_required";
        }
        return null;
    }

    private Client mapResultSetToClient(ResultSet rs) throws SQLException {
        Client c = new Client();
        c.setClientId(rs.getInt("client_id"));
        c.setClientName(rs.getString("client_name"));
        c.setDob(rs.getString("dob"));
        c.setMobileNo(rs.getString("mobile_no"));
        c.setEmail(rs.getString("email"));
        c.setAddress(rs.getString("address"));
        c.setCity(rs.getString("city"));
        c.setJoinDate(rs.getString("join_date"));
        c.setNominee(rs.getString("nominee"));
        c.setNomineeRelation(rs.getString("nominee_relation"));
        c.setStatus(rs.getString("status"));
        return c;
    }
}