
/* ============================================================
   PART 1 : CREATE DATABASE AND TABLES 
   ============================================================ */
DROP DATABASE IF EXISTS BloodBankDB;
CREATE DATABASE BloodBankDB;
USE BloodBankDB;

-- 1. DONOR
CREATE TABLE DONOR (
    Donor_ID           INT AUTO_INCREMENT,
    Name               VARCHAR(100) NOT NULL,
    Date_of_Birth      DATE         NOT NULL,
    Blood_Group        VARCHAR(3)   NOT NULL,
    Phone              VARCHAR(15)  NOT NULL,
    Email              VARCHAR(120) NULL,
    Address            VARCHAR(255) NOT NULL,
    Eligibility_Status VARCHAR(25)  NOT NULL DEFAULT 'Eligible',
    CONSTRAINT pk_donor       PRIMARY KEY (Donor_ID),
    CONSTRAINT uq_donor_email UNIQUE (Email),
    CONSTRAINT chk_donor_bg   CHECK (Blood_Group IN ('A+','A-','B+','B-','AB+','AB-','O+','O-')),
    CONSTRAINT chk_donor_elig CHECK (Eligibility_Status IN ('Eligible','Temporarily Ineligible','Ineligible'))
);

-- 2. BLOOD_BANK
CREATE TABLE BLOOD_BANK (
    Blood_Bank_ID INT AUTO_INCREMENT,
    Bank_Name     VARCHAR(120) NOT NULL,
    Address       VARCHAR(255) NOT NULL,
    Phone         VARCHAR(15)  NOT NULL,
    Email         VARCHAR(120) NULL,
    CONSTRAINT pk_blood_bank       PRIMARY KEY (Blood_Bank_ID),
    CONSTRAINT uq_blood_bank_email UNIQUE (Email)
);

-- 3. DONATION
CREATE TABLE DONATION (
    Donation_ID     INT AUTO_INCREMENT,
    Donor_ID        INT          NOT NULL,
    Blood_Bank_ID   INT          NOT NULL,
    Donation_Date   DATE         NOT NULL,
    Donation_Type   VARCHAR(30)  NOT NULL DEFAULT 'Whole Blood',
    Volume          DECIMAL(6,2) NOT NULL,
    Donation_Status VARCHAR(20)  NOT NULL DEFAULT 'Completed',
    CONSTRAINT pk_donation       PRIMARY KEY (Donation_ID),
    CONSTRAINT chk_donation_vol  CHECK (Volume > 0),
    CONSTRAINT chk_donation_stat CHECK (Donation_Status IN ('Completed','Incomplete','Cancelled')),
    CONSTRAINT fk_donation_donor FOREIGN KEY (Donor_ID)      REFERENCES DONOR(Donor_ID)           ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_donation_bank  FOREIGN KEY (Blood_Bank_ID) REFERENCES BLOOD_BANK(Blood_Bank_ID) ON UPDATE CASCADE ON DELETE RESTRICT
);

-- 4. BLOOD_UNIT
CREATE TABLE BLOOD_UNIT (
    Blood_Unit_ID   INT AUTO_INCREMENT,
    Donation_ID     INT         NOT NULL,
    Blood_Bank_ID   INT         NOT NULL,
    Blood_Group     VARCHAR(3)  NOT NULL,
    Collection_Date DATE        NOT NULL,
    Expiry_Date     DATE        NOT NULL,
    Status          VARCHAR(20) NOT NULL DEFAULT 'Collected',
    Component_Type  VARCHAR(30) NOT NULL DEFAULT 'Whole Blood',
    CONSTRAINT pk_blood_unit    PRIMARY KEY (Blood_Unit_ID),
    CONSTRAINT uq_unit_donation UNIQUE (Donation_ID),
    CONSTRAINT chk_unit_bg      CHECK (Blood_Group IN ('A+','A-','B+','B-','AB+','AB-','O+','O-')),
    CONSTRAINT chk_unit_expiry  CHECK (Expiry_Date > Collection_Date),
    CONSTRAINT chk_unit_status  CHECK (Status IN ('Collected','Tested','Available','Reserved','Issued','Transfused','Expired','Discarded')),
    CONSTRAINT fk_unit_donation FOREIGN KEY (Donation_ID)   REFERENCES DONATION(Donation_ID)       ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_unit_bank     FOREIGN KEY (Blood_Bank_ID) REFERENCES BLOOD_BANK(Blood_Bank_ID)   ON UPDATE CASCADE ON DELETE RESTRICT
);

-- 5. BLOOD_TEST
CREATE TABLE BLOOD_TEST (
    Test_ID       INT AUTO_INCREMENT,
    Blood_Unit_ID INT         NOT NULL,
    Test_Type     VARCHAR(60) NOT NULL,
    Test_Date     DATE        NOT NULL,
    Test_Result   VARCHAR(30) NOT NULL,
    Test_Status   VARCHAR(20) NOT NULL DEFAULT 'Pending',
    CONSTRAINT pk_blood_test   PRIMARY KEY (Test_ID),
    CONSTRAINT chk_test_status CHECK (Test_Status IN ('Pending','Passed','Failed')),
    CONSTRAINT fk_test_unit    FOREIGN KEY (Blood_Unit_ID) REFERENCES BLOOD_UNIT(Blood_Unit_ID) ON UPDATE CASCADE ON DELETE CASCADE
);

-- 6. HOSPITAL
CREATE TABLE HOSPITAL (
    Hospital_ID   INT AUTO_INCREMENT,
    Hospital_Name VARCHAR(120) NOT NULL,
    Address       VARCHAR(255) NOT NULL,
    Phone         VARCHAR(15)  NOT NULL,
    Email         VARCHAR(120) NULL,
    CONSTRAINT pk_hospital       PRIMARY KEY (Hospital_ID),
    CONSTRAINT uq_hospital_email UNIQUE (Email)
);

-- 7. PATIENT
CREATE TABLE PATIENT (
    Patient_ID        INT AUTO_INCREMENT,
    Hospital_ID       INT          NOT NULL,
    Patient_Name      VARCHAR(100) NOT NULL,
    Date_of_Birth     DATE         NOT NULL,
    Blood_Group       VARCHAR(3)   NOT NULL,
    Contact_Number    VARCHAR(15)  NOT NULL,
    Medical_Condition VARCHAR(255) NULL,
    CONSTRAINT pk_patient          PRIMARY KEY (Patient_ID),
    CONSTRAINT chk_patient_bg      CHECK (Blood_Group IN ('A+','A-','B+','B-','AB+','AB-','O+','O-')),
    CONSTRAINT fk_patient_hospital FOREIGN KEY (Hospital_ID) REFERENCES HOSPITAL(Hospital_ID) ON UPDATE CASCADE ON DELETE RESTRICT
);

-- 8. BLOOD_REQUEST
CREATE TABLE BLOOD_REQUEST (
    Request_ID           INT AUTO_INCREMENT,
    Hospital_ID          INT         NOT NULL,
    Patient_ID           INT         NOT NULL,
    Request_Date         DATETIME    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    Required_Blood_Group VARCHAR(3)  NOT NULL,
    Quantity_Required    INT         NOT NULL,
    Priority             VARCHAR(10) NOT NULL DEFAULT 'Routine',
    Request_Status       VARCHAR(20) NOT NULL DEFAULT 'Open',
    CONSTRAINT pk_blood_request    PRIMARY KEY (Request_ID),
    CONSTRAINT chk_req_bg          CHECK (Required_Blood_Group IN ('A+','A-','B+','B-','AB+','AB-','O+','O-')),
    CONSTRAINT chk_req_qty         CHECK (Quantity_Required > 0),
    CONSTRAINT chk_req_priority    CHECK (Priority IN ('Emergency','Urgent','Routine')),
    CONSTRAINT chk_req_status      CHECK (Request_Status IN ('Open','Partially Fulfilled','Fulfilled','Cancelled')),
    CONSTRAINT fk_request_hospital FOREIGN KEY (Hospital_ID) REFERENCES HOSPITAL(Hospital_ID) ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_request_patient  FOREIGN KEY (Patient_ID)  REFERENCES PATIENT(Patient_ID)   ON UPDATE CASCADE ON DELETE RESTRICT
);

-- 9. BLOOD_ALLOCATION
CREATE TABLE BLOOD_ALLOCATION (
    Allocation_ID     INT AUTO_INCREMENT,
    Request_ID        INT          NOT NULL,
    Blood_Unit_ID     INT          NOT NULL,
    Allocation_Date   DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    Allocation_Status VARCHAR(20)  NOT NULL DEFAULT 'Reserved',
    Quantity          DECIMAL(6,2) NOT NULL,
    CONSTRAINT pk_blood_allocation PRIMARY KEY (Allocation_ID),
    CONSTRAINT chk_alloc_status    CHECK (Allocation_Status IN ('Reserved','Issued','Cancelled')),
    CONSTRAINT chk_alloc_qty       CHECK (Quantity > 0),
    CONSTRAINT fk_alloc_request    FOREIGN KEY (Request_ID)    REFERENCES BLOOD_REQUEST(Request_ID)  ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_alloc_unit       FOREIGN KEY (Blood_Unit_ID) REFERENCES BLOOD_UNIT(Blood_Unit_ID)  ON UPDATE CASCADE ON DELETE RESTRICT
);

-- 10. TRANSFUSION
CREATE TABLE TRANSFUSION (
    Transfusion_ID     INT AUTO_INCREMENT,
    Patient_ID         INT          NOT NULL,
    Blood_Unit_ID      INT          NOT NULL,
    Transfusion_Date   DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    Quantity           DECIMAL(6,2) NOT NULL,
    Transfusion_Status VARCHAR(20)  NOT NULL DEFAULT 'Planned',
    CONSTRAINT pk_transfusion      PRIMARY KEY (Transfusion_ID),
    CONSTRAINT uq_transfusion_unit UNIQUE (Blood_Unit_ID),
    CONSTRAINT chk_trans_qty       CHECK (Quantity > 0),
    CONSTRAINT chk_trans_status    CHECK (Transfusion_Status IN ('Planned','Started','Completed','Stopped')),
    CONSTRAINT fk_trans_patient    FOREIGN KEY (Patient_ID)    REFERENCES PATIENT(Patient_ID)       ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_trans_unit       FOREIGN KEY (Blood_Unit_ID) REFERENCES BLOOD_UNIT(Blood_Unit_ID) ON UPDATE CASCADE ON DELETE RESTRICT
);


/* ============================================================
   PART 2 : INSERT SAMPLE DATA  (Phase 3)
   ============================================================ */
INSERT INTO DONOR (Donor_ID, Name, Date_of_Birth, Blood_Group, Phone, Email, Address, Eligibility_Status) VALUES
(1, 'Aarav Sharma', '1996-05-14', 'O-',  '9876543210', 'aarav.sharma@email.com', 'Sector 17, Chandigarh', 'Eligible'),
(2, 'Priya Verma',  '1999-11-22', 'A+',  '9812345678', 'priya.verma@email.com',  'Mall Road, Solan',      'Eligible'),
(3, 'Rohan Mehta',  '1992-08-03', 'B+',  '9805512345', 'rohan.mehta@email.com',  'Lakkar Bazar, Shimla',  'Temporarily Ineligible'),
(4, 'Sneha Kapoor', '1998-02-19', 'B-',  '9816044321', 'sneha.kapoor@email.com', 'Model Town, Ludhiana',  'Eligible'),
(5, 'Karan Thakur', '1994-12-09', 'AB+', '9418077654', 'karan.thakur@email.com', 'Sanjauli, Shimla',      'Eligible');

INSERT INTO BLOOD_BANK (Blood_Bank_ID, Bank_Name, Address, Phone, Email) VALUES
(1, 'Rotary Blood Bank Chandigarh',    'Sector 37A, Chandigarh', '0172-2696057', 'info@rotarybloodbankchd.org'),
(2, 'District Red Cross Blood Centre', 'Hospital Road, Solan',   '01792-223410', 'redcross.solan@hp.gov.in'),
(3, 'IGMC Regional Blood Bank',        'Lakkar Bazar, Shimla',   '0177-2804251', 'bloodbank@igmcshimla.edu.in');

INSERT INTO DONATION (Donation_ID, Donor_ID, Blood_Bank_ID, Donation_Date, Donation_Type, Volume, Donation_Status) VALUES
(101, 1, 1, '2026-10-01', 'Whole Blood',      450.00, 'Completed'),
(102, 2, 2, '2026-10-05', 'Whole Blood',      450.00, 'Completed'),
(103, 1, 1, '2026-11-01', 'Plateletpheresis', 300.00, 'Completed'),
(104, 4, 3, '2026-11-04', 'Whole Blood',      450.00, 'Completed'),
(105, 5, 1, '2026-11-08', 'Whole Blood',      450.00, 'Completed');

INSERT INTO BLOOD_UNIT (Blood_Unit_ID, Donation_ID, Blood_Bank_ID, Blood_Group, Collection_Date, Expiry_Date, Status, Component_Type) VALUES
(1001, 101, 1, 'O-',  '2026-10-01', '2026-11-12', 'Transfused', 'Packed RBC'),
(1002, 102, 2, 'A+',  '2026-10-05', '2026-11-16', 'Reserved',   'Packed RBC'),
(1003, 103, 1, 'O-',  '2026-11-01', '2026-12-06', 'Available',  'Platelets'),
(1004, 104, 3, 'B-',  '2026-11-04', '2026-12-16', 'Available',  'Packed RBC'),
(1005, 105, 1, 'AB+', '2026-11-08', '2026-12-20', 'Tested',     'Plasma');

INSERT INTO BLOOD_TEST (Test_ID, Blood_Unit_ID, Test_Type, Test_Date, Test_Result, Test_Status) VALUES
(501, 1001, 'HIV 1 & 2 Screening',       '2026-10-02', 'Non-Reactive', 'Passed'),
(502, 1001, 'Hepatitis B & C Panel',     '2026-10-02', 'Non-Reactive', 'Passed'),
(503, 1002, 'HIV 1 & 2 Screening',       '2026-10-06', 'Non-Reactive', 'Passed'),
(504, 1003, 'Syphilis & Malaria Screen', '2026-11-02', 'Negative',     'Passed'),
(505, 1004, 'HIV & HBV/HCV NAT',         '2026-11-05', 'Non-Reactive', 'Passed'),
(506, 1005, 'Hepatitis B & C Panel',     '2026-11-09', 'Non-Reactive', 'Passed');

INSERT INTO HOSPITAL (Hospital_ID, Hospital_Name, Address, Phone, Email) VALUES
(1, 'PGIMER Trauma Centre',          'Sector 12, Chandigarh', '0172-2747585', 'bloodbank@pgimer.edu.in'),
(2, 'Regional Hospital Solan',       'Bypass Road, Solan',    '01792-220140', 'emergency@rhsolan.hp.gov.in'),
(3, 'IGMC Super Specialty Hospital', 'Ridge Road, Shimla',    '0177-2658339', 'trauma@igmcshimla.edu.in');

INSERT INTO PATIENT (Patient_ID, Hospital_ID, Patient_Name, Date_of_Birth, Blood_Group, Contact_Number, Medical_Condition) VALUES
(201, 1, 'Vikram Singh',    '1985-03-19', 'O-', '9418011223', 'Acute Trauma / Road Accident'),
(202, 2, 'Meera Devi',      '1974-09-10', 'A+', '9418099887', 'Severe Anemia / Pre-Surgery'),
(203, 3, 'Devansh Chauhan', '2001-07-25', 'B-', '9816522334', 'Emergency Orthopedic Surgery'),
(204, 1, 'Anjali Verma',    '1990-11-12', 'O-', '9876123490', 'Postpartum Hemorrhage');

INSERT INTO BLOOD_REQUEST (Request_ID, Hospital_ID, Patient_ID, Request_Date, Required_Blood_Group, Quantity_Required, Priority, Request_Status) VALUES
(301, 1, 201, '2026-10-03 14:20:00', 'O-', 1, 'Emergency', 'Fulfilled'),
(302, 2, 202, '2026-10-08 09:45:00', 'A+', 1, 'Urgent',    'Partially Fulfilled'),
(303, 3, 203, '2026-11-10 11:15:00', 'B-', 1, 'Emergency', 'Open'),
(304, 1, 204, '2026-11-11 08:30:00', 'O-', 1, 'Emergency', 'Open');

INSERT INTO BLOOD_ALLOCATION (Allocation_ID, Request_ID, Blood_Unit_ID, Allocation_Date, Allocation_Status, Quantity) VALUES
(401, 301, 1001, '2026-10-03 14:35:00', 'Issued',   450.00),
(402, 302, 1002, '2026-10-08 10:15:00', 'Reserved', 450.00);

INSERT INTO TRANSFUSION (Transfusion_ID, Patient_ID, Blood_Unit_ID, Transfusion_Date, Quantity, Transfusion_Status) VALUES
(601, 201, 1001, '2026-10-03 16:00:00', 450.00, 'Completed');


/* ============================================================
   PART 3 : VERIFICATION QUERIES  (Phase 3)
   ============================================================ */
SHOW TABLES;
DESCRIBE BLOOD_UNIT;
DESCRIBE TRANSFUSION;

-- Row count of every table
SELECT 'DONOR' AS Table_Name, COUNT(*) AS Total_Rows FROM DONOR
UNION ALL SELECT 'BLOOD_BANK',       COUNT(*) FROM BLOOD_BANK
UNION ALL SELECT 'DONATION',         COUNT(*) FROM DONATION
UNION ALL SELECT 'BLOOD_UNIT',       COUNT(*) FROM BLOOD_UNIT
UNION ALL SELECT 'BLOOD_TEST',       COUNT(*) FROM BLOOD_TEST
UNION ALL SELECT 'HOSPITAL',         COUNT(*) FROM HOSPITAL
UNION ALL SELECT 'PATIENT',          COUNT(*) FROM PATIENT
UNION ALL SELECT 'BLOOD_REQUEST',    COUNT(*) FROM BLOOD_REQUEST
UNION ALL SELECT 'BLOOD_ALLOCATION', COUNT(*) FROM BLOOD_ALLOCATION
UNION ALL SELECT 'TRANSFUSION',      COUNT(*) FROM TRANSFUSION;

-- Query 1: Donor-to-Transfusion traceability (multi-table JOIN)
SELECT t.Transfusion_ID, p.Patient_Name, p.Blood_Group AS Patient_BG, h.Hospital_Name,
       br.Priority, bu.Blood_Unit_ID, bu.Blood_Group AS Unit_BG, d.Name AS Donor_Name,
       bb.Bank_Name, t.Transfusion_Status
FROM TRANSFUSION t
JOIN PATIENT p          ON t.Patient_ID     = p.Patient_ID
JOIN BLOOD_UNIT bu      ON t.Blood_Unit_ID  = bu.Blood_Unit_ID
JOIN BLOOD_ALLOCATION ba ON bu.Blood_Unit_ID = ba.Blood_Unit_ID
JOIN BLOOD_REQUEST br   ON ba.Request_ID    = br.Request_ID
JOIN HOSPITAL h         ON br.Hospital_ID   = h.Hospital_ID
JOIN DONATION dn        ON bu.Donation_ID   = dn.Donation_ID
JOIN DONOR d            ON dn.Donor_ID      = d.Donor_ID
JOIN BLOOD_BANK bb      ON bu.Blood_Bank_ID = bb.Blood_Bank_ID;

-- Query 2: Emergency & Urgent available inventory matching
SELECT br.Request_ID, br.Priority, h.Hospital_Name, p.Patient_Name,
       br.Required_Blood_Group, bu.Blood_Unit_ID, bu.Component_Type, bu.Expiry_Date, bb.Bank_Name AS Stored_At
FROM BLOOD_REQUEST br
JOIN HOSPITAL h   ON br.Hospital_ID = h.Hospital_ID
JOIN PATIENT p    ON br.Patient_ID  = p.Patient_ID
JOIN BLOOD_UNIT bu ON (bu.Blood_Group = br.Required_Blood_Group OR bu.Blood_Group = 'O-')
JOIN BLOOD_BANK bb ON bu.Blood_Bank_ID = bb.Blood_Bank_ID
WHERE br.Request_Status IN ('Open', 'Partially Fulfilled')
  AND bu.Status = 'Available'
  AND bu.Expiry_Date > CURRENT_DATE
  AND NOT EXISTS (
      SELECT 1 FROM BLOOD_TEST bt
      WHERE bt.Blood_Unit_ID = bu.Blood_Unit_ID AND bt.Test_Status <> 'Passed'
  )
ORDER BY FIELD(br.Priority, 'Emergency', 'Urgent', 'Routine'), bu.Expiry_Date ASC;

-- Query 3: Donor contribution summary (LEFT JOIN)
SELECT d.Donor_ID, d.Name, d.Blood_Group, COUNT(dn.Donation_ID) AS Donations,
       COALESCE(SUM(dn.Volume), 0) AS Total_Volume_ml
FROM DONOR d
LEFT JOIN DONATION dn ON d.Donor_ID = dn.Donor_ID
GROUP BY d.Donor_ID, d.Name, d.Blood_Group
ORDER BY Donations DESC, d.Donor_ID ASC;

-- Query 4: Blood unit laboratory testing summary
SELECT bu.Blood_Unit_ID, bu.Blood_Group, bu.Component_Type, bu.Status,
       COUNT(bt.Test_ID) AS Tests_Completed, GROUP_CONCAT(bt.Test_Type SEPARATOR '; ') AS Panels
FROM BLOOD_UNIT bu
JOIN BLOOD_TEST bt ON bu.Blood_Unit_ID = bt.Blood_Unit_ID
GROUP BY bu.Blood_Unit_ID, bu.Blood_Group, bu.Component_Type, bu.Status;


/* ============================================================
   PART 4 : PHASE 4 - CURSOR PROCEDURES
   ============================================================ */
USE BloodBankDB;

-- Cursor 1: Donor Contribution Report
DROP PROCEDURE IF EXISTS cp_DonorContributionReport;
DELIMITER //
CREATE PROCEDURE cp_DonorContributionReport()
BEGIN
    DECLARE v_done INT DEFAULT 0;
    DECLARE v_donor_id INT;
    DECLARE v_donor_name VARCHAR(100);
    DECLARE v_donation_count INT DEFAULT 0;
    DECLARE v_total_volume DECIMAL(10,2) DEFAULT 0;

    DECLARE cur_donors CURSOR FOR
        SELECT Donor_ID, Name FROM DONOR ORDER BY Donor_ID;

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done = 1;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        RESIGNAL;
    END;

    DROP TEMPORARY TABLE IF EXISTS tmp_donor_contribution;
    CREATE TEMPORARY TABLE tmp_donor_contribution (
        Donor_ID INT,
        Donor_Name VARCHAR(100),
        Total_Donations INT,
        Total_Volume_ml DECIMAL(10,2)
    );

    OPEN cur_donors;

    donor_loop: LOOP
        FETCH cur_donors INTO v_donor_id, v_donor_name;
        IF v_done = 1 THEN
            LEAVE donor_loop;
        END IF;

        SELECT COUNT(*), COALESCE(SUM(Volume), 0)
        INTO v_donation_count, v_total_volume
        FROM DONATION
        WHERE Donor_ID = v_donor_id;

        INSERT INTO tmp_donor_contribution
        VALUES (v_donor_id, v_donor_name, v_donation_count, v_total_volume);
    END LOOP;

    CLOSE cur_donors;

    SELECT Donor_ID, Donor_Name, Total_Donations, Total_Volume_ml
    FROM tmp_donor_contribution
    ORDER BY Total_Donations DESC, Donor_ID;
END//
DELIMITER ;

-- Cursor 2: Open Request Inventory Report
DROP PROCEDURE IF EXISTS cp_OpenRequestInventoryReport;
DELIMITER //
CREATE PROCEDURE cp_OpenRequestInventoryReport()
BEGIN
    DECLARE v_done INT DEFAULT 0;
    DECLARE v_request_id INT;
    DECLARE v_priority VARCHAR(10);
    DECLARE v_required_group VARCHAR(3);
    DECLARE v_quantity_required INT;
    DECLARE v_available_units INT DEFAULT 0;

    DECLARE cur_requests CURSOR FOR
        SELECT Request_ID, Priority, Required_Blood_Group, Quantity_Required
        FROM BLOOD_REQUEST
        WHERE Request_Status IN ('Open', 'Partially Fulfilled')
        ORDER BY FIELD(Priority, 'Emergency', 'Urgent', 'Routine'),
                 Request_Date, Request_ID;

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done = 1;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        RESIGNAL;
    END;

    DROP TEMPORARY TABLE IF EXISTS tmp_request_inventory;
    CREATE TEMPORARY TABLE tmp_request_inventory (
        Request_ID INT,
        Priority VARCHAR(10),
        Required_Blood_Group VARCHAR(3),
        Quantity_Required INT,
        Compatible_Available_Units INT
    );

    OPEN cur_requests;

    request_loop: LOOP
        FETCH cur_requests
        INTO v_request_id, v_priority, v_required_group, v_quantity_required;

        IF v_done = 1 THEN
            LEAVE request_loop;
        END IF;

        SELECT COUNT(*)
        INTO v_available_units
        FROM BLOOD_UNIT bu
        WHERE (bu.Blood_Group = v_required_group OR bu.Blood_Group = 'O-')
          AND bu.Status = 'Available'
          AND bu.Expiry_Date > CURRENT_DATE
          AND EXISTS (
              SELECT 1 FROM BLOOD_TEST bt
              WHERE bt.Blood_Unit_ID = bu.Blood_Unit_ID
          )
          AND NOT EXISTS (
              SELECT 1 FROM BLOOD_TEST bt
              WHERE bt.Blood_Unit_ID = bu.Blood_Unit_ID
                AND bt.Test_Status <> 'Passed'
          )
          AND NOT EXISTS (
              SELECT 1 FROM BLOOD_ALLOCATION ba
              WHERE ba.Blood_Unit_ID = bu.Blood_Unit_ID
                AND ba.Allocation_Status IN ('Reserved', 'Issued')
          )
          AND NOT EXISTS (
              SELECT 1 FROM TRANSFUSION tr
              WHERE tr.Blood_Unit_ID = bu.Blood_Unit_ID
          );

        INSERT INTO tmp_request_inventory
        VALUES (v_request_id, v_priority, v_required_group,
                v_quantity_required, v_available_units);
    END LOOP;

    CLOSE cur_requests;

    SELECT Request_ID, Priority, Required_Blood_Group,
           Quantity_Required, Compatible_Available_Units
    FROM tmp_request_inventory
    ORDER BY FIELD(Priority, 'Emergency', 'Urgent', 'Routine'), Request_ID;
END//
DELIMITER ;


/* ============================================================
   PART 4B : PHASE 4 - STORED PROCEDURES
   ============================================================ */

-- Stored Procedure 1: Register Donation and Generate Blood Unit
DROP PROCEDURE IF EXISTS sp_RegisterDonationAndUnit;
DELIMITER //
CREATE PROCEDURE sp_RegisterDonationAndUnit(
    IN p_donor_id INT,
    IN p_blood_bank_id INT,
    IN p_donation_date DATE,
    IN p_donation_type VARCHAR(30),
    IN p_component_type VARCHAR(30),
    IN p_volume DECIMAL(6,2),
    IN p_blood_group VARCHAR(3),
    IN p_expiry_date DATE,
    OUT p_donation_id INT,
    OUT p_blood_unit_id INT
)
BEGIN
    DECLARE v_eligibility VARCHAR(25);
    DECLARE v_donor_found INT DEFAULT 1;
    DECLARE v_bank_count INT DEFAULT 0;

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_donor_found = 0;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    SET p_donation_id = NULL;
    SET p_blood_unit_id = NULL;

    IF p_donor_id IS NULL OR p_blood_bank_id IS NULL
       OR p_donation_date IS NULL OR p_expiry_date IS NULL
       OR p_donation_type IS NULL OR p_component_type IS NULL
       OR p_volume IS NULL OR p_blood_group IS NULL THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'All donation input values are required.';
    END IF;

    IF p_donation_date > CURRENT_DATE THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Donation date cannot be in the future.';
    END IF;

    IF p_volume <= 0 OR p_expiry_date <= p_donation_date THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Invalid donation volume or expiry date.';
    END IF;

    IF p_blood_group NOT IN ('A+', 'A-', 'B+', 'B-', 'AB+', 'AB-', 'O+', 'O-') THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Invalid blood group.';
    END IF;

    START TRANSACTION;

    SELECT Eligibility_Status
    INTO v_eligibility
    FROM DONOR
    WHERE Donor_ID = p_donor_id;

    IF v_donor_found = 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Donor does not exist.';
    END IF;

    IF v_eligibility <> 'Eligible' THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Donor is not eligible to donate.';
    END IF;

    SELECT COUNT(*) INTO v_bank_count
    FROM BLOOD_BANK
    WHERE Blood_Bank_ID = p_blood_bank_id;

    IF v_bank_count = 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Blood bank does not exist.';
    END IF;

    INSERT INTO DONATION
        (Donor_ID, Blood_Bank_ID, Donation_Date, Donation_Type,
         Volume, Donation_Status)
    VALUES
        (p_donor_id, p_blood_bank_id, p_donation_date, p_donation_type,
         p_volume, 'Completed');

    SET p_donation_id = LAST_INSERT_ID();

    INSERT INTO BLOOD_UNIT
        (Donation_ID, Blood_Bank_ID, Blood_Group, Collection_Date,
         Expiry_Date, Status, Component_Type)
    VALUES
        (p_donation_id, p_blood_bank_id, p_blood_group, p_donation_date,
         p_expiry_date, 'Collected', p_component_type);

    SET p_blood_unit_id = LAST_INSERT_ID();

    COMMIT;
END//
DELIMITER ;

-- Stored Procedure 2: Allocate Available Blood Units
DROP PROCEDURE IF EXISTS sp_AllocateAvailableUnits;
DELIMITER //
CREATE PROCEDURE sp_AllocateAvailableUnits(
    IN p_request_id INT,
    IN p_quantity_per_unit DECIMAL(6,2),
    OUT p_allocated_count INT
)
BEGIN
    DECLARE v_done INT DEFAULT 0;
    DECLARE v_request_found INT DEFAULT 1;
    DECLARE v_required_group VARCHAR(3);
    DECLARE v_required_units INT;
    DECLARE v_already_allocated INT DEFAULT 0;
    DECLARE v_needed INT DEFAULT 0;
    DECLARE v_unit_id INT;
    DECLARE v_priority VARCHAR(10);
    DECLARE v_request_status VARCHAR(20);

    DECLARE cur_units CURSOR FOR
        SELECT bu.Blood_Unit_ID
        FROM BLOOD_UNIT bu
        WHERE (bu.Blood_Group = v_required_group OR bu.Blood_Group = 'O-')
          AND bu.Status = 'Available'
          AND bu.Expiry_Date > CURRENT_DATE
          AND EXISTS (
              SELECT 1 FROM BLOOD_TEST bt
              WHERE bt.Blood_Unit_ID = bu.Blood_Unit_ID
          )
          AND NOT EXISTS (
              SELECT 1 FROM BLOOD_TEST bt
              WHERE bt.Blood_Unit_ID = bu.Blood_Unit_ID
                AND bt.Test_Status <> 'Passed'
          )
          AND NOT EXISTS (
              SELECT 1 FROM BLOOD_ALLOCATION ba
              WHERE ba.Blood_Unit_ID = bu.Blood_Unit_ID
                AND ba.Allocation_Status IN ('Reserved', 'Issued')
          )
          AND NOT EXISTS (
              SELECT 1 FROM TRANSFUSION tr
              WHERE tr.Blood_Unit_ID = bu.Blood_Unit_ID
          )
        ORDER BY bu.Expiry_Date, bu.Blood_Unit_ID;

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done = 1;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    SET p_allocated_count = 0;

    IF p_request_id IS NULL OR p_request_id <= 0
       OR p_quantity_per_unit IS NULL OR p_quantity_per_unit <= 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'A valid request ID and positive unit quantity are required.';
    END IF;

    START TRANSACTION;

    SELECT Required_Blood_Group, Quantity_Required, Priority, Request_Status
    INTO v_required_group, v_required_units, v_priority, v_request_status
    FROM BLOOD_REQUEST
    WHERE Request_ID = p_request_id;

    IF v_done = 1 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Blood request does not exist.';
    END IF;

    IF v_request_status NOT IN ('Open', 'Partially Fulfilled') THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Request is not open for allocation.';
    END IF;

    -- Priority rule: Emergency > Urgent > Routine
    IF v_priority IN ('Urgent', 'Routine') AND EXISTS (
        SELECT 1 FROM BLOOD_REQUEST
        WHERE Request_Status IN ('Open', 'Partially Fulfilled')
          AND Priority = 'Emergency'
          AND Request_ID <> p_request_id
    ) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'An open Emergency request must be handled first.';
    END IF;

    IF v_priority = 'Routine' AND EXISTS (
        SELECT 1 FROM BLOOD_REQUEST
        WHERE Request_Status IN ('Open', 'Partially Fulfilled')
          AND Priority = 'Urgent'
          AND Request_ID <> p_request_id
    ) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'An open Urgent request must be handled before Routine requests.';
    END IF;

    SELECT COUNT(*) INTO v_already_allocated
    FROM BLOOD_ALLOCATION
    WHERE Request_ID = p_request_id
      AND Allocation_Status IN ('Reserved', 'Issued');

    SET v_needed = v_required_units - v_already_allocated;

    IF v_needed > 0 THEN
        SET v_done = 0;
        OPEN cur_units;

        allocation_loop: LOOP
            FETCH cur_units INTO v_unit_id;
            IF v_done = 1 OR p_allocated_count >= v_needed THEN
                LEAVE allocation_loop;
            END IF;

            INSERT INTO BLOOD_ALLOCATION
                (Request_ID, Blood_Unit_ID, Allocation_Status, Quantity)
            VALUES
                (p_request_id, v_unit_id, 'Reserved', p_quantity_per_unit);

            UPDATE BLOOD_UNIT
            SET Status = 'Reserved'
            WHERE Blood_Unit_ID = v_unit_id;

            SET p_allocated_count = p_allocated_count + 1;
        END LOOP;

        CLOSE cur_units;
    END IF;

    SELECT COUNT(*) INTO v_already_allocated
    FROM BLOOD_ALLOCATION
    WHERE Request_ID = p_request_id
      AND Allocation_Status IN ('Reserved', 'Issued');

    UPDATE BLOOD_REQUEST
    SET Request_Status =
        CASE
            WHEN v_already_allocated >= v_required_units THEN 'Fulfilled'
            WHEN v_already_allocated > 0 THEN 'Partially Fulfilled'
            ELSE 'Open'
        END
    WHERE Request_ID = p_request_id;

    COMMIT;
END//
DELIMITER ;


/* ============================================================
   PART 4C : PHASE 4 - USER-DEFINED FUNCTIONS
   ============================================================ */

-- Function 1: Donor age
DROP FUNCTION IF EXISTS fn_DonorAge;
DELIMITER //
CREATE FUNCTION fn_DonorAge(p_donor_id INT)
RETURNS INT
READS SQL DATA
BEGIN
    DECLARE v_dob DATE;
    DECLARE v_found INT DEFAULT 1;

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_found = 0;

    IF p_donor_id IS NULL OR p_donor_id <= 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'A valid donor ID is required.';
    END IF;

    SELECT Date_of_Birth
    INTO v_dob
    FROM DONOR
    WHERE Donor_ID = p_donor_id;

    IF v_found = 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Donor does not exist.';
    END IF;

    IF v_dob > CURRENT_DATE THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Donor date of birth cannot be in the future.';
    END IF;

    RETURN TIMESTAMPDIFF(YEAR, v_dob, CURRENT_DATE);
END//
DELIMITER ;

-- Function 2: Count compatible available units for a request
DROP FUNCTION IF EXISTS fn_CompatibleAvailableUnits;
DELIMITER //
CREATE FUNCTION fn_CompatibleAvailableUnits(p_request_id INT)
RETURNS INT
READS SQL DATA
BEGIN
    DECLARE v_required_group VARCHAR(3);
    DECLARE v_found INT DEFAULT 1;
    DECLARE v_count INT DEFAULT 0;

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_found = 0;

    IF p_request_id IS NULL OR p_request_id <= 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'A valid request ID is required.';
    END IF;

    SELECT Required_Blood_Group
    INTO v_required_group
    FROM BLOOD_REQUEST
    WHERE Request_ID = p_request_id;

    IF v_found = 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Blood request does not exist.';
    END IF;

    SELECT COUNT(*)
    INTO v_count
    FROM BLOOD_UNIT bu
    WHERE (bu.Blood_Group = v_required_group OR bu.Blood_Group = 'O-')
      AND bu.Status = 'Available'
      AND bu.Expiry_Date > CURRENT_DATE
      AND EXISTS (
          SELECT 1 FROM BLOOD_TEST bt
          WHERE bt.Blood_Unit_ID = bu.Blood_Unit_ID
      )
      AND NOT EXISTS (
          SELECT 1 FROM BLOOD_TEST bt
          WHERE bt.Blood_Unit_ID = bu.Blood_Unit_ID
            AND bt.Test_Status <> 'Passed'
      )
      AND NOT EXISTS (
          SELECT 1 FROM BLOOD_ALLOCATION ba
          WHERE ba.Blood_Unit_ID = bu.Blood_Unit_ID
            AND ba.Allocation_Status IN ('Reserved', 'Issued')
      )
      AND NOT EXISTS (
          SELECT 1 FROM TRANSFUSION tr
          WHERE tr.Blood_Unit_ID = bu.Blood_Unit_ID
      );

    RETURN v_count;
END//
DELIMITER ;


/* ============================================================
   PART 4D : PHASE 4 - TRIGGERS
   ============================================================ */

-- Trigger 1: Validate blood allocation (BEFORE INSERT)
DROP TRIGGER IF EXISTS trg_ValidateBloodAllocation;
DELIMITER //
CREATE TRIGGER trg_ValidateBloodAllocation
BEFORE INSERT ON BLOOD_ALLOCATION
FOR EACH ROW
BEGIN
    DECLARE v_unit_group VARCHAR(3);
    DECLARE v_unit_status VARCHAR(20);
    DECLARE v_expiry DATE;
    DECLARE v_request_group VARCHAR(3);
    DECLARE v_request_status VARCHAR(20);
    DECLARE v_test_count INT DEFAULT 0;
    DECLARE v_failed_count INT DEFAULT 0;
    DECLARE v_active_count INT DEFAULT 0;
    DECLARE v_transfusion_count INT DEFAULT 0;
    DECLARE v_missing INT DEFAULT 0;

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_missing = 1;

    IF NEW.Quantity IS NULL OR NEW.Quantity <= 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Allocation quantity must be greater than zero.';
    END IF;

    SELECT Blood_Group, Status, Expiry_Date
    INTO v_unit_group, v_unit_status, v_expiry
    FROM BLOOD_UNIT
    WHERE Blood_Unit_ID = NEW.Blood_Unit_ID;

    IF v_missing = 1 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Blood unit does not exist.';
    END IF;

    SELECT Required_Blood_Group, Request_Status
    INTO v_request_group, v_request_status
    FROM BLOOD_REQUEST
    WHERE Request_ID = NEW.Request_ID;

    IF v_missing = 1 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Blood request does not exist.';
    END IF;

    IF v_request_status NOT IN ('Open', 'Partially Fulfilled') THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Only open requests can receive allocations.';
    END IF;

    IF v_unit_status <> 'Available' OR v_expiry <= CURRENT_DATE THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Blood unit is not available or has expired.';
    END IF;

    IF v_unit_group <> v_request_group AND v_unit_group <> 'O-' THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Blood group is not compatible with this request.';
    END IF;

    SELECT COUNT(*),
           COALESCE(SUM(CASE WHEN Test_Status <> 'Passed' THEN 1 ELSE 0 END), 0)
    INTO v_test_count, v_failed_count
    FROM BLOOD_TEST
    WHERE Blood_Unit_ID = NEW.Blood_Unit_ID;

    IF v_test_count = 0 OR v_failed_count > 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Unit must have tests recorded and all tests must pass.';
    END IF;

    SELECT COUNT(*) INTO v_active_count
    FROM BLOOD_ALLOCATION
    WHERE Blood_Unit_ID = NEW.Blood_Unit_ID
      AND Allocation_Status IN ('Reserved', 'Issued');

    IF v_active_count > 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Blood unit already has an active allocation.';
    END IF;

    SELECT COUNT(*) INTO v_transfusion_count
    FROM TRANSFUSION
    WHERE Blood_Unit_ID = NEW.Blood_Unit_ID;

    IF v_transfusion_count > 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'A transfused unit cannot be allocated again.';
    END IF;
END//
DELIMITER ;

-- Trigger 2: Update blood unit after completed transfusion (AFTER INSERT)
DROP TRIGGER IF EXISTS trg_AfterTransfusionUpdateUnit;
DELIMITER //
CREATE TRIGGER trg_AfterTransfusionUpdateUnit
AFTER INSERT ON TRANSFUSION
FOR EACH ROW
BEGIN
    DECLARE v_unit_status VARCHAR(20);
    DECLARE v_expiry DATE;
    DECLARE v_test_count INT DEFAULT 0;
    DECLARE v_failed_count INT DEFAULT 0;
    DECLARE v_issued_allocation_count INT DEFAULT 0;
    DECLARE v_compatible_count INT DEFAULT 0;
    DECLARE v_missing INT DEFAULT 0;

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_missing = 1;

    IF NEW.Transfusion_Status = 'Completed' THEN
        SELECT Status, Expiry_Date
        INTO v_unit_status, v_expiry
        FROM BLOOD_UNIT
        WHERE Blood_Unit_ID = NEW.Blood_Unit_ID;

        IF v_missing = 1 THEN
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'Blood unit does not exist.';
        END IF;

        IF v_unit_status <> 'Issued' OR v_expiry <= CURRENT_DATE THEN
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'Completed transfusion requires an unexpired issued unit.';
        END IF;

        SELECT COUNT(*),
               COALESCE(SUM(CASE WHEN Test_Status <> 'Passed' THEN 1 ELSE 0 END), 0)
        INTO v_test_count, v_failed_count
        FROM BLOOD_TEST
        WHERE Blood_Unit_ID = NEW.Blood_Unit_ID;

        IF v_test_count = 0 OR v_failed_count > 0 THEN
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'Transfusion rejected: unit testing is incomplete or failed.';
        END IF;

        SELECT COUNT(*) INTO v_issued_allocation_count
        FROM BLOOD_ALLOCATION
        WHERE Blood_Unit_ID = NEW.Blood_Unit_ID
          AND Allocation_Status = 'Issued';

        IF v_issued_allocation_count = 0 THEN
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'Transfusion requires an issued allocation.';
        END IF;

        SELECT COUNT(*)
        INTO v_compatible_count
        FROM BLOOD_UNIT bu
        JOIN PATIENT p ON p.Patient_ID = NEW.Patient_ID
        WHERE bu.Blood_Unit_ID = NEW.Blood_Unit_ID
          AND (bu.Blood_Group = p.Blood_Group OR bu.Blood_Group = 'O-');

        IF v_compatible_count = 0 THEN
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'Blood unit is not compatible with the patient.';
        END IF;

        UPDATE BLOOD_UNIT
        SET Status = 'Transfused'
        WHERE Blood_Unit_ID = NEW.Blood_Unit_ID;
    END IF;
END//
DELIMITER ;


/* ============================================================
   PART 5 : DEMO - FUNCTIONS AND CURSOR REPORTS (safe to run)
   ============================================================ */
USE BloodBankDB;

-- Function 1: age of every donor
SELECT Donor_ID, Name, fn_DonorAge(Donor_ID) AS Donor_Age FROM DONOR;

-- Function 2: compatible units for every open request
SELECT Request_ID, fn_CompatibleAvailableUnits(Request_ID) AS Compatible_Units
FROM BLOOD_REQUEST
WHERE Request_Status IN ('Open', 'Partially Fulfilled');

-- Cursor 1 and Cursor 2
CALL cp_DonorContributionReport();
CALL cp_OpenRequestInventoryReport();


/* ============================================================
   PART 6 : DEMO - STORED PROCEDURES AND TRIGGER 2 (changes data)
   Run these in order, one after another.
   ============================================================ */

-- 6.1 Register a new donation (donor 2 is Eligible, bank 2 exists)
CALL sp_RegisterDonationAndUnit(2, 2, CURDATE(), 'Whole Blood', 'Packed RBC',
                                450.00, 'A+', DATE_ADD(CURDATE(), INTERVAL 42 DAY),
                                @new_donation_id, @new_unit_id);
SELECT @new_donation_id AS New_Donation_ID, @new_unit_id AS New_Blood_Unit_ID;

SELECT * FROM DONATION   WHERE Donation_ID  = @new_donation_id;
SELECT * FROM BLOOD_UNIT WHERE Blood_Unit_ID = @new_unit_id;

-- 6.2 Allocate units to Emergency request 303 (needs B-)
CALL sp_AllocateAvailableUnits(303, 450.00, @allocated);
SELECT @allocated AS Units_Allocated;

SELECT * FROM BLOOD_ALLOCATION WHERE Request_ID = 303;
SELECT Request_ID, Request_Status FROM BLOOD_REQUEST WHERE Request_ID = 303;
SELECT Blood_Unit_ID, Status FROM BLOOD_UNIT WHERE Blood_Unit_ID = 1004;

-- 6.3 Trigger 2: issue the unit, then complete the transfusion
UPDATE BLOOD_ALLOCATION SET Allocation_Status = 'Issued'
WHERE Request_ID = 303 AND Blood_Unit_ID = 1004;

UPDATE BLOOD_UNIT SET Status = 'Issued' WHERE Blood_Unit_ID = 1004;

INSERT INTO TRANSFUSION (Patient_ID, Blood_Unit_ID, Quantity, Transfusion_Status)
VALUES (203, 1004, 450.00, 'Completed');

-- Unit 1004 should now be 'Transfused'
SELECT Blood_Unit_ID, Status FROM BLOOD_UNIT WHERE Blood_Unit_ID = 1004;


/* ============================================================
   PART 7 : ERROR TESTS - EACH STATEMENT IS EXPECTED TO FAIL
   Run ONE statement at a time (select it, then Ctrl+Enter).
   ============================================================ */

-- 7.1 Duplicate primary key
INSERT INTO DONOR (Donor_ID, Name, Date_of_Birth, Blood_Group, Phone, Address)
 VALUES (1, 'Dup', '1990-01-01', 'O+', '9999999999', 'Addr');

-- 7.2 Invalid foreign key
INSERT INTO DONATION (Donor_ID, Blood_Bank_ID, Donation_Date, Volume)
VALUES (999, 1, '2026-11-10', 450.00);

-- 7.3 Duplicate UNIQUE FK (unit 1001 already transfused)
INSERT INTO TRANSFUSION (Patient_ID, Blood_Unit_ID, Quantity) VALUES (202, 1001, 450.00);

-- 7.4 CHECK violation (Expiry_Date <= Collection_Date)
INSERT INTO BLOOD_UNIT (Donation_ID, Blood_Bank_ID, Blood_Group, Collection_Date, Expiry_Date)
VALUES (103, 1, 'O-', '2026-11-10', '2026-11-05');

-- 7.5 Trigger 1: allocating an already-transfused unit must fail
INSERT INTO BLOOD_ALLOCATION (Request_ID, Blood_Unit_ID, Quantity) VALUES (304, 1001, 450.00);

-- 7.6 Procedure 1: ineligible donor (donor 3) must fail
CALL sp_RegisterDonationAndUnit(3, 1, CURDATE(), 'Whole Blood', 'Packed RBC',
                                 450.00, 'B+', DATE_ADD(CURDATE(), INTERVAL 42 DAY), @d, @u);

-- 7.7 Function 1: non-existing donor must fail
SELECT fn_DonorAge(999);

-- 7.8 Procedure 2: Urgent request 302 is blocked while Emergency request 304 is open
CALL sp_AllocateAvailableUnits(302, 450.00, @c);