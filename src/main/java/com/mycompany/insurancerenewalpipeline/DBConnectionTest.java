/*
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
 * Click nbfs://nbhost/SystemFileSystem/Templates/Classes/Class.java to edit this template
 */
package com.mycompany.insurancerenewalpipeline;

import java.sql.Connection;
import java.sql.DriverManager;

public class DBConnectionTest {

    public static void main(String[] args) {

        try {

            Connection con = DriverManager.getConnection(
                    "jdbc:mysql://localhost:3306/Insurance_db",
                    "root",
                    "2003"
            );

            System.out.println("Connection Successful!");

            con.close();

        } catch (Exception e) {

            System.out.println("Connection Failed!");
            System.out.println(e.getMessage());

        }

    }
}