/*
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
 * Click nbfs://nbhost/SystemFileSystem/Templates/Classes/Class.java to edit this template
 */

package com.mycompany.insurancerenewalpipeline.dao;

import com.mycompany.insurancerenewalpipeline.model.Payment;
import com.mycompany.insurancerenewalpipeline.util.DBConnection;

import java.sql.*;
import java.util.ArrayList;

public class PaymentDAO {

    public ArrayList<Payment> getAllPayments() {

    ArrayList<Payment> payments = new ArrayList<>();

    try {

        Connection con = DBConnection.getConnection();

        PreparedStatement ps = con.prepareStatement(
        "SELECT pay.*, " +
        "po.policy_number, " +
        "po.client_id, " +
        "c.client_name " +
        "FROM Payment pay " +
        "JOIN Policy po ON pay.policy_id = po.policy_id " +
        "JOIN Client c ON po.client_id = c.client_id");
        ResultSet rs = ps.executeQuery();

        while (rs.next()) {

        Payment payment = new Payment();

        payment.setPaymentId(rs.getInt("payment_id"));
        payment.setPolicyId(rs.getInt("policy_id"));
        payment.setClientId(rs.getInt("client_id"));
        payment.setClientName(rs.getString("client_name"));  
        payment.setPolicyNumber(rs.getString("policy_number"));
        payment.setPaymentDate(rs.getString("payment_date"));
        payment.setPaymentAmount(rs.getDouble("payment_amount"));
        payment.setPaymentMode(rs.getString("payment_mode"));
        String ref = rs.getString("transaction_reference");
        payment.setTransactionReference(ref == null ? "" : ref);
        payment.setPaymentStatus(rs.getString("payment_status"));
        payment.setRemark(rs.getString("remarks"));

        payments.add(payment);
        }

        rs.close();
        ps.close();
        con.close();

    } catch (Exception e) {
        e.printStackTrace();
    }

    return payments;
}
    public Payment getPaymentById(int paymentId) {

    Payment payment = null;

    try {

        Connection con = DBConnection.getConnection();

        PreparedStatement ps = con.prepareStatement(

            "SELECT pay.*, p.policy_number, p.client_id, c.client_name " +
            "FROM Payment pay " +
            "JOIN Policy p ON pay.policy_id = p.policy_id " +
            "JOIN Client c ON p.client_id = c.client_id " +
            "WHERE pay.payment_id = ?"

        );

        ps.setInt(1, paymentId);

        ResultSet rs = ps.executeQuery();

        if (rs.next()) {

            payment = new Payment();

            payment.setPaymentId(rs.getInt("payment_id"));
            payment.setPolicyId(rs.getInt("policy_id"));
            payment.setClientId(rs.getInt("client_id"));
            payment.setClientName(rs.getString("client_name"));
            payment.setPolicyNumber(rs.getString("policy_number"));
            payment.setPaymentDate(rs.getString("payment_date"));
            payment.setPaymentAmount(rs.getDouble("payment_amount"));
            payment.setPaymentMode(rs.getString("payment_mode"));
            payment.setTransactionReference(rs.getString("transaction_reference"));
            payment.setPaymentStatus(rs.getString("payment_status"));
            payment.setRemark(rs.getString("remarks"));
        }

        rs.close();
        ps.close();
        con.close();

    } catch (Exception e) {
        e.printStackTrace();
    }

    return payment;
}

         
    public boolean addPayment(Payment payment) {

    try {

        Connection con = DBConnection.getConnection();

        PreparedStatement ps = con.prepareStatement(

            "INSERT INTO Payment " +
            "(policy_id, payment_date, payment_amount, payment_mode, transaction_reference, payment_status, remarks) " +
            "VALUES (?, ?, ?, ?, ?, ?, ?)"

        );

        ps.setInt(1, payment.getPolicyId());
        ps.setString(2, payment.getPaymentDate());
        ps.setDouble(3, payment.getPaymentAmount());
        ps.setString(4, payment.getPaymentMode());
        if(payment.getTransactionReference() == null){
            ps.setNull(5, Types.VARCHAR);
        }else{
            ps.setString(5, payment.getTransactionReference());
        }
        ps.setString(6, payment.getPaymentStatus());
        ps.setString(7, payment.getRemark());

        int rows = ps.executeUpdate();

        ps.close();
        con.close();

        return rows > 0;

    } catch (Exception e) {
        e.printStackTrace();
    }

    return false;
}
    
public boolean updatePayment(Payment payment) {

    try {

        Connection con = DBConnection.getConnection();

        PreparedStatement ps = con.prepareStatement(

            "UPDATE Payment SET " +
            "payment_date=?, " +
            "payment_amount=?, " +
            "payment_mode=?, " +
            "transaction_reference=?, " +
            "payment_status=?, " +
            "remarks=? " +
            "WHERE payment_id=?"

        );

        ps.setString(1, payment.getPaymentDate());
        ps.setDouble(2, payment.getPaymentAmount());
        ps.setString(3, payment.getPaymentMode());
        if(payment.getTransactionReference() == null){
            ps.setNull(4, Types.VARCHAR);
        }else{
            ps.setString(4, payment.getTransactionReference());
        }
        ps.setString(5, payment.getPaymentStatus());
        ps.setString(6, payment.getRemark());
        ps.setInt(7, payment.getPaymentId());

        int rows = ps.executeUpdate();

        ps.close();
        con.close();

        return rows > 0;

    } catch (SQLException e) {
    System.out.println("SQL Error: " + e.getMessage());
    e.printStackTrace();
}

    return false;
}
}

