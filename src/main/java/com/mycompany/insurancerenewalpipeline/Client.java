package com.mycompany.insurancerenewalpipeline;

import java.io.Serializable;

/**
 * Domain Model representing an Insurance Client.
 * Supports status tracking ('ACTIVE' / 'INACTIVE') for soft-deletion compliance.
 */
public class Client implements Serializable {

    private static final long serialVersionUID = 1L;

    private int clientId;
    private String clientName;
    private String dob;
    private String mobileNo;
    private String email;
    private String address;
    private String city;
    private String joinDate;
    private String nominee;
    private String nomineeRelation;
    private String status = "ACTIVE"; // Default ACTIVE

    public Client() {
    }

    public Client(int clientId, String clientName, String dob, String mobileNo, String email,
                  String address, String city, String joinDate, String nominee,
                  String nomineeRelation, String status) {
        this.clientId = clientId;
        this.clientName = clientName;
        this.dob = dob;
        this.mobileNo = mobileNo;
        this.email = email;
        this.address = address;
        this.city = city;
        this.joinDate = joinDate;
        this.nominee = nominee;
        this.nomineeRelation = nomineeRelation;
        this.status = (status != null && !status.trim().isEmpty()) ? status.toUpperCase() : "ACTIVE";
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

    public String getDob() {
        return dob;
    }

    public void setDob(String dob) {
        this.dob = dob;
    }

    public String getMobileNo() {
        return mobileNo;
    }

    public void setMobileNo(String mobileNo) {
        this.mobileNo = mobileNo;
    }

    public String getEmail() {
        return email;
    }

    public void setEmail(String email) {
        this.email = email;
    }

    public String getAddress() {
        return address;
    }

    public void setAddress(String address) {
        this.address = address;
    }

    public String getCity() {
        return city;
    }

    public void setCity(String city) {
        this.city = city;
    }

    public String getJoinDate() {
        return joinDate;
    }

    public void setJoinDate(String joinDate) {
        this.joinDate = joinDate;
    }

    public String getNominee() {
        return nominee;
    }

    public void setNominee(String nominee) {
        this.nominee = nominee;
    }

    public String getNomineeRelation() {
        return nomineeRelation;
    }

    public void setNomineeRelation(String nomineeRelation) {
        this.nomineeRelation = nomineeRelation;
    }

    public String getStatus() {
        return status;
    }

    public void setStatus(String status) {
        this.status = (status != null && !status.trim().isEmpty()) ? status.toUpperCase() : "ACTIVE";
    }

    public boolean isActive() {
        return "ACTIVE".equalsIgnoreCase(this.status);
    }
}