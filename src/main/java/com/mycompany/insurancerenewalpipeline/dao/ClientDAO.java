/*
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
 * Click nbfs://nbhost/SystemFileSystem/Templates/Classes/Class.java to edit this template
 */
package com.mycompany.insurancerenewalpipeline.dao;

import com.mycompany.insurancerenewalpipeline.model.Client;
import com.mycompany.insurancerenewalpipeline.util.DBConnection;

import java.sql.*;
import java.util.ArrayList;

public class ClientDAO {

    public ArrayList<Client> getAllClients() {

        ArrayList<Client> clients = new ArrayList<>();

        try {

            Connection con = DBConnection.getConnection();

            PreparedStatement ps =
                    con.prepareStatement("SELECT * FROM client");

            ResultSet rs = ps.executeQuery();

            while (rs.next()) {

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

                clients.add(c);
                

            }

            rs.close();
            ps.close();
            con.close();

        } catch (Exception e) {

            e.printStackTrace();

        }

        return clients;

    }

    
    public Client getClientById(int clientId) {

    Client client = null;

    try {

        Connection con = DBConnection.getConnection();

        PreparedStatement ps = con.prepareStatement(
                "SELECT * FROM Client WHERE client_id = ?"
        );

        ps.setInt(1, clientId);

        ResultSet rs = ps.executeQuery();

        if (rs.next()) {

            client = new Client();

            client.setClientId(rs.getInt("client_id"));
            client.setClientName(rs.getString("client_name"));
            client.setDob(rs.getString("dob"));
            client.setMobileNo(rs.getString("mobile_no"));
            client.setEmail(rs.getString("email"));
            client.setAddress(rs.getString("address"));
            client.setCity(rs.getString("city"));
            client.setJoinDate(rs.getString("join_date"));
            client.setNominee(rs.getString("nominee"));
            client.setNomineeRelation(rs.getString("nominee_relation"));

        }

        rs.close();
        ps.close();
        con.close();

    } catch (Exception e) {

        e.printStackTrace();

    }

    return client;
}
    
    public boolean addClient(Client client) {

    try {

        Connection con = DBConnection.getConnection();

        PreparedStatement ps = con.prepareStatement(

                "INSERT INTO Client " +
                "(client_name, DOB, mobile_no, email, address, city, join_date, nominee, nominee_relation) " +
                "VALUES (?, ?, ?, ?, ?, ?, CURDATE(), ?, ?)");

        ps.setString(1, client.getClientName());
        ps.setString(2, client.getDob());
        ps.setString(3, client.getMobileNo());
        ps.setString(4, client.getEmail());
        ps.setString(5, client.getAddress());
        ps.setString(6, client.getCity());
        ps.setString(7, client.getNominee());
        ps.setString(8, client.getNomineeRelation());

        int rows = ps.executeUpdate();

        ps.close();
        con.close();

        return rows > 0;

    } catch (Exception e) {

        e.printStackTrace();

    }

    return false;
}
    
    public boolean updateClient(Client client) {

    try {

        Connection con = DBConnection.getConnection();

        PreparedStatement ps = con.prepareStatement(
                "UPDATE Client SET mobile_no=?, email=?, address=?, city=?, nominee=?, nominee_relation=? WHERE client_id=?"
        );

        ps.setString(1, client.getMobileNo());
        ps.setString(2, client.getEmail());
        ps.setString(3, client.getAddress());
        ps.setString(4, client.getCity());
        ps.setString(5, client.getNominee());
        ps.setString(6, client.getNomineeRelation());
        ps.setInt(7, client.getClientId());

        int rows = ps.executeUpdate();

        ps.close();
        con.close();

        return rows > 0;

    } catch (Exception e) {

        e.printStackTrace();

    }

    return false;
}
}