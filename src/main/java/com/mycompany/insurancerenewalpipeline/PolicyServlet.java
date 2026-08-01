/*
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
 * Click nbfs://nbhost/SystemFileSystem/Templates/JSP_Servlet/Servlet.java to edit this template
 */
package com.mycompany.insurancerenewalpipeline;

import com.mycompany.insurancerenewalpipeline.dao.PolicyDAO;
import com.mycompany.insurancerenewalpipeline.dao.ClientDAO;
import com.mycompany.insurancerenewalpipeline.model.Client;
import com.mycompany.insurancerenewalpipeline.model.Policy;
import jakarta.servlet.RequestDispatcher;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;
import java.util.ArrayList;


@WebServlet(name = "PolicyServlet", urlPatterns = {"/PolicyServlet"})
public class PolicyServlet extends HttpServlet {

   @Override
protected void doGet(HttpServletRequest request,
        HttpServletResponse response)
        throws ServletException, IOException {

    try {

        PolicyDAO dao = new PolicyDAO();
        
        ClientDAO clientDAO = new ClientDAO();

        String editId = request.getParameter("editId");

System.out.println("Edit ID = " + editId);

if (editId != null) {

    Policy editPolicy = dao.getPolicyById(
            Integer.parseInt(editId));

    if (editPolicy == null) {
        System.out.println("Policy Not Found");
    } else {
        System.out.println("Policy Found");
    }

    request.setAttribute("editPolicy", editPolicy);
}

        ArrayList<Policy> policies = dao.getAllPolicies();

        request.setAttribute("policies", policies);
        
        request.setAttribute("clients", clientDAO.getAllClients());
        
        String msg = request.getParameter("msg");

        request.setAttribute("msg", msg);

        RequestDispatcher rd =
                request.getRequestDispatcher("Policy.jsp");

        rd.forward(request, response);

    } catch (Exception e) {
    throw new ServletException(e);
}

    }

@Override
protected void doPost(HttpServletRequest request,
        HttpServletResponse response)
        throws ServletException, IOException {

    PolicyDAO dao = new PolicyDAO();

    try {

        // ================= UPDATE =================
        if (request.getParameter("update") != null) {

            Policy policy = new Policy();

            policy.setPolicyId(
                    Integer.parseInt(request.getParameter("policy_id")));

            // Read-only fields (received through hidden inputs)
            policy.setPolicyNumber(
                    request.getParameter("policy_number"));

            policy.setClientId(
                    Integer.parseInt(request.getParameter("client_id")));

            policy.setStartDate(
                    request.getParameter("start_date"));

            // Editable fields
            policy.setPolicyType(
                    request.getParameter("policy_type"));

            policy.setPremiumAmount(
                    Double.parseDouble(request.getParameter("premium_amount")));

            policy.setPremiumFrequency(
                    request.getParameter("premium_frequency"));

            policy.setExpiryDate(
                    request.getParameter("expiry_date"));

            policy.setPolicyStatus(
                    request.getParameter("policy_status"));

            boolean success = dao.updatePolicy(policy);

            if (success) {
                response.sendRedirect("PolicyServlet?msg=update");
            } else {
                response.sendRedirect("PolicyServlet?msg=error");
            }

            return;
        }

        // ================= INSERT =================
        Policy policy = new Policy();

        policy.setPolicyNumber(
                request.getParameter("policy_number"));

        policy.setClientId(
                Integer.parseInt(request.getParameter("client_id")));
        
        String oldPolicy = request.getParameter("old_policy_id");

        if (oldPolicy == null || oldPolicy.trim().isEmpty()) {
            policy.setOldPolicyId(0);
        } else {
            policy.setOldPolicyId(Integer.parseInt(oldPolicy));
        }

        policy.setPolicyType(
                request.getParameter("policy_type"));

        policy.setPremiumAmount(
                Double.parseDouble(request.getParameter("premium_amount")));

        policy.setPremiumFrequency(
                request.getParameter("premium_frequency"));

        policy.setStartDate(
                request.getParameter("start_date"));

        policy.setExpiryDate(
                request.getParameter("expiry_date"));

        policy.setPolicyStatus(
                request.getParameter("policy_status"));
        
        System.out.println("Old Policy ID = " + policy.getOldPolicyId());

        boolean success = dao.addPolicy(policy);

        if (success) {
            response.sendRedirect("PolicyServlet?msg=insert");
        } else {
            response.sendRedirect("PolicyServlet?msg=error");
        }

    } catch (Exception e) {
        throw new ServletException(e);
    }
}

}

   
