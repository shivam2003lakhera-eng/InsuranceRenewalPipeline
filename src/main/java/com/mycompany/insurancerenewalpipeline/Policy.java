package com.mycompany.insurancerenewalpipeline;

import java.io.Serializable;

/**
 * Domain Model representing an Insurance Policy.
 * Supports renewal lineage tracking via parentPolicyId.
 */
public class Policy implements Serializable {

    private static final long serialVersionUID = 1L;

    private int policyId;
    private String policyNumber;
    private int clientId;
    private String clientName;
    private String policyType;
    private double premiumAmount;
    private String premiumFrequency;
    private String startDate;
    private String expiryDate;
    private String policyStatus = "ACTIVE";
    private Integer parentPolicyId; // NULL for original policies, set on renewal

    public Policy() {
    }

    public Policy(int policyId, String policyNumber, int clientId, String clientName,
                  String policyType, double premiumAmount, String premiumFrequency,
                  String startDate, String expiryDate, String policyStatus, Integer parentPolicyId) {
        this.policyId = policyId;
        this.policyNumber = policyNumber;
        this.clientId = clientId;
        this.clientName = clientName;
        this.policyType = policyType;
        this.premiumAmount = premiumAmount;
        this.premiumFrequency = premiumFrequency;
        this.startDate = startDate;
        this.expiryDate = expiryDate;
        this.policyStatus = policyStatus;
        this.parentPolicyId = parentPolicyId;
    }

    public int getPolicyId() {
        return policyId;
    }

    public void setPolicyId(int policyId) {
        this.policyId = policyId;
    }

    public String getPolicyNumber() {
        return policyNumber;
    }

    public void setPolicyNumber(String policyNumber) {
        this.policyNumber = policyNumber;
    }

    public int getClientId() {
        return clientId;
    }

    public void setClientId(int clientId) {
        this.clientId = clientId;
    }

    public String getClientName() {
        return clientName;
    }

    public void setClientName(String clientName) {
        this.clientName = clientName;
    }

    public String getPolicyType() {
        return policyType;
    }

    public void setPolicyType(String policyType) {
        this.policyType = policyType;
    }

    public double getPremiumAmount() {
        return premiumAmount;
    }

    public void setPremiumAmount(double premiumAmount) {
        this.premiumAmount = premiumAmount;
    }

    public String getPremiumFrequency() {
        return premiumFrequency;
    }

    public void setPremiumFrequency(String premiumFrequency) {
        this.premiumFrequency = premiumFrequency;
    }

    public String getStartDate() {
        return startDate;
    }

    public void setStartDate(String startDate) {
        this.startDate = startDate;
    }

    public String getExpiryDate() {
        return expiryDate;
    }

    public void setExpiryDate(String expiryDate) {
        this.expiryDate = expiryDate;
    }

    public String getPolicyStatus() {
        return policyStatus;
    }

    public void setPolicyStatus(String policyStatus) {
        this.policyStatus = policyStatus;
    }

    public Integer getParentPolicyId() {
        return parentPolicyId;
    }

    public void setParentPolicyId(Integer parentPolicyId) {
        this.parentPolicyId = parentPolicyId;
    }

    public boolean isRenewed() {
        return "RENEWED".equalsIgnoreCase(this.policyStatus);
    }
}
