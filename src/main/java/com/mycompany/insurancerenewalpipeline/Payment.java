package com.mycompany.insurancerenewalpipeline;

import java.io.Serializable;

/**
 * Domain Model representing a Premium Payment transaction.
 * Supports status tracking ('COMPLETED', 'PENDING', 'FAILED', 'VOID', 'REVERSED').
 */
public class Payment implements Serializable {

    private static final long serialVersionUID = 1L;

    private int paymentId;
    private int policyId;
    private String policyNumber;
    private int clientId;
    private String clientName;
    private String paymentDate;
    private double paymentAmount;
    private String paymentMode;
    private String paymentStatus = "COMPLETED";
    private String remark;
    private String transactionRef;

    public Payment() {
    }

    public Payment(int paymentId, int policyId, String policyNumber, int clientId,
                   String clientName, String paymentDate, double paymentAmount,
                   String paymentMode, String paymentStatus, String remark, String transactionRef) {
        this.paymentId = paymentId;
        this.policyId = policyId;
        this.policyNumber = policyNumber;
        this.clientId = clientId;
        this.clientName = clientName;
        this.paymentDate = paymentDate;
        this.paymentAmount = paymentAmount;
        this.paymentMode = paymentMode;
        this.paymentStatus = paymentStatus;
        this.remark = remark;
        this.transactionRef = transactionRef;
    }

    public int getPaymentId() {
        return paymentId;
    }

    public void setPaymentId(int paymentId) {
        this.paymentId = paymentId;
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

    public String getPaymentDate() {
        return paymentDate;
    }

    public void setPaymentDate(String paymentDate) {
        this.paymentDate = paymentDate;
    }

    public double getPaymentAmount() {
        return paymentAmount;
    }

    public void setPaymentAmount(double paymentAmount) {
        this.paymentAmount = paymentAmount;
    }

    public String getPaymentMode() {
        return paymentMode;
    }

    public void setPaymentMode(String paymentMode) {
        this.paymentMode = paymentMode;
    }

    public String getPaymentStatus() {
        return paymentStatus;
    }

    public void setPaymentStatus(String paymentStatus) {
        this.paymentStatus = paymentStatus;
    }

    public String getRemark() {
        return remark;
    }

    public void setRemark(String remark) {
        this.remark = remark;
    }

    public String getTransactionRef() {
        return transactionRef;
    }

    public void setTransactionRef(String transactionRef) {
        this.transactionRef = transactionRef;
    }

    public boolean isVoidOrReversed() {
        return "VOID".equalsIgnoreCase(this.paymentStatus) || "REVERSED".equalsIgnoreCase(this.paymentStatus);
    }
}
