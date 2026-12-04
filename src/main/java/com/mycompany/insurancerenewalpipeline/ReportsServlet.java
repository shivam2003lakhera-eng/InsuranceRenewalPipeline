package com.mycompany.insurancerenewalpipeline;

import jakarta.servlet.RequestDispatcher;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;
import java.sql.*;
import java.util.*;

/**
 * Controller for Reporting & Analytical Intelligence:
 * Integrates directly with the reporting database (insurance_reporting_db)
 * to deliver true data-pipeline analytics:
 *  - Monthly Premium Collection Trend
 *  - Upcoming Policy Expiries (within 30 days)
 *  - Expired Policies
 *  - Missed Payments & Compliance Issues
 *  - Data Quality Audit Logs (Accepted vs Rejected Records)
 *  - Last Successful Pipeline Execution Telemetry
 */
@WebServlet(name = "ReportsServlet", urlPatterns = {"/ReportServlet", "/ReportsServlet"})
public class ReportsServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        Connection repCon = null;
        Statement st = null;
        ResultSet rs = null;

        List<Map<String, Object>> monthlyCollections = new ArrayList<>();
        List<Map<String, Object>> expiringPolicies = new ArrayList<>();
        List<Map<String, Object>> expiredPolicies = new ArrayList<>();
        List<Map<String, Object>> missedPayments = new ArrayList<>();
        List<Map<String, Object>> dataQualityAudit = new ArrayList<>();
        Map<String, Object> lastPipelineExecution = new HashMap<>();

        boolean isReportingDbAvailable = false;
        String reportingStatusNote = null;

        try {
            repCon = DBConnection.getReportingConnection();
            st = repCon.createStatement();
            isReportingDbAvailable = true;

            // 1. Monthly Premium Collections
            rs = st.executeQuery(
                    "SELECT year_num, month_num, month_name, total_collected, "
                    + "total_payments_count, void_reversed_count, void_reversed_amount "
                    + "FROM monthly_premium_summary ORDER BY year_num DESC, month_num DESC");
            while (rs.next()) {
                Map<String, Object> row = new HashMap<>();
                row.put("year", rs.getInt("year_num"));
                row.put("monthNum", rs.getInt("month_num"));
                row.put("monthName", rs.getString("month_name"));
                row.put("collected", rs.getDouble("total_collected"));
                row.put("paymentCount", rs.getInt("total_payments_count"));
                row.put("voidCount", rs.getInt("void_reversed_count"));
                row.put("voidAmount", rs.getDouble("void_reversed_amount"));
                monthlyCollections.add(row);
            }
            rs.close();

            // 2. Upcoming Policy Expiries (within 30 days)
            rs = st.executeQuery(
                    "SELECT p.policy_number, c.client_name, c.mobile_no, p.policy_type, "
                    + "p.expiry_date, p.days_to_expiry, p.premium_amount, p.premium_frequency, p.policy_status "
                    + "FROM dim_policy p JOIN dim_client c ON p.client_id = c.client_id "
                    + "WHERE p.is_expiring_30_days = TRUE AND p.is_expired = FALSE "
                    + "ORDER BY p.days_to_expiry ASC");
            while (rs.next()) {
                Map<String, Object> row = new HashMap<>();
                row.put("policyNumber", rs.getString("policy_number"));
                row.put("clientName", rs.getString("client_name"));
                row.put("mobileNo", rs.getString("mobile_no"));
                row.put("policyType", rs.getString("policy_type"));
                row.put("expiryDate", rs.getString("expiry_date"));
                row.put("daysToExpiry", rs.getInt("days_to_expiry"));
                row.put("premiumAmount", rs.getDouble("premium_amount"));
                row.put("premiumFrequency", rs.getString("premium_frequency"));
                row.put("policyStatus", rs.getString("policy_status"));
                expiringPolicies.add(row);
            }
            rs.close();

            // 3. Expired Policies
            rs = st.executeQuery(
                    "SELECT p.policy_number, c.client_name, c.mobile_no, c.email, p.policy_type, "
                    + "p.expiry_date, p.days_to_expiry, p.premium_amount "
                    + "FROM dim_policy p JOIN dim_client c ON p.client_id = c.client_id "
                    + "WHERE p.is_expired = TRUE ORDER BY p.expiry_date DESC");
            while (rs.next()) {
                Map<String, Object> row = new HashMap<>();
                row.put("policyNumber", rs.getString("policy_number"));
                row.put("clientName", rs.getString("client_name"));
                row.put("mobileNo", rs.getString("mobile_no"));
                row.put("email", rs.getString("email"));
                row.put("policyType", rs.getString("policy_type"));
                row.put("expiryDate", rs.getString("expiry_date"));
                row.put("daysToExpiry", rs.getInt("days_to_expiry"));
                row.put("premiumAmount", rs.getDouble("premium_amount"));
                expiredPolicies.add(row);
            }
            rs.close();

            // 4. Missed Payments & Payment Compliance
            rs = st.executeQuery(
                    "SELECT policy_number, client_name, policy_type, missed_payments_count, "
                    + "payment_compliance_ratio, risk_level, risk_factors "
                    + "FROM renewal_risk_analysis "
                    + "WHERE missed_payments_count > 0 OR payment_compliance_ratio < 100.0 "
                    + "ORDER BY missed_payments_count DESC, risk_score DESC");
            while (rs.next()) {
                Map<String, Object> row = new HashMap<>();
                row.put("policyNumber", rs.getString("policy_number"));
                row.put("clientName", rs.getString("client_name"));
                row.put("policyType", rs.getString("policy_type"));
                row.put("missedCount", rs.getInt("missed_payments_count"));
                row.put("complianceRatio", rs.getDouble("payment_compliance_ratio"));
                row.put("riskLevel", rs.getString("risk_level"));
                row.put("riskFactors", rs.getString("risk_factors"));
                missedPayments.add(row);
            }
            rs.close();

            // 5. Data Quality Audit Results
            rs = st.executeQuery(
                    "SELECT audit_id, execution_id, check_category, table_name, record_id, "
                    + "field_name, status, rejection_reason, detected_at "
                    + "FROM data_quality_audit ORDER BY audit_id DESC LIMIT 50");
            while (rs.next()) {
                Map<String, Object> row = new HashMap<>();
                row.put("auditId", rs.getInt("audit_id"));
                row.put("executionId", rs.getString("execution_id"));
                row.put("category", rs.getString("check_category"));
                row.put("tableName", rs.getString("table_name"));
                row.put("recordId", rs.getString("record_id"));
                row.put("fieldName", rs.getString("field_name"));
                row.put("status", rs.getString("status"));
                row.put("reason", rs.getString("rejection_reason"));
                row.put("detectedAt", rs.getString("detected_at"));
                dataQualityAudit.add(row);
            }
            rs.close();

            // 6. Last Pipeline Execution Telemetry
            rs = st.executeQuery(
                    "SELECT execution_id, start_time, end_time, duration_seconds, "
                    + "extracted_clients, extracted_policies, extracted_payments, "
                    + "accepted_records, rejected_records, loaded_records, status, error_message "
                    + "FROM etl_pipeline_log ORDER BY start_time DESC LIMIT 1");
            if (rs.next()) {
                lastPipelineExecution.put("executionId", rs.getString("execution_id"));
                lastPipelineExecution.put("startTime", rs.getString("start_time"));
                lastPipelineExecution.put("endTime", rs.getString("end_time"));
                lastPipelineExecution.put("duration", rs.getDouble("duration_seconds"));
                lastPipelineExecution.put("extractedClients", rs.getInt("extracted_clients"));
                lastPipelineExecution.put("extractedPolicies", rs.getInt("extracted_policies"));
                lastPipelineExecution.put("extractedPayments", rs.getInt("extracted_payments"));
                lastPipelineExecution.put("acceptedRecords", rs.getInt("accepted_records"));
                lastPipelineExecution.put("rejectedRecords", rs.getInt("rejected_records"));
                lastPipelineExecution.put("loadedRecords", rs.getInt("loaded_records"));
                lastPipelineExecution.put("status", rs.getString("status"));
                lastPipelineExecution.put("errorMessage", rs.getString("error_message"));
            }
            rs.close();

        } catch (Exception e) {
            isReportingDbAvailable = false;
            reportingStatusNote = "Reporting database currently offline or not yet initialized. Run the Python ETL pipeline to populate analytics. (" + e.getMessage() + ")";
            // Fallback for upcoming policies from operational DB so page remains functional
            fallbackToOperationalData(expiringPolicies);
        } finally {
            DBConnection.closeQuietly(rs);
            DBConnection.closeQuietly(st);
            DBConnection.closeQuietly(repCon);
        }

        request.setAttribute("isReportingDbAvailable", isReportingDbAvailable);
        request.setAttribute("reportingStatusNote", reportingStatusNote);
        request.setAttribute("monthlyCollections", monthlyCollections);
        request.setAttribute("expiringPolicies", expiringPolicies);
        request.setAttribute("expiredPolicies", expiredPolicies);
        request.setAttribute("missedPayments", missedPayments);
        request.setAttribute("dataQualityAudit", dataQualityAudit);
        request.setAttribute("lastPipelineExecution", lastPipelineExecution);

        RequestDispatcher rd = request.getRequestDispatcher("Reports.jsp");
        rd.forward(request, response);
    }

    private void fallbackToOperationalData(List<Map<String, Object>> expiringPolicies) {
        Connection opCon = null;
        Statement opSt = null;
        ResultSet opRs = null;
        try {
            opCon = DBConnection.getOperationalConnection();
            opSt = opCon.createStatement();
            opRs = opSt.executeQuery(
                    "SELECT p.policy_number, c.client_name, c.mobile_no, p.policy_type, "
                    + "p.expiry_date, DATEDIFF(p.expiry_date, CURDATE()) AS days_to_expiry, "
                    + "p.premium_amount, p.premium_frequency, p.policy_status "
                    + "FROM Policy p JOIN Client c ON p.client_id = c.client_id "
                    + "WHERE p.expiry_date BETWEEN CURDATE() AND DATE_ADD(CURDATE(), INTERVAL 30 DAY) "
                    + "ORDER BY p.expiry_date ASC");
            while (opRs.next()) {
                Map<String, Object> row = new HashMap<>();
                row.put("policyNumber", opRs.getString("policy_number"));
                row.put("clientName", opRs.getString("client_name"));
                row.put("mobileNo", opRs.getString("mobile_no"));
                row.put("policyType", opRs.getString("policy_type"));
                row.put("expiryDate", opRs.getString("expiry_date"));
                row.put("daysToExpiry", opRs.getInt("days_to_expiry"));
                row.put("premiumAmount", opRs.getDouble("premium_amount"));
                row.put("premiumFrequency", opRs.getString("premium_frequency"));
                row.put("policyStatus", opRs.getString("policy_status"));
                expiringPolicies.add(row);
            }
        } catch (Exception ignore) {
        } finally {
            DBConnection.closeQuietly(opRs);
            DBConnection.closeQuietly(opSt);
            DBConnection.closeQuietly(opCon);
        }
    }
}