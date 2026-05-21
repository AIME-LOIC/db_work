-- =============================================================
-- SmartCare Hospital — All SQL Queries
-- Database: db
-- =============================================================


-- =============================================================
-- 1. SCHEMA — CREATE DATABASE & TABLES
-- =============================================================

CREATE DATABASE IF NOT EXISTS db;
USE db;

CREATE TABLE departments (
  id INT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(100) NOT NULL,
  description TEXT,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE doctors (
  id INT AUTO_INCREMENT PRIMARY KEY,
  full_name VARCHAR(100) NOT NULL,
  specialization VARCHAR(100),
  phone VARCHAR(20),
  email VARCHAR(100) UNIQUE,
  department_id INT,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (department_id) REFERENCES departments(id)
);

CREATE TABLE patients (
  id INT AUTO_INCREMENT PRIMARY KEY,
  full_name VARCHAR(100) NOT NULL,
  dob DATE,
  gender ENUM('Male','Female','Other'),
  phone VARCHAR(20),
  email VARCHAR(100),
  address TEXT,
  blood_type VARCHAR(5),
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE appointments (
  id INT AUTO_INCREMENT PRIMARY KEY,
  patient_id INT NOT NULL,
  doctor_id INT NOT NULL,
  appointment_date DATETIME NOT NULL,
  status ENUM('Scheduled','Completed','Cancelled') DEFAULT 'Scheduled',
  notes TEXT,
  FOREIGN KEY (patient_id) REFERENCES patients(id),
  FOREIGN KEY (doctor_id) REFERENCES doctors(id)
);

CREATE TABLE admissions (
  id INT AUTO_INCREMENT PRIMARY KEY,
  patient_id INT NOT NULL,
  doctor_id INT NOT NULL,
  room_number VARCHAR(20),
  admission_date DATE NOT NULL,
  discharge_date DATE,
  diagnosis TEXT,
  status ENUM('Admitted','Discharged') DEFAULT 'Admitted',
  FOREIGN KEY (patient_id) REFERENCES patients(id),
  FOREIGN KEY (doctor_id) REFERENCES doctors(id)
);

CREATE TABLE medicines (
  id INT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(100) NOT NULL,
  category VARCHAR(100),
  quantity INT DEFAULT 0,
  unit_price DECIMAL(10,2),
  expiry_date DATE,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE lab_tests (
  id INT AUTO_INCREMENT PRIMARY KEY,
  patient_id INT NOT NULL,
  doctor_id INT NOT NULL,
  test_name VARCHAR(100) NOT NULL,
  result TEXT,
  test_date DATE NOT NULL,
  status ENUM('Pending','Completed') DEFAULT 'Pending',
  FOREIGN KEY (patient_id) REFERENCES patients(id),
  FOREIGN KEY (doctor_id) REFERENCES doctors(id)
);

CREATE TABLE bills (
  id INT AUTO_INCREMENT PRIMARY KEY,
  patient_id INT NOT NULL,
  admission_id INT,
  total_amount DECIMAL(10,2) DEFAULT 0,
  paid_amount DECIMAL(10,2) DEFAULT 0,
  status ENUM('Unpaid','Partial','Paid') DEFAULT 'Unpaid',
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (patient_id) REFERENCES patients(id),
  FOREIGN KEY (admission_id) REFERENCES admissions(id)
);

CREATE TABLE payments (
  id INT AUTO_INCREMENT PRIMARY KEY,
  bill_id INT NOT NULL,
  amount DECIMAL(10,2) NOT NULL,
  payment_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  method ENUM('Cash','Card','Insurance','Mobile') DEFAULT 'Cash',
  FOREIGN KEY (bill_id) REFERENCES bills(id)
);

CREATE TABLE users (
  id INT AUTO_INCREMENT PRIMARY KEY,
  username VARCHAR(50) UNIQUE NOT NULL,
  password VARCHAR(255) NOT NULL,
  role ENUM('admin','doctor','nurse','receptionist') DEFAULT 'receptionist',
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);


-- =============================================================
-- 2. AUTH — USERS
-- =============================================================

-- Register a new user (password is bcrypt-hashed by the app)
INSERT INTO users (username, password, role)
VALUES ('admin', '<bcrypt_hash>', 'admin');

-- Login: fetch user by username to verify password in app
SELECT * FROM users WHERE username = 'admin';

-- List all users
SELECT id, username, role, created_at FROM users;


-- =============================================================
-- 3. DEPARTMENTS
-- =============================================================

-- Add a department
INSERT INTO departments (name, description)
VALUES ('Cardiology', 'Heart and cardiovascular care');

-- List all departments
SELECT * FROM departments;

-- Delete a department
DELETE FROM departments WHERE id = 1;


-- =============================================================
-- 4. DOCTORS
-- =============================================================

-- Add a doctor
INSERT INTO doctors (full_name, specialization, phone, email, department_id)
VALUES ('Dr. Alice Uwase', 'Cardiologist', '0788000001', 'alice@smartcare.rw', 1);

-- List all doctors with their department name
SELECT d.*, dep.name AS department
FROM doctors d
LEFT JOIN departments dep ON d.department_id = dep.id;

-- Update a doctor
UPDATE doctors
SET full_name = 'Dr. Alice Uwase', specialization = 'Cardiologist',
    phone = '0788000001', email = 'alice@smartcare.rw', department_id = 1
WHERE id = 1;

-- Delete a doctor
DELETE FROM doctors WHERE id = 1;


-- =============================================================
-- 5. PATIENTS
-- =============================================================

-- Add a patient
INSERT INTO patients (full_name, dob, gender, phone, email, address, blood_type)
VALUES ('Jean Bosco', '1990-05-14', 'Male', '0788111222', 'jean@mail.com', 'Kigali, Rwanda', 'O+');

-- List all patients (newest first)
SELECT * FROM patients ORDER BY created_at DESC;

-- Get a single patient by ID
SELECT * FROM patients WHERE id = 1;

-- Update a patient
UPDATE patients
SET full_name = 'Jean Bosco', dob = '1990-05-14', gender = 'Male',
    phone = '0788111222', email = 'jean@mail.com',
    address = 'Kigali, Rwanda', blood_type = 'O+'
WHERE id = 1;

-- Delete a patient
DELETE FROM patients WHERE id = 1;


-- =============================================================
-- 6. APPOINTMENTS
-- =============================================================

-- Schedule an appointment
INSERT INTO appointments (patient_id, doctor_id, appointment_date, notes)
VALUES (1, 1, '2025-07-20 09:00:00', 'Routine checkup');

-- List all appointments with patient and doctor names
SELECT a.*, p.full_name AS patient, d.full_name AS doctor
FROM appointments a
JOIN patients p ON a.patient_id = p.id
JOIN doctors d ON a.doctor_id = d.id
ORDER BY a.appointment_date DESC;

-- Update appointment status
UPDATE appointments SET status = 'Completed' WHERE id = 1;

-- Delete an appointment
DELETE FROM appointments WHERE id = 1;


-- =============================================================
-- 7. ADMISSIONS
-- =============================================================

-- Admit a patient
INSERT INTO admissions (patient_id, doctor_id, room_number, admission_date, diagnosis)
VALUES (1, 1, 'A101', '2025-07-15', 'Hypertension');

-- List all admissions with patient and doctor names
SELECT a.*, p.full_name AS patient, d.full_name AS doctor
FROM admissions a
JOIN patients p ON a.patient_id = p.id
JOIN doctors d ON a.doctor_id = d.id
ORDER BY a.admission_date DESC;

-- Discharge a patient
UPDATE admissions
SET discharge_date = '2025-07-20', status = 'Discharged'
WHERE id = 1;

-- List currently admitted patients
SELECT a.*, p.full_name AS patient
FROM admissions a
JOIN patients p ON a.patient_id = p.id
WHERE a.status = 'Admitted';


-- =============================================================
-- 8. MEDICINES
-- =============================================================

-- Add a medicine
INSERT INTO medicines (name, category, quantity, unit_price, expiry_date)
VALUES ('Paracetamol', 'Analgesic', 500, 150.00, '2026-12-31');

-- List all medicines alphabetically
SELECT * FROM medicines ORDER BY name;

-- Update medicine stock
UPDATE medicines
SET name = 'Paracetamol', category = 'Analgesic',
    quantity = 450, unit_price = 150.00, expiry_date = '2026-12-31'
WHERE id = 1;

-- Delete a medicine
DELETE FROM medicines WHERE id = 1;

-- Check low stock (quantity below 10)
SELECT * FROM medicines WHERE quantity < 10;

-- Check medicines expiring within 30 days
SELECT * FROM medicines
WHERE expiry_date <= DATE_ADD(CURDATE(), INTERVAL 30 DAY)
  AND expiry_date >= CURDATE();


-- =============================================================
-- 9. LAB TESTS
-- =============================================================

-- Order a lab test
INSERT INTO lab_tests (patient_id, doctor_id, test_name, test_date)
VALUES (1, 1, 'Complete Blood Count', '2025-07-15');

-- List all lab tests with patient and doctor names
SELECT l.*, p.full_name AS patient, d.full_name AS doctor
FROM lab_tests l
JOIN patients p ON l.patient_id = p.id
JOIN doctors d ON l.doctor_id = d.id
ORDER BY l.test_date DESC;

-- Enter result and mark as completed
UPDATE lab_tests
SET result = 'Normal range. No abnormalities detected.', status = 'Completed'
WHERE id = 1;

-- List pending lab tests
SELECT l.*, p.full_name AS patient
FROM lab_tests l
JOIN patients p ON l.patient_id = p.id
WHERE l.status = 'Pending';


-- =============================================================
-- 10. BILLS & PAYMENTS
-- =============================================================

-- Create a bill
INSERT INTO bills (patient_id, admission_id, total_amount)
VALUES (1, 1, 75000.00);

-- List all bills with patient names
SELECT b.*, p.full_name AS patient
FROM bills b
JOIN patients p ON b.patient_id = p.id
ORDER BY b.created_at DESC;

-- Record a payment
INSERT INTO payments (bill_id, amount, method)
VALUES (1, 30000.00, 'Cash');

-- Update paid amount on the bill
UPDATE bills SET paid_amount = paid_amount + 30000.00 WHERE id = 1;

-- Auto-update bill status after payment
UPDATE bills
SET status = CASE
  WHEN paid_amount >= total_amount THEN 'Paid'
  WHEN paid_amount > 0             THEN 'Partial'
  ELSE 'Unpaid'
END
WHERE id = 1;

-- List all payments for a specific bill
SELECT * FROM payments WHERE bill_id = 1;

-- List unpaid bills
SELECT b.*, p.full_name AS patient
FROM bills b
JOIN patients p ON b.patient_id = p.id
WHERE b.status != 'Paid';


-- =============================================================
-- 11. MONTHLY REPORTS
-- =============================================================

-- New patients registered in a given month/year
SELECT COUNT(*) AS total
FROM patients
WHERE MONTH(created_at) = 7 AND YEAR(created_at) = 2025;

-- Total appointments in a given month/year
SELECT COUNT(*) AS total
FROM appointments
WHERE MONTH(appointment_date) = 7 AND YEAR(appointment_date) = 2025;

-- Total revenue collected in a given month/year
SELECT SUM(amount) AS total
FROM payments
WHERE MONTH(payment_date) = 7 AND YEAR(payment_date) = 2025;

-- Total admissions in a given month/year
SELECT COUNT(*) AS total
FROM admissions
WHERE MONTH(admission_date) = 7 AND YEAR(admission_date) = 2025;


-- =============================================================
-- 12. USEFUL ANALYTICAL QUERIES
-- =============================================================

-- Full patient history: appointments, admissions, lab tests, bills
SELECT
  p.full_name,
  COUNT(DISTINCT a.id)  AS appointments,
  COUNT(DISTINCT ad.id) AS admissions,
  COUNT(DISTINCT l.id)  AS lab_tests,
  COUNT(DISTINCT b.id)  AS bills
FROM patients p
LEFT JOIN appointments a  ON a.patient_id  = p.id
LEFT JOIN admissions ad   ON ad.patient_id = p.id
LEFT JOIN lab_tests l     ON l.patient_id  = p.id
LEFT JOIN bills b         ON b.patient_id  = p.id
GROUP BY p.id, p.full_name;

-- Doctors with the most appointments
SELECT d.full_name, COUNT(a.id) AS total_appointments
FROM doctors d
LEFT JOIN appointments a ON a.doctor_id = d.id
GROUP BY d.id, d.full_name
ORDER BY total_appointments DESC;

-- Revenue by payment method
SELECT method, SUM(amount) AS total
FROM payments
GROUP BY method;

-- Department with the most doctors
SELECT dep.name, COUNT(d.id) AS doctor_count
FROM departments dep
LEFT JOIN doctors d ON d.department_id = dep.id
GROUP BY dep.id, dep.name
ORDER BY doctor_count DESC;

-- Outstanding balance per patient
SELECT p.full_name,
       SUM(b.total_amount)                  AS total_billed,
       SUM(b.paid_amount)                   AS total_paid,
       SUM(b.total_amount - b.paid_amount)  AS balance
FROM patients p
JOIN bills b ON b.patient_id = p.id
WHERE b.status != 'Paid'
GROUP BY p.id, p.full_name
HAVING balance > 0;
