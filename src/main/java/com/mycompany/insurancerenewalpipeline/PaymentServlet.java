/*
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
 * Click nbfs://nbhost/SystemFileSystem/Templates/JSP_Servlet/Servlet.java to edit this template
 */
package com.mycompany.insurancerenewalpipeline;

import com.mycompany.insurancerenewalpipeline.model.Policy;
import com.mycompany.insurancerenewalpipeline.model.Payment;
import com.mycompany.insurancerenewalpipeline.model.Client;
import java.io.IOException;
import java.io.PrintWriter;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.Date;
import java.util.ArrayList; 
import java.util.List;

/**
 *
 * @author SHIVAM
 */
@WebServlet(name = "PaymentServlet", urlPatterns = {"/PaymentServlet"})
public class PaymentServlet extends HttpServlet {

    /**
     * Processes requests for both HTTP <code>GET</code> and <code>POST</code>
     * methods.
     *
     * @param request servlet request
     * @param response servlet response
     * @throws ServletException if a servlet-specific error occurs
     * @throws IOException if an I/O error occurs
     */
    protected void processRequest(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        response.setContentType("text/html;charset=UTF-8");
        try (PrintWriter out = response.getWriter()) {
            /* TODO output your page here. You may use following sample code. */
            out.println("<!DOCTYPE html>");
            out.println("<html>");
            out.println("<head>");
            out.println("<title>Servlet PaymentServlet</title>");
            out.println("</head>");
            out.println("<body>");
            out.println("<h1>Servlet PaymentServlet at " + request.getContextPath() + "</h1>");
            out.println("</body>");
            out.println("</html>");
        }
    }

    // <editor-fold defaultstate="collapsed" desc="HttpServlet methods. Click on the + sign on the left to edit the code.">
    /**
     * Handles the HTTP <code>GET</code> method.
     *
     * @param request servlet request
     * @param response servlet response
     * @throws ServletException if a servlet-specific error occurs
     * @throws IOException if an I/O error occurs
     */
     @Override
    protected void doGet(HttpServletRequest request,
                         HttpServletResponse response)
            throws ServletException, IOException {

        List<Client> clientList = new ArrayList<>();
        List<Policy> policyList = new ArrayList<>();
        List<Payment> paymentList = new ArrayList<>();
        Payment editPayment = null;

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
            
            String policySql =
                    "SELECT policy_id, policy_number " +
                    "FROM Policy " +
                    "ORDER BY policy_id";

            PreparedStatement pps = con.prepareStatement(policySql);

            ResultSet prs = pps.executeQuery();

            while (prs.next()) {

                Policy policy = new Policy();

                policy.setPolicyId(prs.getInt("policy_id"));
                policy.setPolicyNumber(prs.getString("policy_number"));

                policyList.add(policy);
            }
            
            String paymentSql =
    "SELECT p.payment_id, " +
    "po.policy_number, " +
    "c.client_name, " +
    "p.payment_date, " +
    "p.payment_amount, " +
    "p.payment_mode, " +
    "p.payment_status, " +
    "p.remark " +
    "FROM Payment p " +
    "JOIN Policy po ON p.policy_id = po.policy_id " +
    "JOIN Client c ON p.client_id = c.client_id " +
    "ORDER BY p.payment_id DESC";

PreparedStatement payPs =
        con.prepareStatement(paymentSql);

ResultSet payRs = payPs.executeQuery();

while (payRs.next()) {

    Payment payment = new Payment();

    payment.setPaymentId(
            payRs.getInt("payment_id"));

    payment.setPolicyNumber(
            payRs.getString("policy_number"));

    payment.setClientName(
            payRs.getString("client_name"));

    payment.setPaymentDate(
            payRs.getString("payment_date"));

    payment.setPaymentAmount(
            payRs.getDouble("payment_amount"));

    payment.setPaymentMode(
            payRs.getString("payment_mode"));

    payment.setPaymentStatus(
            payRs.getString("payment_status"));

    payment.setRemark(
            payRs.getString("remark"));

    paymentList.add(payment);
    
    if (editId != null) {

    String editSql = "SELECT p.*, "+
                     "po.policy_number "+
                     "FROM Payment p "+
                     "JOIN Policy po "+
                     "ON p.policy_id = po.policy_id "+
                     "WHERE p.payment_id = ?";

    PreparedStatement eps =
            con.prepareStatement(editSql);

    eps.setInt(1, Integer.parseInt(editId));

    ResultSet ers = eps.executeQuery();

    if (ers.next()) {

        editPayment = new Payment();

        editPayment.setPaymentId(
                ers.getInt("payment_id"));

        editPayment.setPolicyId(
                ers.getInt("policy_id"));
        
        editPayment.setPolicyNumber(
        ers.getString("policy_number"));

        editPayment.setClientId(
                ers.getInt("client_id"));

        editPayment.setPaymentDate(
                ers.getString("payment_date"));

        editPayment.setPaymentAmount(
                ers.getDouble("payment_amount"));

        editPayment.setPaymentMode(
                ers.getString("payment_mode"));

        editPayment.setPaymentStatus(
                ers.getString("payment_status"));

        editPayment.setRemark(
                ers.getString("remark"));
    }
}
}
            con.close();

        } catch (Exception e) {
            e.printStackTrace();
        }

        request.setAttribute("clients", clientList);
        request.setAttribute("policies", policyList);
        request.setAttribute("payments", paymentList);
        request.setAttribute("editPayment", editPayment);
        
  

        request.getRequestDispatcher("Payment.jsp")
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
                "2003" );
        
int policyId = Integer.parseInt(request.getParameter("policy_id"));

String paymentDate = request.getParameter("payment_date");

double paymentAmount = Double.parseDouble(request.getParameter("payment_amount"));

String paymentMode = request.getParameter("payment_mode");

String paymentStatus = request.getParameter("payment_status");

String remark = request.getParameter("remark");


String clientSql =
        "SELECT client_id " +
        "FROM Policy " +
        "WHERE policy_id=?";

PreparedStatement cps =
        con.prepareStatement(clientSql);

cps.setInt(1, policyId);

ResultSet crs = cps.executeQuery();

int clientId = 0;

if (crs.next()) {

    clientId = crs.getInt("client_id");
}

if (request.getParameter("update") != null) {

    int paymentId = Integer.parseInt(
            request.getParameter("payment_id"));

    String sql =
        "UPDATE Payment SET payment_date=?, payment_amount=?, " +
        "payment_mode=?, payment_status=?, remark=? " +
        "WHERE payment_id=?";

    PreparedStatement ps = con.prepareStatement(sql);

    ps.setDate(1, java.sql.Date.valueOf(paymentDate));
    ps.setDouble(2, paymentAmount);
    ps.setString(3, paymentMode);
    ps.setString(4, paymentStatus);
    ps.setString(5, remark);
    ps.setInt(6, paymentId);

    ps.executeUpdate();

} else {

    String sql =
        "INSERT INTO Payment " +
        "(policy_id, client_id, payment_date, payment_amount, payment_mode, payment_status, remark) " +
        "VALUES (?, ?, ?, ?, ?, ?, ?)";

    PreparedStatement ps = con.prepareStatement(sql);

    ps.setInt(1, policyId);
    ps.setInt(2, clientId);
    ps.setDate(3, java.sql.Date.valueOf(paymentDate));
    ps.setDouble(4, paymentAmount);
    ps.setString(5, paymentMode);
    ps.setString(6, paymentStatus);
    ps.setString(7, remark);

    ps.executeUpdate();
}    
con.close();

response.sendRedirect("PaymentServlet");
return;
        } catch (Exception e) {

    e.printStackTrace();

    response.setContentType("text/html");

    response.getWriter().println(
        "<pre>");
    e.printStackTrace(response.getWriter());
    response.getWriter().println("</pre>");
}
}
}
