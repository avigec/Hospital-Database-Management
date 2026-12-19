# Hospital Database Migration & Automation

A MySQL project that migrates a hospital's Excel-based records into a structured relational database, with business rules enforced through constraints, triggers and stored procedures.

## Problem Statement
The hospital managed patients, doctors, appointments, prescriptions, lab reports and billing in Excel files, which became error-prone and hard to scale. This project builds a relational database and migrates the existing data into it.

## Database Design
Tables: `departments`, `doctors`, `patients`, `appointments`, `prescriptions`, `bills`, `labreports`

- **Unique identifiers:** auto-increment primary keys on every table
- **Referential integrity:** foreign keys link appointments, doctors, patients and departments
- **Data validation:** CHECK constraints (Gender: M/F/O; Status: Scheduled/Completed/Cancelled)

## Key Features
1. **Appointment trigger:** blocks appointments in the past and prevents doctor double-booking
2. **Role-based access:** the `VIEW_DOCTOR_DATA` stored procedure shows senior doctors all patients in their department, while other doctors see only their own patients
3. **Monthly revenue report:** the `SP_MONTHLYREVENUE` stored procedure gives department-wise revenue for a given month and year

## How to Run
1. 1. Import `data/Hospital_data.csv` into MySQL as a table named `hospital_data`
   (MySQL Workbench: right-click Tables → Table Data Import Wizard)
2. Run `Hospital_proj.sql` in MySQL Workbench
3. Example usage:
   ```sql
   CALL SP_MONTHLYREVENUE(2026, 1);
   CALL VIEW_DOCTOR_DATA('Dr. A1', 'your_password_here');
   ```

Note: the `doctor_credential` table in the script contains sample data only. Real credentials are not stored in this repository.

## Tools Used
MySQL, MySQL Workbench

## Author
Avinash Kumar