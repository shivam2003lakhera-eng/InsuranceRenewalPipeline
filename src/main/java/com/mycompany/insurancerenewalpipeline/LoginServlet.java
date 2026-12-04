package com.mycompany.insurancerenewalpipeline;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;

/**
 * Handles Administrator Authentication with Secure Password Hashing and Session Management.
 */
@WebServlet(name = "LoginServlet", urlPatterns = {"/LoginServlet"})
public class LoginServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        response.sendRedirect("login.html");
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String username = request.getParameter("user");
        String password = request.getParameter("pass");

        if (username == null || username.trim().isEmpty() || password == null || password.trim().isEmpty()) {
            response.sendRedirect("login.html?error=empty_fields");
            return;
        }

        username = username.trim();

        Connection con = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {
            con = DBConnection.getOperationalConnection();

            String sql = "SELECT admin_id, username, userpass, full_name, email FROM admin WHERE username = ?";
            ps = con.prepareStatement(sql);
            ps.setString(1, username);
            rs = ps.executeQuery();

            if (rs.next()) {
                String storedHash = rs.getString("userpass");
                String fullName = rs.getString("full_name");
                int adminId = rs.getInt("admin_id");

                if (PasswordUtil.verifyPassword(password, storedHash)) {
                    // Transparent password upgrade if stored in legacy plaintext format
                    if (!storedHash.contains(":")) {
                        upgradePasswordHash(con, adminId, password);
                    }

                    // Establish authenticated session
                    HttpSession session = request.getSession(true);
                    session.setAttribute("adminUser", username);
                    session.setAttribute("adminFullName", fullName != null ? fullName : username);
                    session.setMaxInactiveInterval(30 * 60); // 30 minutes

                    response.sendRedirect("DashboardServlet");
                    return;
                }
            }

            // Authentication failed
            response.sendRedirect("login.html?error=invalid_credentials");

        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect("login.html?error=db_error");
        } finally {
            DBConnection.closeQuietly(rs);
            DBConnection.closeQuietly(ps);
            DBConnection.closeQuietly(con);
        }
    }

    private void upgradePasswordHash(Connection con, int adminId, String plainPassword) {
        PreparedStatement updatePs = null;
        try {
            String newHash = PasswordUtil.hashPassword(plainPassword);
            updatePs = con.prepareStatement("UPDATE admin SET userpass = ? WHERE admin_id = ?");
            updatePs.setString(1, newHash);
            updatePs.setInt(2, adminId);
            updatePs.executeUpdate();
        } catch (Exception e) {
            // Non-blocking logger
            System.err.println("Notice: Could not upgrade legacy password hash: " + e.getMessage());
        } finally {
            DBConnection.closeQuietly(updatePs);
        }
    }
}