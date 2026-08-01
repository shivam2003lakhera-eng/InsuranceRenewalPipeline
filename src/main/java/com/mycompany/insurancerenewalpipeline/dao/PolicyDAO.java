/*
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
 * Click nbfs://nbhost/SystemFileSystem/Templates/Classes/Class.java to edit this template
 */
package com.mycompany.insurancerenewalpipeline.dao;

import com.mycompany.insurancerenewalpipeline.model.Policy;
import com.mycompany.insurancerenewalpipeline.util.DBConnection;

import java.sql.*;
import java.util.ArrayList;

public class PolicyDAO {

    public ArrayList<Policy> getAllPolicies() {

        ArrayList<Policy> policies = new ArrayList<>();

        try {

            Connection con = DBConnection.getConnection();

            PreparedStatement ps = con.prepareStatement(
                    "SELECT p.*, c.client_name " +
                    "FROM Policy p " +
                    "JOIN Client c ON p.client_id = c.client_id");

            ResultSet rs = ps.executeQuery();

            while (rs.next()) {

                Policy c = new Policy();
             
                c.setPolicyId(rs.getInt("policy_id"));
                c.setClientId(rs.getInt("client_id"));
                c.setOldPolicyId(rs.getInt("parent_policy_id"));
                c.setPolicyNumber(rs.getString("policy_number"));
                c.setPolicyType(rs.getString("policy_type"));
                c.setPremiumAmount(rs.getDouble("premium_amount"));
                c.setPremiumFrequency(rs.getString("premium_frequency"));
                c.setStartDate(rs.getString("start_date"));
                c.setExpiryDate(rs.getString("expiry_date"));
                c.setPolicyStatus(rs.getString("policy_status"));
                c.setClientName(rs.getString("client_name"));
                
                policies.add(c);
                

            }

            rs.close();
            ps.close();
            con.close();

        } catch (Exception e) {

            e.printStackTrace();

        }

        return policies;

    }
     public Policy getPolicyById(int policyId) {

    Policy policy = null;

    try {

        Connection con = DBConnection.getConnection();

        PreparedStatement ps = con.prepareStatement(
                "SELECT p.*, c.client_name FROM Policy p "+
                        "JOIN Client c "+
                        "ON p.client_id = c.client_id "+
                        "WHERE p.policy_id = ? ");

        ps.setInt(1, policyId);

        ResultSet rs = ps.executeQuery();

        if (rs.next()) {

            Policy c = new Policy();
                
                c.setPolicyId(rs.getInt("policy_id"));
                c.setClientId(rs.getInt("client_id"));
                c.setOldPolicyId(rs.getInt("parent_policy_id"));
                c.setPolicyNumber(rs.getString("policy_number"));
                c.setPolicyType(rs.getString("policy_type"));
                c.setPremiumAmount(rs.getDouble("premium_amount"));
                c.setPremiumFrequency(rs.getString("premium_frequency"));
                c.setStartDate(rs.getString("start_date"));
                c.setExpiryDate(rs.getString("expiry_date"));
                c.setPolicyStatus(rs.getString("policy_status"));
                c.setClientName(rs.getString("client_name"));
                
                 policy = c;

        }

        rs.close();
        ps.close();
        con.close();

    } catch (Exception e) {

        e.printStackTrace();

    }

    return policy;
}

         
    public boolean addPolicy(Policy policy) {

    try {

        Connection con = DBConnection.getConnection();

        PreparedStatement ps = con.prepareStatement(
                         "INSERT INTO Policy " +
                         "(client_id,  parent_policy_id, policy_number, policy_type, premium_amount, " +
                         "premium_frequency, start_date, expiry_date, policy_status) " +
                         "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)");

       ps.setInt(1, policy.getClientId());

        if (policy.getOldPolicyId() == 0) {
            ps.setNull(2, java.sql.Types.INTEGER);
        } else {
            ps.setInt(2, policy.getOldPolicyId());
        }

        ps.setString(3, policy.getPolicyNumber());
        ps.setString(4, policy.getPolicyType());
        ps.setDouble(5, policy.getPremiumAmount());
        ps.setString(6, policy.getPremiumFrequency());
        ps.setString(7, policy.getStartDate());
        ps.setString(8, policy.getExpiryDate());
        ps.setString(9, policy.getPolicyStatus());

        int rows = ps.executeUpdate();

        ps.close();
        con.close();

        return rows > 0;

    } catch (Exception e) {

        e.printStackTrace();

    }

    return false;
}
    
    public boolean updatePolicy(Policy policy) {

    try {

        Connection con = DBConnection.getConnection();

        PreparedStatement ps = con.prepareStatement(
                "UPDATE Policy SET " +
                "premium_amount=?, " +
                "premium_frequency=?, " +
                "expiry_date=?, " +
                "policy_status=? " +
                "WHERE policy_id=?");

        ps.setDouble(1, policy.getPremiumAmount());
        ps.setString(2, policy.getPremiumFrequency());
        ps.setString(3, policy.getExpiryDate());
        ps.setString(4, policy.getPolicyStatus());
        ps.setInt(5, policy.getPolicyId());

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
