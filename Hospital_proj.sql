-- Create DataBase
CREATE DATABASE hospitality_management;
USE hospitality_management;

-- CREATING DEPARTMENT TABLE
create table departments
(
 departmentID int auto_increment primary key,
 name varchar(50) not null
);

-- CREATING TABLE DOCTORS
create table doctors
(
 doctorid int auto_increment primary key,
 name varchar(50),
 specialization varchar(100),
 role varchar(50),
 departmentid int,
 foreign key (departmentid) references departments(departmentID)
);
 
 -- CREATE PATIENT TABLE
 create table patients
 (
  Patientid int auto_increment primary key,
  name varchar(50),
  DateofBirth date,
  Gender varchar(1),
  phone varchar(15),
  check(gender in('m', 'f', 'o'))
);

-- CREATE TABLE APPOINTMENT
create table appointments
(
 appointmentid int auto_increment primary key,
 patientid int,
 doctorid int,
 appointmenttime datetime,
 status varchar(50),
 foreign key (patientid) references patients(patientid),
 foreign key (doctorid) references doctors(doctorid),
 check(status in('Scheduled', 'Completed', 'Cancelled'))
);
 
-- CREATE PRESCRIPTION table
CREATE TABLE PRESCRIPTIONS
(
 prescriptionid int auto_increment primary key,
 appointmentid int,
 medication varchar(100),
 dosage varchar(100),
 foreign key (appointmentid) references appointments(appointmentid)
 );

-- CREATE BILLS table
CREATE TABLE bills
(
 billID int auto_increment primary key,
 appointmentID int,
 amount decimal(10,2),
 paid tinyint(1),
 billdate datetime default current_timestamp,
 foreign key (appointmentid) references appointments(appointmentid)
);

-- CREATE LABREPORT table
CREATE TABLE labreports ( 
    reportID INT AUTO_INCREMENT PRIMARY KEY,
    appointmentID INT,
    reportdata TEXT,
    createAt DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (appointmentID)
        REFERENCES appointments(appointmentID)
);

-- INSERTION IN DATABASE

-- INSERTING VALUES INT DEPARTMENT TABLE
SELECT concat('select',group_concat(concat('`', COLUMN_NAME ,'`')), 'from hospital_data')
 FROM INFORMATION_SCHEMA.COLUMNS
WHERE
TABLE_SCHEMA= 'hospitality_management'
AND TABLE_NAME= 'hospital_data'
AND COLUMN_NAME LIKE 'Department.%';

insert into departments(departmentID, name)
select`Department.DepartmentID`,`Department.DepartmentName`from hospitality_data
where `Department.DepartmentID`<>'';

select * from departments;

-- INSERTING VALUE INTO DOCTORS TABLE
SELECT concat('select',group_concat(concat('`', COLUMN_NAME ,'`')), 'from hospital_data')
 FROM INFORMATION_SCHEMA.COLUMNS
WHERE
TABLE_SCHEMA= 'hospitality_management'
AND TABLE_NAME= 'hospital_data'
AND COLUMN_NAME LIKE 'Doctors.%';

INSERT INTO DOCTORS(DoctorID, Name, Specialization, Role, DepartmentID)
select`Doctors.DoctorID`,`Doctors.Name`,`Doctors.Specialisation`,`Doctors.Role`,`Doctors.DepartmentID`from hospital_data;

SELECT * FROM DOCTORS;

-- INSERTING VALUE INTO PATIENTS TABLE
SELECT concat('select',group_concat(concat('`', COLUMN_NAME ,'`')), 'from hospital_data')
 FROM INFORMATION_SCHEMA.COLUMNS
WHERE
TABLE_SCHEMA= 'hospitality_management'
AND TABLE_NAME= 'hospital_data'
AND COLUMN_NAME LIKE 'Patient.%';

INSERT INTO PATIENTS(Patientid, name, DateofBirth, Gender, phone)
select`Patient.PatientID`,`Patient.PatientsName`,`Patient.DateOfBirth`,`Patient.Gender`,`Patient.Number`from hospital_data;

SELECT * from Patients;

-- INSERTING VALUE INTO APPOINTMENTS TABLE
SELECT concat('select',group_concat(concat('`', COLUMN_NAME ,'`')), 'from hospital_data')
 FROM INFORMATION_SCHEMA.COLUMNS
WHERE
TABLE_SCHEMA= 'hospitality_management'
AND TABLE_NAME= 'hospital_data'
AND COLUMN_NAME LIKE 'Appointment.%';


INSERT INTO Appointments(appointmentid, patientid, doctorid, appointmenttime, status)
select`Appointment.AppointmentID`,`Appointment.PatientID`,`Appointment.DoctorID`,`Appointment.AppointmentTime`,`Appointment.AppointmentStatus`from hospital_data;

SELECT * from appointments;

-- INSERTING VALUE INTO Bills TABLE
SELECT concat('select',group_concat(concat('`', COLUMN_NAME ,'`')), 'from hospital_data')
 FROM INFORMATION_SCHEMA.COLUMNS
WHERE
TABLE_SCHEMA= 'hospitality_management'
AND TABLE_NAME= 'hospital_data'
AND COLUMN_NAME LIKE 'Bill.%';

INSERT INTO Bills(billID, appointmentID, amount, paid, billdate)
select`Bill.BillID`,`Bill.AppointmentID`,REPLACE(`Bill.Amount`, ',', ''),`Bill.Paid`,`Bill.Date`from hospital_data;

SELECT * from bills;

-- INSERTING VALUE INTO LABREPORTS TABLE
SELECT concat('select',group_concat(concat('`', COLUMN_NAME ,'`')), 'from hospital_data')
 FROM INFORMATION_SCHEMA.COLUMNS
WHERE
TABLE_SCHEMA= 'hospitality_management'
AND TABLE_NAME= 'hospital_data'
AND COLUMN_NAME LIKE 'LabReports.%';

INSERT INTO LabReports(reportID, appointmentID, reportdata, createAt)
select`LabReports.LabReportID`,`LabReports.AppointmentID`,`LabReports.ReportData`,`LabReports.CreatedAt`from hospital_data;

SELECT * from labreports;

-- INSERTING VALUE INTO PRESCRIPTIONS TABLE
SELECT concat('select',group_concat(concat('`', COLUMN_NAME ,'`')), 'from hospital_data')
 FROM INFORMATION_SCHEMA.COLUMNS
WHERE
TABLE_SCHEMA= 'hospitality_management'
AND TABLE_NAME= 'hospital_data'
AND COLUMN_NAME LIKE 'Prescription.%';

INSERT INTO prescriptions(prescriptionid, appointmentid, medication, dosage)
select`Prescription.PrescriptionID`,`Prescription.AppointmentID`,`Prescription.Medication`,`Prescription.Dosage`from hospital_data;

SELECT * FROM prescriptions;


-- POINT 4
# Trigger on Insert(when insert appointment: on back date, multiple appointment at same time)

DELIMITER $$
CREATE TRIGGER CHECK_NEW_APPOINTMENT
BEFORE INSERT ON APPOINTMENTS
FOR EACH ROW
BEGIN
	IF NEW.APPOINTMENTTIME< NOW() THEN
		SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT= 'Error: Appointment cannot be in the past';
	END IF;    
    IF EXISTS
    (
	   SELECT * FROM APPOINTMENTS
       WHERE DOCTORID= NEW.DOCTORID AND
       APPOINTMENTTIME= NEW.APPOINTMENTTIME
       AND STATUS IN ('Scheduled')
	) THEN
    SIGNAL SQLSTATE '45000'
	SET MESSAGE_TEXT= 'Error: Doctor Already has an appointment at this time';
    END IF;
END $$

DELIMITER ;

INSERT INTO Appointments ( appointmentid, patientid, doctorid, appointmenttime, status)
VALUES(201, 13, 26, '2026-12-20 10:00:00', 'Scheduled');

SELECT * FROM Appointments;


-- CREATE DOCTOR CREDENTIAL TABLE (used by VIEW_DOCTOR_DATA)
-- NOTE: sample data only. Real credentials are not stored in this repository.
CREATE TABLE doctor_credential
(
 doctor_id int primary key,
 user_name varchar(50) not null,
 password varchar(100) not null,
 foreign key (doctor_id) references doctors(doctorid)
);

INSERT INTO doctor_credential (doctor_id, user_name, password)
VALUES
(1, 'Dr. A1', 'sample_password_1'),
(2, 'Dr. A2', 'sample_password_2'),
(3, 'Dr. A3', 'sample_password_3');
-- POINT 5

DELIMITER $$
CREATE PROCEDURE VIEW_DOCTOR_DATA(IN INPUT_USERNAME VARCHAR(100), IN INPUT_PASSWORD VARCHAR(100))
BEGIN
   DECLARE DOC_ROLE VARCHAR(100);
   DECLARE DOC_DEPT INT;
   DECLARE DOC_ID INT;
   
   -- CHECK CREDENTIAL OF THE DOCTOR
   SELECT DOCTOR_ID INTO DOC_ID
   FROM DOCTOR_CREDENTIAL
   WHERE USER_NAME= INPUT_USERNAME AND PASSWORD= INPUT_PASSWORD;
   
   -- GET ROLE AND DEPARTMENT FROM DOCTORS TABLE
   SELECT ROLE, DEPARTMENTID
   INTO DOC_ROLE, DOC_DEPT
   FROM DOCTORS WHERE DOCTORID= DOC_ID;
   
   -- SHOW APPROPRIATE PATIENTS DATA
   IF DOC_ROLE= 'Senior Doctor' THEN
      SELECT D.DOCTORID, P.Patientid, P.name, p.Gender,
      A.appointmenttime, PR.medication, L.reportdata
      FROM PATIENTS AS P INNER JOIN
      APPOINTMENTS AS A ON A.PATIENTID=P.PATIENTID
      JOIN DOCTORS D ON D.DOCTORID=A.DOCTORID
      LEFT JOIN PRESCRIPTIONS AS PR ON A.APPOINTMENTID=PR.APPOINTMENTID
      LEFT JOIN LABREPORTS AS L ON A.APPOINTMENTID=L.APPOINTMENTID
      WHERE D.DEPARTMENTID=DOC_DEPT;
   ELSE
      SELECT A.DOCTORID, P.Patientid, P.name, p.Gender,
      A.appointmenttime, PR.medication, L.reportdata
      FROM PATIENTS AS P INNER JOIN
      APPOINTMENTS AS A ON A.PATIENTID=P.PATIENTID
      LEFT JOIN PRESCRIPTIONS AS PR ON A.APPOINTMENTID=PR.APPOINTMENTID
      LEFT JOIN LABREPORTS AS L ON A.APPOINTMENTID=L.APPOINTMENTID
      WHERE A.DOCTORID= DOC_ID;
   END IF;
END $$
DELIMITER ;

CALL VIEW_DOCTOR_DATA('Dr. A1', 'your_password_here');
CALL VIEW_DOCTOR_DATA('Dr. A2', 'your_password_here');

-- POINT 6

DELIMITER //
CREATE PROCEDURE SP_MONTHLYREVENUE(IN P_YEAR INT, IN P_MONTH INT)
BEGIN
 SELECT D1.NAME AS DEPARTMENT,
    SUM(B.AMOUNT) AS TOTAL_REVENUE
    FROM BILLS AS B
    INNER JOIN APPOINTMENTS AS A ON A.APPOINTMENTID=B.APPOINTMENTID
    INNER JOIN DOCTORS AS D ON A.DOCTORID=D.DOCTORID
    INNER JOIN DEPARTMENTS AS D1 ON D1.DEPARTMENTID=D.DEPARTMENTID
    WHERE MONTH(B.BILLDATE)=P_MONTH AND YEAR(B.BILLDATE)=P_YEAR
GROUP BY D1.NAME;
END//
DELIMITER ;

CALL SP_MONTHLYREVENUE(2026,1);



