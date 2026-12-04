
package com.mycompany.insurancerenewalpipeline;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;
import java.util.logging.Level;
import java.util.logging.Logger;

/**
 * Centralized JDBC Connection Factory for Operational and Reporting Databases.
 *
 * Database credentials must be supplied through environment variables.
 * No hardcoded credentials or insecure fallback passwords are used.
 */
public class DBConnection {

    private static final Logger LOGGER =
            Logger.getLogger(DBConnection.class.getName());

    private static final String DRIVER_CLASS =
            "com.mysql.cj.jdbc.Driver";

    static {
        try {
            Class.forName(DRIVER_CLASS);
        } catch (ClassNotFoundException e) {
            LOGGER.log(
                    Level.SEVERE,
                    "MySQL JDBC Driver not found in classpath: "
                            + DRIVER_CLASS,
                    e
            );
        }
    }

    // ============================================================
    // Operational Database Configuration
    // ============================================================

    private static String getOperationalUrl() {
        String host = getEnvOrDefault(
                "OPERATIONAL_DB_HOST", "localhost");

        String port = getEnvOrDefault(
                "OPERATIONAL_DB_PORT", "3306");

        String dbName = getEnvOrDefault(
                "OPERATIONAL_DB_NAME", "insurance_db");

        String defaultUrl = "jdbc:mysql://" + host + ":" + port
                + "/" + dbName
                + "?useSSL=false"
                + "&allowPublicKeyRetrieval=true"
                + "&serverTimezone=UTC"
                + "&characterEncoding=UTF-8";

        return getEnvOrDefault(
                "OPERATIONAL_DB_URL", defaultUrl);
    }

    private static String getOperationalUser() {
        return getRequiredEnv("OPERATIONAL_DB_USER");
    }

    private static String getOperationalPassword() {
        return getRequiredEnv("OPERATIONAL_DB_PASSWORD");
    }

    /**
     * Obtains a connection to the operational database.
     */
    public static Connection getOperationalConnection()
            throws SQLException {

        return DriverManager.getConnection(
                getOperationalUrl(),
                getOperationalUser(),
                getOperationalPassword()
        );
    }

    // ============================================================
    // Reporting Database Configuration
    // ============================================================

    private static String getReportingUrl() {
        String host = getEnvOrDefault(
                "REPORTING_DB_HOST", "localhost");

        String port = getEnvOrDefault(
                "REPORTING_DB_PORT", "3306");

        String dbName = getEnvOrDefault(
                "REPORTING_DB_NAME", "insurance_reporting_db");

        String defaultUrl = "jdbc:mysql://" + host + ":" + port
                + "/" + dbName
                + "?useSSL=false"
                + "&allowPublicKeyRetrieval=true"
                + "&serverTimezone=UTC"
                + "&characterEncoding=UTF-8";

        return getEnvOrDefault(
                "REPORTING_DB_URL", defaultUrl);
    }

    private static String getReportingUser() {
        return getRequiredEnv("REPORTING_DB_USER");
    }

    private static String getReportingPassword() {
        return getRequiredEnv("REPORTING_DB_PASSWORD");
    }

    /**
     * Obtains a connection to the reporting database.
     */
    public static Connection getReportingConnection()
            throws SQLException {

        return DriverManager.getConnection(
                getReportingUrl(),
                getReportingUser(),
                getReportingPassword()
        );
    }

    // ============================================================
    // Environment Configuration Utilities
    // ============================================================

    /**
     * Retrieves a required configuration value.
     * Throws an exception if the value is missing or empty.
     */
    private static String getRequiredEnv(String key) {

        String value = getEnvOrDefault(key, null);

        if (value == null || value.isBlank()) {
            throw new IllegalStateException(
                    "Missing required database configuration: " + key
            );
        }

        return value;
    }

    /**
     * Reads configuration from environment variables first,
     * then Java system properties.
     */
    private static String getEnvOrDefault(
            String key, String defaultValue) {

        String value = System.getenv(key);

        if (value == null || value.isBlank()) {
            value = System.getProperty(key);
        }

        return (value != null && !value.isBlank())
                ? value.trim()
                : defaultValue;
    }

    // ============================================================
    // JDBC Resource Management
    // ============================================================

    /**
     * Safely closes JDBC resources.
     */
    public static void closeQuietly(AutoCloseable resource) {

        if (resource != null) {
            try {
                resource.close();
            } catch (Exception e) {
                LOGGER.log(
                        Level.FINE,
                        "Error closing database resource",
                        e
                );
            }
        }
    }
}
