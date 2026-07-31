/*
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
 * Click nbfs://nbhost/SystemFileSystem/Templates/JSP_Servlet/Servlet.java to edit this template
 */

package com.mycompany.insurancerenewalpipeline;

import com.mycompany.insurancerenewalpipeline.dao.ClientDAO;
import com.mycompany.insurancerenewalpipeline.model.Client;
import java.io.IOException;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.util.ArrayList;
import jakarta.servlet.RequestDispatcher;

@WebServlet(name = "ClientServlet", urlPatterns = {"/ClientServlet"})
public class ClientServlet extends HttpServlet {

    // ================= VIEW + EDIT =================

@Override
protected void doGet(HttpServletRequest request,
        HttpServletResponse response)
        throws ServletException, IOException {

    try {

        ClientDAO dao = new ClientDAO();

        String editId = request.getParameter("editId");

        if (editId != null) {

            Client editClient = dao.getClientById(
                    Integer.parseInt(editId));

            request.setAttribute("editClient", editClient);
        }

        ArrayList<Client> clients = dao.getAllClients();

        request.setAttribute("clients", clients);

        String msg = request.getParameter("msg");

        request.setAttribute("msg", msg);

        RequestDispatcher rd =
                request.getRequestDispatcher("Client.jsp");

        rd.forward(request, response);

    } catch (Exception e) {

        e.printStackTrace();

    }

}

    // ================= INSERT + UPDATE =================
    @Override
    protected void doPost(HttpServletRequest request,
                          HttpServletResponse response)
            throws ServletException, IOException {


        ClientDAO dao = new ClientDAO();
        try {
       
            // ================= UPDATE =================
if (request.getParameter("update") != null) {

    Client client = new Client();

    client.setClientId(
            Integer.parseInt(request.getParameter("id")));

    client.setMobileNo(request.getParameter("mobile"));
    client.setEmail(request.getParameter("email"));
    client.setAddress(request.getParameter("address"));
    client.setCity(request.getParameter("city"));
    client.setNominee(request.getParameter("nominee"));
    client.setNomineeRelation(
            request.getParameter("nominee_relation"));



    boolean success = dao.updateClient(client);

    if (success) {

        response.sendRedirect("ClientServlet?msg=update");

    } else {

        response.sendRedirect("ClientServlet?msg=error");

    }

    return;
}

            // ================= INSERT =================
            Client client = new Client();

client.setClientName(request.getParameter("client_name"));
client.setDob(request.getParameter("dob"));
client.setMobileNo(request.getParameter("mobile_no"));
client.setEmail(request.getParameter("email"));
client.setAddress(request.getParameter("address"));
client.setCity(request.getParameter("city"));
client.setNominee(request.getParameter("nominee"));
client.setNomineeRelation(request.getParameter("nominee_relation"));

boolean success = dao.addClient(client);

if (success) {

    response.sendRedirect("ClientServlet?msg=insert");

} else {

    response.sendRedirect("ClientServlet?msg=error");

}
return;
        } catch (Exception e) {
    throw new ServletException(e);
}
    }
}