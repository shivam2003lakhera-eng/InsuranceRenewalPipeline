package com.mycompany.insurancerenewalpipeline;

import jakarta.servlet.RequestDispatcher;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;
import java.sql.*;
import java.util.*;

/**
 * Controller for Renewal Analytics & Risk Profiling:
 * Reads calculated renewal risk, churn probability, and expiry forecasts
 * from the reporting database (insurance_reporting_db).
 */
@WebServlet(name = "RenewalAnalyticsServlet", urlPatterns = {"/RenewalAnalyticsServlet"})
public class RenewalAnalyticsServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        Connection repCon = null;
        Statement st = null;
        ResultSet rs = null;

        int expire7 = 0;
        int expire30 = 0;
        int expire60 = 0;
        int criticalRiskCount = 0;
        int highRiskCount = 0;
        int mediumRiskCount = 0;
        int lowRiskCount = 0;
        double avgRiskScore = 0.0;

        List<Map<String, Object>> riskList = new ArrayList<>();
        boolean isReportingDbAvailable = false;
        String statusMessage = null;

        try {
            repCon = DBConnection.getReportingConnection();
            st = repCon.createStatement();
            isReportingDbAvailable = true;

            // 1. Expiry Horizons from dim_policy
            rs = st.executeQuery("SELECT "
                    + "SUM(CASE WHEN days_to_expiry BETWEEN 0 AND 7 AND is_expired = FALSE THEN 1 ELSE 0 END), "
                    + "SUM(CASE WHEN days_to_expiry BETWEEN 0 AND 30 AND is_expired = FALSE THEN 1 ELSE 0 END), "
                    + "SUM(CASE WHEN days_to_expiry BETWEEN 0 AND 60 AND is_expired = FALSE THEN 1 ELSE 0 END) "
                    + "FROM dim_policy WHERE policy_status = 'ACTIVE'");
            if (rs.next()) {
                expire7 = rs.getInt(1);
                expire30 = rs.getInt(2);
                expire60 = rs.getInt(3);
            }
            rs.close();

            // 2. Risk Distribution Counts and Average Score
            rs = st.executeQuery("SELECT "
                    + "SUM(CASE WHEN risk_level = 'CRITICAL' THEN 1 ELSE 0 END), "
                    + "SUM(CASE WHEN risk_level = 'HIGH' THEN 1 ELSE 0 END), "
                    + "SUM(CASE WHEN risk_level = 'MEDIUM' THEN 1 ELSE 0 END), "
                    + "SUM(CASE WHEN risk_level = 'LOW' THEN 1 ELSE 0 END), "
                    + "IFNULL(AVG(risk_score), 0) "
                    + "FROM renewal_risk_analysis");
            if (rs.next()) {
                criticalRiskCount = rs.getInt(1);
                highRiskCount = rs.getInt(2);
                mediumRiskCount = rs.getInt(3);
                lowRiskCount = rs.getInt(4);
                avgRiskScore = rs.getDouble(5);
            }
            rs.close();

            // 3. Top High & Critical Risk Policies with Actionable Recommendations
            rs = st.executeQuery("SELECT * FROM renewal_risk_analysis "
                    + "ORDER BY risk_score DESC, days_until_expiry ASC");
            while (rs.next()) {
                Map<String, Object> row = new HashMap<>();
                row.put("riskId", rs.getInt("risk_id"));
                row.put("policyId", rs.getInt("policy_id"));
                row.put("policyNumber", rs.getString("policy_number"));
                row.put("clientName", rs.getString("client_name"));
                row.put("policyType", rs.getString("policy_type"));
                row.put("expiryDate", rs.getString("expiry_date"));
                row.put("daysUntilExpiry", rs.getInt("days_until_expiry"));
                row.put("complianceRatio", rs.getDouble("payment_compliance_ratio"));
                row.put("missedCount", rs.getInt("missed_payments_count"));
                row.put("riskScore", rs.getDouble("risk_score"));
                row.put("riskLevel", rs.getString("risk_level"));
                row.put("riskFactors", rs.getString("risk_factors"));
                row.put("recommendedAction", rs.getString("recommended_action"));
                riskList.add(row);
            }
            rs.close();

        } catch (Exception e) {
            isReportingDbAvailable = false;
            statusMessage = "Reporting database offline or not yet synchronized. Falling back to operational estimates. Run the Python ETL pipeline to compute risk profiles.";
            // Fallback calculations from operational database
            int[] expiries = fallbackOperationalExpiries();
            expire7 = expiries[0];
            expire30 = expiries[1];
        } finally {
            DBConnection.closeQuietly(rs);
            DBConnection.closeQuietly(st);
            DBConnection.closeQuietly(repCon);
        }

        request.setAttribute("isReportingDbAvailable", isReportingDbAvailable);
        request.setAttribute("statusMessage", statusMessage);
        request.setAttribute("expire7", expire7);
        request.setAttribute("expire30", expire30);
        request.setAttribute("expire60", expire60);
        request.setAttribute("criticalRiskCount", criticalRiskCount);
        request.setAttribute("highRiskCount", highRiskCount);
        request.setAttribute("mediumRiskCount", mediumRiskCount);
        request.setAttribute("lowRiskCount", lowRiskCount);
        request.setAttribute("avgRiskScore", String.format(Locale.US, "%.1f", avgRiskScore));
        request.setAttribute("riskList", riskList);

        RequestDispatcher rd = request.getRequestDispatcher("RenewalAnalytics.jsp");
        rd.forward(request, response);
    }

    private int[] fallbackOperationalExpiries() {
        Connection opCon = null;
        Statement opSt = null;
        ResultSet opRs = null;
        int exp7 = 0;
        int exp30 = 0;
        try {
            opCon = DBConnection.getOperationalConnection();
            opSt = opCon.createStatement();
            opRs = opSt.executeQuery("SELECT "
                    + "SUM(CASE WHEN expiry_date BETWEEN CURDATE() AND DATE_ADD(CURDATE(), INTERVAL 7 DAY) THEN 1 ELSE 0 END), "
                    + "SUM(CASE WHEN expiry_date BETWEEN CURDATE() AND DATE_ADD(CURDATE(), INTERVAL 30 DAY) THEN 1 ELSE 0 END) "
                    + "FROM Policy WHERE policy_status = 'ACTIVE'");
            if (opRs.next()) {
                exp7 = opRs.getInt(1);
                exp30 = opRs.getInt(2);
            }
        } catch (Exception ignore) {
        } finally {
            DBConnection.closeQuietly(opRs);
            DBConnection.closeQuietly(opSt);
            DBConnection.closeQuietly(opCon);
        }
        return new int[]{exp7, exp30};
    }
}