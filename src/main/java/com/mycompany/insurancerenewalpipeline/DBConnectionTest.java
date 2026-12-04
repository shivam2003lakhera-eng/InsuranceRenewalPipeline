package com.mycompany.insurancerenewalpipeline;

import java.sql.Connection;

public class DBConnectionTest {

    public static void main(String[] args) {

        try (
            Connection operational = DBConnection.getOperationalConnection();
            Connection reporting = DBConnection.getReportingConnection()
        ) {
            System.out.println("[CONNECTED] Operational Database");
            System.out.println("[CONNECTED] Reporting Database");
            System.out.println("Both database connections successful!");

        } catch (Exception e) {
            System.out.println("[FAILED] Database connection test");
            e.printStackTrace();
        }
    }
}
