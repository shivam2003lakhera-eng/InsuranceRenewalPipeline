-- ============================================================================
-- Insurance Renewal Data Pipeline - Operational Database Seed Data
-- Database: insurance_db
-- ============================================================================

USE insurance_db;

-- ----------------------------------------------------------------------------
-- Admin Seed Data (Passwords hashed using PBKDF2/SHA-256 with salt)
-- Hash format: salt_hex:hash_hex
-- ----------------------------------------------------------------------------
INSERT INTO admin (username, userpass, full_name, email)
VALUES
('admin', 'ca54a8ba6f21c74ec54b8c1d4c24e8de:40037f38cf796ae09be2591615503e146d1fd6b0cc96181d5ac3313defd94942', 'System Administrator', 'admin@insurancecorp.com'),
('shivam', 'cdff6f3e56015609a90e3968e3c16a54:f686a7d18f3c2e45b4a4bddc7f51d32de5f0e2be2ee0fef52db7b7ee59c32b0d', 'Shivam Lakhera', 'shivam@insurancecorp.com')
ON DUPLICATE KEY UPDATE full_name = VALUES(full_name);

-- ----------------------------------------------------------------------------
-- Client Seed Data
-- ----------------------------------------------------------------------------
INSERT INTO Client (client_id, client_name, dob, mobile_no, email, address, city, join_date, nominee, nominee_relation, status)
VALUES
(1, 'Rajesh Sharma', '1985-04-12', '9820123456', 'rajesh.sharma@example.com', '402 Sunrise Heights, Andheri West', 'Mumbai', '2021-01-15', 'Sunita Sharma', 'Spouse', 'ACTIVE'),
(2, 'Priya Nair', '1992-08-23', '9845112233', 'priya.nair@example.com', '12 Palm Grove, Indiranagar', 'Bengaluru', '2021-03-20', 'Kishore Nair', 'Brother', 'ACTIVE'),
(3, 'Amit Verma', '1978-11-05', '9811223344', 'amit.verma@example.com', '78 Civil Lines', 'Delhi', '2020-06-10', 'Meenakshi Verma', 'Spouse', 'ACTIVE'),
(4, 'Sneha Patel', '1995-02-18', '9898334455', 'sneha.patel@example.com', '501 Green Acres, Bodakdev', 'Ahmedabad', '2022-04-01', 'Ramesh Patel', 'Father', 'ACTIVE'),
(5, 'Vikram Malhotra', '1982-09-30', '9876543210', 'vikram.m@example.com', '14 Park Street', 'Kolkata', '2019-11-12', 'Anjali Malhotra', 'Spouse', 'ACTIVE'),
(6, 'Pooja Kulkarni', '1990-12-14', '9822998877', 'pooja.k@example.com', '23 Kothrud Garden', 'Pune', '2022-08-15', 'Nitin Kulkarni', 'Spouse', 'ACTIVE'),
(7, 'Arjun Reddy', '1988-06-25', '9848123456', 'arjun.reddy@example.com', '89 Jubilee Hills', 'Hyderabad', '2020-02-28', 'Kavitha Reddy', 'Mother', 'ACTIVE'),
(8, 'Ananya Sen', '1993-03-08', '9830554433', 'ananya.sen@example.com', '67 Salt Lake Sector 2', 'Kolkata', '2023-01-10', 'Subhash Sen', 'Father', 'ACTIVE'),
(9, 'Manoj Tiwari', '1975-07-19', '9819776655', 'manoj.tiwari@example.com', '104 Gomti Nagar', 'Lucknow', '2018-05-20', 'Rekha Tiwari', 'Spouse', 'INACTIVE'),
(10, 'Divya Menon', '1996-10-02', '9847119988', 'divya.menon@example.com', '34 Panampilly Nagar', 'Kochi', '2023-07-01', 'Gopalan Menon', 'Father', 'ACTIVE')
ON DUPLICATE KEY UPDATE client_name = VALUES(client_name);

-- ----------------------------------------------------------------------------
-- Policy Seed Data
-- Covers diverse policy states:
-- - Active
-- - Expiring within 7 days
-- - Expiring within 30 days
-- - Expired
-- - Renewed (parent_policy_id links)
-- ----------------------------------------------------------------------------
INSERT INTO Policy (policy_id, policy_number, client_id, policy_type, start_date, expiry_date, premium_amount, premium_frequency, policy_status, parent_policy_id)
VALUES
-- Original policy for Rajesh Sharma, which was subsequently renewed:
(1, 'POL-LIFE-2021-001', 1, 'Life', '2021-01-15', '2022-01-14', 15000.00, 'Annual', 'RENEWED', NULL),
-- 1st Renewal of Policy 1:
(2, 'POL-LIFE-2022-001-R1', 1, 'Life', '2022-01-15', '2023-01-14', 15500.00, 'Annual', 'RENEWED', 1),
-- 2nd Renewal of Policy 1 (Currently active, expiring in 15 days):
(3, 'POL-LIFE-2023-001-R2', 1, 'Life', '2026-01-15', '2026-11-19', 16000.00, 'Annual', 'ACTIVE', 2),

-- Priya Nair: Health policy expiring within 5 days (Critical renewal):
(4, 'POL-HLTH-2025-102', 2, 'Health', '2025-11-09', '2026-11-09', 12000.00, 'Annual', 'ACTIVE', NULL),

-- Amit Verma: Term insurance, active, expiring next year:
(5, 'POL-TERM-2024-205', 3, 'Term', '2024-06-10', '2027-06-09', 24000.00, 'Annual', 'ACTIVE', NULL),

-- Sneha Patel: Motor policy, expired 20 days ago (requires intervention):
(6, 'POL-MOTR-2025-308', 4, 'Motor', '2025-10-15', '2026-10-15', 8500.00, 'Annual', 'EXPIRED', NULL),

-- Vikram Malhotra: Health policy, quarterly premium, expiring in 25 days:
(7, 'POL-HLTH-2025-412', 5, 'Health', '2025-11-29', '2026-11-29', 4500.00, 'Quarterly', 'ACTIVE', NULL),

-- Pooja Kulkarni: Home insurance, active:
(8, 'POL-HOME-2025-515', 6, 'Home', '2025-08-15', '2027-08-14', 6000.00, 'Annual', 'ACTIVE', NULL),

-- Arjun Reddy: Life policy, monthly premium, active:
(9, 'POL-LIFE-2026-618', 7, 'Life', '2026-02-28', '2027-02-27', 2500.00, 'Monthly', 'ACTIVE', NULL),

-- Ananya Sen: Health policy, expiring in 28 days:
(10, 'POL-HLTH-2025-721', 8, 'Health', '2025-12-02', '2026-12-02', 11000.00, 'Annual', 'ACTIVE', NULL),

-- Manoj Tiwari: Term policy on inactive client, cancelled:
(11, 'POL-TERM-2023-824', 9, 'Term', '2023-05-20', '2025-05-19', 18000.00, 'Annual', 'CANCELLED', NULL),

-- Divya Menon: Motor policy, active:
(12, 'POL-MOTR-2026-927', 10, 'Motor', '2026-07-01', '2027-06-30', 9200.00, 'Annual', 'ACTIVE', NULL)
ON DUPLICATE KEY UPDATE policy_number = VALUES(policy_number);

-- ----------------------------------------------------------------------------
-- Payment Seed Data
-- Includes COMPLETED, VOID, and REVERSED transactions
-- ----------------------------------------------------------------------------
INSERT INTO Payment (payment_id, policy_id, client_id, payment_date, payment_amount, payment_mode, payment_status, remark, transaction_ref)
VALUES
(1, 1, 1, '2021-01-15', 15000.00, 'Net Banking', 'COMPLETED', 'Initial annual premium', 'TXN-20210115-001'),
(2, 2, 1, '2022-01-14', 15500.00, 'Net Banking', 'COMPLETED', 'Renewal 1 annual premium', 'TXN-20220114-002'),
(3, 3, 1, '2026-01-15', 16000.00, 'UPI', 'COMPLETED', 'Renewal 2 annual premium', 'TXN-20260115-003'),

(4, 4, 2, '2025-11-09', 12000.00, 'Credit Card', 'COMPLETED', 'Health insurance premium', 'TXN-20251109-004'),

(5, 5, 3, '2024-06-10', 24000.00, 'Net Banking', 'COMPLETED', 'Year 1 term premium', 'TXN-20240610-005'),
(6, 5, 3, '2025-06-08', 24000.00, 'Net Banking', 'COMPLETED', 'Year 2 term premium', 'TXN-20250608-006'),

(7, 6, 4, '2025-10-15', 8500.00, 'UPI', 'COMPLETED', 'Motor insurance initial payment', 'TXN-20251015-007'),

(8, 7, 5, '2025-11-29', 4500.00, 'Debit Card', 'COMPLETED', 'Q1 Health premium', 'TXN-20251129-008'),
(9, 7, 5, '2026-02-28', 4500.00, 'Debit Card', 'COMPLETED', 'Q2 Health premium', 'TXN-20260228-009'),
(10, 7, 5, '2026-05-30', 4500.00, 'Debit Card', 'COMPLETED', 'Q3 Health premium', 'TXN-20260530-010'),
-- Duplicate charge that was reversed:
(11, 7, 5, '2026-05-30', 4500.00, 'Debit Card', 'REVERSED', 'Duplicate swipe reversed by gateway', 'TXN-20260530-010-REV'),

(12, 8, 6, '2025-08-15', 6000.00, 'Cheque', 'COMPLETED', 'Home insurance premium cleared', 'CHQ-889901'),

(13, 9, 7, '2026-02-28', 2500.00, 'UPI', 'COMPLETED', 'Feb monthly premium', 'TXN-20260228-013'),
(14, 9, 7, '2026-03-30', 2500.00, 'UPI', 'COMPLETED', 'Mar monthly premium', 'TXN-20260330-014'),
(15, 9, 7, '2026-04-30', 2500.00, 'UPI', 'COMPLETED', 'Apr monthly premium', 'TXN-20260430-015'),
(16, 9, 7, '2026-05-30', 2500.00, 'UPI', 'COMPLETED', 'May monthly premium', 'TXN-20260530-016'),
(17, 9, 7, '2026-06-30', 2500.00, 'UPI', 'COMPLETED', 'Jun monthly premium', 'TXN-20260630-017'),
(18, 9, 7, '2026-07-30', 2500.00, 'UPI', 'COMPLETED', 'Jul monthly premium', 'TXN-20260730-018'),
(19, 9, 7, '2026-08-30', 2500.00, 'UPI', 'COMPLETED', 'Aug monthly premium', 'TXN-20260830-019'),
(20, 9, 7, '2026-09-30', 2500.00, 'UPI', 'COMPLETED', 'Sep monthly premium', 'TXN-20260930-020'),
-- Cheque bounce payment marked VOID:
(21, 9, 7, '2026-10-30', 2500.00, 'Cheque', 'VOID', 'Cheque bounced due to signature mismatch', 'CHQ-445511'),

(22, 10, 8, '2025-12-02', 11000.00, 'Net Banking', 'COMPLETED', 'Annual health premium', 'TXN-20251202-022'),

(23, 12, 10, '2026-07-01', 9200.00, 'Credit Card', 'COMPLETED', 'New motor policy premium', 'TXN-20260701-023')
ON DUPLICATE KEY UPDATE payment_amount = VALUES(payment_amount);
