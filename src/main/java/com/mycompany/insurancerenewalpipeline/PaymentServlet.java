/*
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
 * Click nbfs://nbhost/SystemFileSystem/Templates/JSP_Servlet/Servlet.java to edit this template
 */
package com.mycompany.insurancerenewalpipeline;

import com.mycompany.insurancerenewalpipeline.dao.PaymentDAO;
import com.mycompany.insurancerenewalpipeline.dao.PolicyDAO;
import com.mycompany.insurancerenewalpipeline.model.Payment;
import jakarta.servlet.RequestDispatcher;
import java.io.IOException;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.util.ArrayList; 


/**
 *
 * @author SHIVAM
 */
@WebServlet(name = "PaymentServlet", urlPatterns = {"/PaymentServlet"})
public class PaymentServlet extends HttpServlet {

    @Override
protected void doGet(HttpServletRequest request,
        HttpServletResponse response)
        throws ServletException, IOException {

    try {

        PaymentDAO dao = new PaymentDAO();
        
        PolicyDAO policyDAO = new PolicyDAO();
        
        String editId = request.getParameter("editId");

System.out.println("Edit ID = " + editId);

if (editId != null) {

    Payment editPayment = dao.getPaymentById(
            Integer.parseInt(editId));

    if (editPayment == null) {
        System.out.println("Payment Not Found");
    } else {
        System.out.println("Payment Found");
    }

    request.setAttribute("editPayment", editPayment);
}

        ArrayList<Payment> payments = dao.getAllPayments();

        request.setAttribute("payments", payments);
        
        request.setAttribute("policies", policyDAO.getAllPolicies());
        
        String msg = request.getParameter("msg");

        request.setAttribute("msg", msg);

        RequestDispatcher rd =
                request.getRequestDispatcher("Payment.jsp");

        rd.forward(request, response);

    } catch (Exception e) {
    throw new ServletException(e);
}

    }

@Override
protected void doPost(HttpServletRequest request,
        HttpServletResponse response)
        throws ServletException, IOException {

    PaymentDAO dao = new PaymentDAO();

    try {

        // ================= UPDATE =================
        if (request.getParameter("update") != null) {

            Payment payment = new Payment();

            payment.setPaymentId(
                    Integer.parseInt(request.getParameter("payment_id")));
            
            payment.setPolicyId(
                    Integer.parseInt(request.getParameter("policy_id")));        

            payment.setPaymentDate(
                    request.getParameter("payment_date"));
         
            payment.setPaymentMode(
                    request.getParameter("payment_mode"));

            payment.setPaymentAmount(
                    Double.parseDouble(request.getParameter("payment_amount")));

            String reference = request.getParameter("transaction_reference");

            if (reference == null || reference.trim().isEmpty()) {
                payment.setTransactionReference(null);
            } else {
                payment.setTransactionReference(reference.trim());
            }

            payment.setPaymentStatus(
                    request.getParameter("payment_status"));
 
            payment.setRemark(
                    request.getParameter("remark"));            

            boolean success = dao.updatePayment(payment);

            if (success) {
                response.sendRedirect("PaymentServlet?msg=update");
            } else {
                response.sendRedirect("PaymentServlet?msg=error");
            }

            return;
        }

        // ================= INSERT =================
        Payment payment = new Payment();
            
            payment.setPolicyId(
                    Integer.parseInt(request.getParameter("policy_id")));        

            payment.setPaymentDate(
                    request.getParameter("payment_date"));
         
            payment.setPaymentMode(
                    request.getParameter("payment_mode"));

            payment.setPaymentAmount(
                    Double.parseDouble(request.getParameter("payment_amount")));

            String reference = request.getParameter("transaction_reference");

            if (reference == null || reference.trim().isEmpty()) {
                payment.setTransactionReference(null);
            } else {
                payment.setTransactionReference(reference.trim());
            }

            payment.setPaymentStatus(
                    request.getParameter("payment_status"));
 
            payment.setRemark(
                    request.getParameter("remark"));

        boolean success = dao.addPayment(payment);

        if (success) {
            response.sendRedirect("PaymentServlet?msg=insert");
        } else {
            response.sendRedirect("PaymentServlet?msg=error");
        }

    } catch (IOException | NumberFormatException e) {
        throw new ServletException(e);
    }
}

}
