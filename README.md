# SmartCare Hospital Management System

A full-stack hospital database management system built with **Node.js**, **Express**, **MySQL**, and **HTML/CSS/JavaScript** — replacing the manual paper-based system at SmartCare Hospital, Kigali.

---

## Problem Statement

The hospital faced these issues with its manual system:
- Patient files lost frequently
- Doctors unable to access patient history
- Regular billing errors
- Poor medicine stock management
- Overlapping appointments
- Slow report generation
- No access control for sensitive data

---

## Solution

A web-based system with a REST API backend and HTML frontend covering all hospital operations.

---

## Tech Stack

| Layer      | Technology              |
|------------|-------------------------|
| Backend    | Node.js, Express.js     |
| Database   | MySQL (database: `db`)  |
| Frontend   | HTML, CSS, JavaScript   |
| Auth       | JWT + bcryptjs          |

---

## Project Structure

```
db_work/
├── backend/
│   ├── server.js          # Express app entry point
│   ├── db.js              # MySQL connection pool
│   ├── schema.sql         # Full database schema
│   ├── .env               # Environment config
│   ├── package.json
│   └── routes/
│       ├── auth.js        # Login & register
│       ├── patients.js    # Patient CRUD
│       ├── doctors.js     # Doctor CRUD
│       ├── departments.js # Department CRUD
│       ├── appointments.js# Appointment scheduling
│       ├── admissions.js  # Patient admissions
│       ├── medicines.js   # Medicine inventory
│       ├── lab_tests.js   # Lab test management
│       ├── bills.js       # Billing & payments
│       └── reports.js     # Monthly reports
└── frontend/
    ├── index.html         # Login page
    ├── register.html      # Register user
    ├── dashboard.html     # Overview & stats
    ├── patients.html      # Manage patients
    ├── doctors.html       # Manage doctors
    ├── departments.html   # Manage departments
    ├── appointments.html  # Schedule appointments
    ├── admissions.html    # Admit/discharge patients
    ├── medicines.html     # Medicine inventory
    ├── lab_tests.html     # Lab tests & results
    ├── bills.html         # Billing & payments
    └── reports.html       # Monthly reports
```

---

## Database Schema (10 Tables)



| Table         | Purpose                              |
|---------------|--------------------------------------|
| departments   | Hospital departments                 |
| doctors       | Doctor profiles linked to departments|
| patients      | Patient records                      |
| appointments  | Scheduled doctor-patient meetings    |
| admissions    | Inpatient admissions & discharges    |
| medicines     | Drug inventory with stock tracking   |
| lab_tests     | Lab orders and results               |
| bills         | Patient billing                      |
| payments      | Payment transactions per bill        |
| users         | System users with role-based access  |

---

## db queries used to create table and database

-- SmartCare Hospital Database Schema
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







### 2. Configure environment

Edit `backend/.env`:

```env
DB_HOST=localhost
DB_USER=root
DB_PASSWORD=your_password
DB_NAME=db
JWT_SECRET=smartcare_secret_key
PORT=3000
```

### 3. Install dependencies

```bash
cd backend
npm install
```

### 4. Start the server

```bash
npm start
```

### 5. Open the app

Visit: [http://localhost:3000](http://localhost:3000)

- Register a new user (choose role: `admin`)
- Login and access all modules from the dashboard

---

## API Endpoints

| Method | Endpoint                  | Description               |
|--------|---------------------------|---------------------------|
| POST   | /api/auth/register        | Register a user           |
| POST   | /api/auth/login           | Login, returns JWT token  |
| GET    | /api/patients             | List all patients         |
| POST   | /api/patients             | Add a patient             |
| PUT    | /api/patients/:id         | Update a patient          |
| DELETE | /api/patients/:id         | Delete a patient          |
| GET    | /api/doctors              | List all doctors          |
| POST   | /api/doctors              | Add a doctor              |
| PUT    | /api/doctors/:id          | Update a doctor           |
| DELETE | /api/doctors/:id          | Delete a doctor           |
| GET    | /api/departments          | List departments          |
| POST   | /api/departments          | Add a department          |
| DELETE | /api/departments/:id      | Delete a department       |
| GET    | /api/appointments         | List all appointments     |
| POST   | /api/appointments         | Schedule appointment      |
| PUT    | /api/appointments/:id     | Update status             |
| DELETE | /api/appointments/:id     | Delete appointment        |
| GET    | /api/admissions           | List all admissions       |
| POST   | /api/admissions           | Admit a patient           |
| PUT    | /api/admissions/:id       | Discharge a patient       |
| GET    | /api/medicines            | List medicines            |
| POST   | /api/medicines            | Add medicine              |
| PUT    | /api/medicines/:id        | Update medicine           |
| DELETE | /api/medicines/:id        | Delete medicine           |
| GET    | /api/lab-tests            | List lab tests            |
| POST   | /api/lab-tests            | Order a lab test          |
| PUT    | /api/lab-tests/:id        | Enter result              |
| GET    | /api/bills                | List all bills            |
| POST   | /api/bills                | Create a bill             |
| POST   | /api/bills/:id/pay        | Record a payment          |
| GET    | /api/reports/monthly      | Monthly stats report      |

---

## User Roles

| Role          | Access Level                        |
|---------------|-------------------------------------|
| admin         | Full access to all modules          |
| doctor        | Patients, appointments, lab tests   |
| nurse         | Admissions, medicines               |
| receptionist  | Patients, appointments, billing     |

---

## Features

- JWT-based authentication with role support
- Passwords hashed with bcrypt
- Full CRUD for all hospital entities
- Appointment scheduling with status tracking
- One-click patient discharge with auto date
- Medicine low-stock highlight (red when qty < 10)
- Billing with partial payment support and auto status update
- Lab test result entry workflow
- Monthly report dashboard (patients, appointments, admissions, revenue)

