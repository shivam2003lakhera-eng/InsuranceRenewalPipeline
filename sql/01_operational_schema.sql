-- ============================================================================
-- Insurance Renewal Data Pipeline - Operational Database Schema
-- Database: insurance_db
-- Technology: MySQL 8.0+ / MariaDB 10.5+
-- ============================================================================

CREATE DATABASE IF NOT EXISTS insurance_db
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_unicode_ci;

USE insurance_db;

-- ----------------------------------------------------------------------------
-- Table: admin (Administrator accounts with secure password hashes)
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS admin (
    admin_id INT AUTO_INCREMENT PRIMARY KEY,
    username VARCHAR(50) NOT NULL UNIQUE,
    userpass VARCHAR(255) NOT NULL, -- Holds PBKDF2/SHA-256 salted hash
    full_name VARCHAR(100) NOT NULL,
    email VARCHAR(100) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX idx_admin_username (username)
) ENGINE=InnoDB;

-- ----------------------------------------------------------------------------
-- Table: Client (Insured client demographic and profile details)
-- Soft deletion enforced via status ('ACTIVE', 'INACTIVE') - never physically deleted
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS Client (
    client_id INT AUTO_INCREMENT PRIMARY KEY,
    client_name VARCHAR(100) NOT NULL,
    dob DATE NOT NULL,
    mobile_no VARCHAR(15) NOT NULL,
    email VARCHAR(100) NOT NULL,
    address VARCHAR(255) NOT NULL,
    city VARCHAR(50) NOT NULL,
    join_date DATE NOT NULL,
    nominee VARCHAR(100) NOT NULL,
    nominee_relation VARCHAR(50) NOT NULL,
    status VARCHAR(20) NOT NULL DEFAULT 'ACTIVE',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT uq_client_mobile UNIQUE (mobile_no),
    CONSTRAINT chk_client_status CHECK (status IN ('ACTIVE', 'INACTIVE')),
    INDEX idx_client_name (client_name),
    INDEX idx_client_city (city),
    INDEX idx_client_status (status)
) ENGINE=InnoDB;

-- ----------------------------------------------------------------------------
-- Table: Policy (Insurance policies associated with clients)
-- Includes parent_policy_id for tracking renewal lineage across policy lifecycles
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS Policy (
    policy_id INT AUTO_INCREMENT PRIMARY KEY,
    policy_number VARCHAR(50) NOT NULL,
    client_id INT NOT NULL,
    policy_type VARCHAR(50) NOT NULL,
    start_date DATE NOT NULL,
    expiry_date DATE NOT NULL,
    premium_amount DECIMAL(12, 2) NOT NULL,
    premium_frequency VARCHAR(20) NOT NULL,
    policy_status VARCHAR(25) NOT NULL DEFAULT 'ACTIVE',
    parent_policy_id INT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT uq_policy_number UNIQUE (policy_number),
    CONSTRAINT fk_policy_client FOREIGN KEY (client_id)
        REFERENCES Client (client_id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT,
    CONSTRAINT fk_policy_parent FOREIGN KEY (parent_policy_id)
        REFERENCES Policy (policy_id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT,
    CONSTRAINT chk_policy_dates CHECK (expiry_date >= start_date),
    CONSTRAINT chk_policy_premium CHECK (premium_amount > 0),
    CONSTRAINT chk_policy_status CHECK (policy_status IN ('ACTIVE', 'EXPIRED', 'CANCELLED', 'PENDING_RENEWAL', 'RENEWED')),
    CONSTRAINT chk_policy_freq CHECK (premium_frequency IN ('Monthly', 'Quarterly', 'Semi-Annual', 'Annual')),
    INDEX idx_policy_client (client_id),
    INDEX idx_policy_expiry (expiry_date),
    INDEX idx_policy_status (policy_status),
    INDEX idx_policy_parent (parent_policy_id)
) ENGINE=InnoDB;

-- ----------------------------------------------------------------------------
-- Table: Payment (Premium payment transaction history)
-- Never physically deleted; cancellations tracked via VOID or REVERSED status
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS Payment (
    payment_id INT AUTO_INCREMENT PRIMARY KEY,
    policy_id INT NOT NULL,
    client_id INT NOT NULL,
    payment_date DATE NOT NULL,
    payment_amount DECIMAL(12, 2) NOT NULL,
    payment_mode VARCHAR(30) NOT NULL,
    payment_status VARCHAR(20) NOT NULL DEFAULT 'COMPLETED',
    remark VARCHAR(255) NULL,
    transaction_ref VARCHAR(100) NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT fk_payment_policy FOREIGN KEY (policy_id)
        REFERENCES Policy (policy_id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT,
    CONSTRAINT fk_payment_client FOREIGN KEY (client_id)
        REFERENCES Client (client_id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT,
    CONSTRAINT chk_payment_amount CHECK (payment_amount > 0),
    CONSTRAINT chk_payment_status CHECK (payment_status IN ('COMPLETED', 'PENDING', 'FAILED', 'VOID', 'REVERSED')),
    CONSTRAINT chk_payment_mode CHECK (payment_mode IN ('Cash', 'Credit Card', 'Debit Card', 'Net Banking', 'UPI', 'Cheque')),
    CONSTRAINT uq_payment_transaction_ref UNIQUE (transaction_ref),
    INDEX idx_payment_policy (policy_id),
    INDEX idx_payment_client (client_id),
    INDEX idx_payment_date (payment_date),
    INDEX idx_payment_status (payment_status)
) ENGINE=InnoDB;
