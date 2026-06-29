/*
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
 * Click nbfs://nbhost/SystemFileSystem/Templates/JSP_Servlet/Servlet.java to edit this template
 */
package com.mycompany.insurancerenewalpipeline;

import java.sql.*;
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

        Class.forName(
                "com.mysql.cj.jdbc.Driver");

        Connection con = DriverManager.getConnection(

                "jdbc:mysql://localhost:3306/Insurance_db",

                "root",

                "2003");

        ArrayList<Client> clients =
                new ArrayList<>();


        String editId =
                request.getParameter("editId");


        if(editId!=null){

            PreparedStatement ps =

                    con.prepareStatement(

                    "SELECT * FROM Client " +

                    "WHERE client_id=?");

            ps.setInt(

                    1,

                    Integer.parseInt(editId));

            ResultSet rs =
                    ps.executeQuery();

            if(rs.next()){

                Client editClient =
                        new Client();

                editClient.setClientId(

                        rs.getInt(

                                "client_id"));

                editClient.setClientName(

                        rs.getString(

                                "client_name"));

                editClient.setDob(

                        rs.getString(

                                "dob"));
                
                editClient.setJoinDate(

                        rs.getString(

                                "join_date"));
       

                editClient.setMobileNo(

                        rs.getString(

                                "mobile_no"));

                editClient.setEmail(

                        rs.getString(

                                "email"));

                editClient.setAddress(

                        rs.getString(

                                "address"));

                editClient.setCity(

                        rs.getString(

                                "city"));

                editClient.setNominee(

                        rs.getString(

                                "nominee"));

                editClient.setNomineeRelation(

                        rs.getString(

                                "nominee_relation"));

                request.setAttribute(

                        "editClient",

                        editClient);

            }

        }


        PreparedStatement ps =

                con.prepareStatement(

                        "SELECT * FROM Client");

        ResultSet rs =
                ps.executeQuery();


        while(rs.next()){

            Client c =
                    new Client();

            c.setClientId(

                    rs.getInt(

                            "client_id"));

            c.setClientName(

                    rs.getString(

                            "client_name"));

           
             c.setDob(

                    rs.getString(

                            "dob"));

            c.setMobileNo(

                    rs.getString(

                            "mobile_no"));

            c.setEmail(

                    rs.getString(

                            "email"));
            
            c.setAddress(

                    rs.getString(

                            "address"));

            c.setCity(

                    rs.getString(

                            "city"));

            c.setJoinDate(

                    rs.getString(

                            "join_date"));

            c.setNominee(

                    rs.getString(

                            "nominee"));

            c.setNomineeRelation(

                    rs.getString(

                            "nominee_relation"));

            clients.add(c);

        }

        request.setAttribute(

                "clients",

                clients);
        
        con.close();


        RequestDispatcher rd =

                request.getRequestDispatcher(

                        "Client.jsp");

        rd.forward(

                request,

                response);

    }

    catch(Exception e){

        e.printStackTrace();

    }

}

    // ================= INSERT + UPDATE =================
    @Override
    protected void doPost(HttpServletRequest request,
                          HttpServletResponse response)
            throws ServletException, IOException {

        response.setContentType("text/html");
        try {
            Class.forName("com.mysql.cj.jdbc.Driver");

            Connection con = DriverManager.getConnection(
                    "jdbc:mysql://localhost:3306/Insurance_db",
                    "root",
                    "2003"
            );

            // ================= UPDATE =================
            if (request.getParameter("update") != null) {

                int id = Integer.parseInt(request.getParameter("id"));
                String mobile = request.getParameter("mobile");
                String email = request.getParameter("email");             
                String address = request.getParameter("address");
                String city = request.getParameter("city");
                String nominee = request.getParameter("nominee");
                String relation = request.getParameter("nominee_relation");
               
                PreparedStatement ps = con.prepareStatement(
                        "UPDATE Client SET mobile_no=?, email=?, address=?, city=?, nominee=?, nominee_relation=? WHERE client_id=?"
                );

                ps.setString(1, mobile);
                ps.setString(2, email);
                ps.setString(3, address);
                ps.setString(4, city);
                ps.setString(5, nominee);
                ps.setString(6, relation);
                ps.setInt(7, id);

                int i = ps.executeUpdate();
                
                System.out.println("UPDATE");

                System.out.println(id);

                con.close();

                response.sendRedirect(

                "ClientServlet");
                return;
            }

            // ================= INSERT =================
            String name = request.getParameter("client_name");
            String dob = request.getParameter("dob");            
            String mobile = request.getParameter("mobile_no");
            String email = request.getParameter("email");
            String address = request.getParameter("address");
            String city = request.getParameter("city");
            String nominee = request.getParameter("nominee");
            String relation = request.getParameter("nominee_relation");

            PreparedStatement ps = con.prepareStatement(
                    "INSERT INTO Client " +
                    "(client_name, DOB, mobile_no, email, address, city, join_date, nominee, nominee_relation) " +
                    "VALUES (?, ?, ?, ?, ?, ?, CURDATE(), ?, ?)"
            );

            ps.setString(1, name);
            ps.setString(2, dob);
            ps.setString(3, mobile);
            ps.setString(4, email);
            ps.setString(5, address);
            ps.setString(6, city);          
            ps.setString(7, nominee);
            ps.setString(8, relation);

            int i = ps.executeUpdate();
            
            System.out.println("INSERT");

            con.close();

            response.sendRedirect(

            "ClientServlet");

        } catch (Exception e) {
           e.printStackTrace();        
        }
    }
}