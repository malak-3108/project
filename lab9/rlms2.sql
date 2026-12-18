CREATE DATABASE rlms2;
USE rlms2;

CREATE TABLE Person (
pid INT PRIMARY KEY,
firstName VARCHAR(100) NOT NULL,
lastName VARCHAR(100) NOT NULL,
email VARCHAR(150) NOT NULL UNIQUE, -- assumption stated in report
affiliation VARCHAR(150) NOT NULL,
startDate DATE NOT NULL,
endDate DATE
);

CREATE TABLE Student (
pid INT PRIMARY KEY,
program VARCHAR(20) NOT NULL,
FOREIGN KEY (pid) REFERENCES Person(pid) ON DELETE CASCADE
);

CREATE TABLE Employee (
pid INT PRIMARY KEY,
phone VARCHAR(30) NOT NULL,
office VARCHAR(100) NOT NULL,
position VARCHAR(100) NOT NULL,
supervisorPid INT,
FOREIGN KEY (pid) REFERENCES Person(pid) ON DELETE CASCADE,
FOREIGN KEY (supervisorPid) REFERENCES Employee(pid) ON
DELETE SET NULL
);

CREATE TABLE Academic (
pid INT PRIMARY KEY,
FOREIGN KEY (pid) REFERENCES Employee(pid) ON DELETE CASCADE
);

CREATE TABLE Administrative (
pid INT PRIMARY KEY,
FOREIGN KEY (pid) REFERENCES Employee(pid) ON DELETE CASCADE
);

CREATE TABLE Technical (
pid INT PRIMARY KEY,
FOREIGN KEY (pid) REFERENCES Employee(pid) ON DELETE CASCADE
);

CREATE TABLE Faculty (
pid INT PRIMARY KEY,
FOREIGN KEY (pid) REFERENCES Academic(pid) ON DELETE CASCADE
);

CREATE TABLE Advises (
academicPid INT NOT NULL,
studentPid INT NOT NULL,
PRIMARY KEY (academicPid, studentPid),
FOREIGN KEY (academicPid) REFERENCES Academic(pid),
FOREIGN KEY (studentPid) REFERENCES Student(pid) ON DELETE
CASCADE
);

CREATE TABLE Laboratory (
labId INT PRIMARY KEY,
name VARCHAR(150) NOT NULL,
building VARCHAR(100) NOT NULL,
roomNumber VARCHAR(50) NOT NULL,
discipline VARCHAR(150) NOT NULL,
supervisorPid INT NOT NULL,
FOREIGN KEY (supervisorPid) REFERENCES Faculty(pid)
);

CREATE TABLE Attached (
pid INT NOT NULL,
labId INT NOT NULL,
PRIMARY KEY (pid, labId),
FOREIGN KEY (pid) REFERENCES Person(pid) ON DELETE CASCADE,
FOREIGN KEY (labId) REFERENCES Laboratory(labId) ON DELETE
CASCADE
);

CREATE TABLE ResearchProject (
code VARCHAR(50) PRIMARY KEY,
title VARCHAR(200) NOT NULL,
startDate DATE NOT NULL,
endDate DATE NOT NULL,
status VARCHAR(20) NOT NULL DEFAULT 'Proposed'
);

CREATE TABLE Participates (
pid INT NOT NULL,
projectCode VARCHAR(50) NOT NULL,
role VARCHAR(30) NOT NULL,
PRIMARY KEY (pid, projectCode),
FOREIGN KEY (pid) REFERENCES Person(pid),
FOREIGN KEY (projectCode) REFERENCES ResearchProject(code)
ON DELETE CASCADE
);

CREATE TABLE Budget (
budgetLine VARCHAR(50) PRIMARY KEY,
amountGranted DECIMAL(12,2) NOT NULL,
amountDisbursed DECIMAL(12,2) NOT NULL DEFAULT 0,
startDate DATE NOT NULL,
endDate DATE NOT NULL,
managerPid INT NOT NULL,
FOREIGN KEY (managerPid) REFERENCES Academic(pid)
);

CREATE TABLE FundsPrj (
budgetLine VARCHAR(50) NOT NULL,
projectCode VARCHAR(50) NOT NULL,
PRIMARY KEY (budgetLine, projectCode),
FOREIGN KEY (budgetLine) REFERENCES Budget(budgetLine),
FOREIGN KEY (projectCode) REFERENCES ResearchProject(code)
ON DELETE CASCADE
);

CREATE TABLE FundsLab (
budgetLine VARCHAR(50) NOT NULL,
labId INT NOT NULL,
PRIMARY KEY (budgetLine, labId),
FOREIGN KEY (budgetLine) REFERENCES Budget(budgetLine),
FOREIGN KEY (labId) REFERENCES Laboratory(labId) ON DELETE
CASCADE
);

CREATE TABLE EquipmentModel (
modelId INT PRIMARY KEY,
commercialName VARCHAR(150) NOT NULL,
manufacturer VARCHAR(150) NOT NULL,
category VARCHAR(100) NOT NULL,
requiredEnvironment VARCHAR(200) NOT NULL,
trainingMandatory BOOLEAN NOT NULL
);

CREATE TABLE EquipmentUnit (
serialNo VARCHAR(100) PRIMARY KEY,
acquisitionDate DATE NOT NULL,
purchaseCost DECIMAL(12,2) NOT NULL,
status VARCHAR(30) NOT NULL DEFAULT 'InService',
portable BOOLEAN NOT NULL,
modelId INT NOT NULL,
labId INT NOT NULL,
FOREIGN KEY (modelId) REFERENCES EquipmentModel(modelId),
FOREIGN KEY (labId) REFERENCES Laboratory(labId)
);

CREATE TABLE Certification (
code VARCHAR(50) PRIMARY KEY,
title VARCHAR(150) NOT NULL,
issuingAuthority VARCHAR(150) NOT NULL,
validityPeriod INT NOT NULL,
safetyLevel VARCHAR(100) NOT NULL
);

CREATE TABLE Requires (
modelId INT NOT NULL,
certCode VARCHAR(50) NOT NULL,
PRIMARY KEY (modelId, certCode),
FOREIGN KEY (modelId) REFERENCES EquipmentModel(modelId) ON
DELETE CASCADE,
FOREIGN KEY (certCode) REFERENCES Certification(code)
);

CREATE TABLE Holds (
pid INT NOT NULL,
certCode VARCHAR(50) NOT NULL,
issueDate DATE NOT NULL,
expirationDate DATE NOT NULL,
grade VARCHAR(50),
PRIMARY KEY (pid, certCode),
FOREIGN KEY (pid) REFERENCES Person(pid) ON DELETE CASCADE,
FOREIGN KEY (certCode) REFERENCES Certification(code)
);

CREATE TABLE Reservation (
resId INT PRIMARY KEY,
submissionTS TIMESTAMP NOT NULL,
plannedStart TIMESTAMP NOT NULL,
plannedEnd TIMESTAMP NOT NULL,
purpose VARCHAR(255) NOT NULL,
status VARCHAR(20) NOT NULL DEFAULT 'Pending',
madeByPid INT NOT NULL,
projectCode VARCHAR(50) NOT NULL,
approverPid INT,
FOREIGN KEY (madeByPid) REFERENCES Person(pid),
FOREIGN KEY (projectCode) REFERENCES ResearchProject(code),
FOREIGN KEY (approverPid) REFERENCES Person(pid) ON DELETE
SET NULL
);

CREATE TABLE Reserves (
resId INT NOT NULL,
serialNo VARCHAR(100) NOT NULL,
PRIMARY KEY (resId, serialNo),
FOREIGN KEY (resId) REFERENCES Reservation(resId) ON DELETE
CASCADE,
FOREIGN KEY (serialNo) REFERENCES EquipmentUnit(serialNo)
);

CREATE TABLE Maintenance (
serialNo VARCHAR(100) NOT NULL,
startTS TIMESTAMP NOT NULL,
endTS TIMESTAMP NOT NULL,
type VARCHAR(20) NOT NULL,
description VARCHAR(255) NOT NULL,
cost DECIMAL(12,2) NOT NULL,
outcome VARCHAR(30) NOT NULL,
technicalPid INT NOT NULL,
PRIMARY KEY (serialNo, startTS),
FOREIGN KEY (serialNo) REFERENCES EquipmentUnit(serialNo) ON
DELETE CASCADE,
FOREIGN KEY (technicalPid) REFERENCES Technical(pid)
);

CREATE TABLE CalibrationRecord (
serialNo VARCHAR(100) NOT NULL,
calibDate DATE NOT NULL,
calibrationType VARCHAR(100) NOT NULL,
result VARCHAR(20) NOT NULL,
nextDueDate DATE NOT NULL,
remarks VARCHAR(255),
PRIMARY KEY (serialNo, calibDate),
FOREIGN KEY (serialNo) REFERENCES EquipmentUnit(serialNo) ON
DELETE CASCADE
);

CREATE TABLE Consumable (
consId INT PRIMARY KEY,
name VARCHAR(150) NOT NULL,
unitOfMeasure VARCHAR(50) NOT NULL,
hazardLevel VARCHAR(100) NOT NULL,
reorderThreshold DECIMAL(12,2) NOT NULL
);

CREATE TABLE Supplier (
suppId INT PRIMARY KEY,
name VARCHAR(150) NOT NULL,
contactEmail VARCHAR(150) NOT NULL,
phone VARCHAR(30) NOT NULL
);

CREATE TABLE Supplies (
suppId INT NOT NULL,
consId INT NOT NULL,
labId INT NOT NULL,
unitPrice DECIMAL(12,2) NOT NULL,
PRIMARY KEY (suppId, consId, labId),
FOREIGN KEY (suppId) REFERENCES Supplier(suppId),
FOREIGN KEY (consId) REFERENCES Consumable(consId),
FOREIGN KEY (labId) REFERENCES Laboratory(labId)
);

CREATE TABLE Stocks (
labId INT NOT NULL,
consId INT NOT NULL,
quantityOnHand DECIMAL(12,2) NOT NULL,
lastRestockDate DATE NOT NULL,
storageCondition VARCHAR(150),
technicalPid INT NOT NULL,
monitoringSince DATE NOT NULL,
PRIMARY KEY (labId, consId),
FOREIGN KEY (labId) REFERENCES Laboratory(labId),
FOREIGN KEY (consId) REFERENCES Consumable(consId),
FOREIGN KEY (technicalPid) REFERENCES Technical(pid)
);

CREATE TABLE Consumes (
resId INT NOT NULL,
labId INT NOT NULL,
consId INT NOT NULL,
quantityUsed DECIMAL(12,2) NOT NULL,
PRIMARY KEY (resId, labId, consId),
FOREIGN KEY (resId) REFERENCES Reservation(resId) ON DELETE
CASCADE,
FOREIGN KEY (labId, consId) REFERENCES Stocks(labId, consId)
);

INSERT INTO Person VALUES
(1,'Omar','Alaoui','omar.alaoui@um6p.ma','UM6P','2018-01-08',NULL),
(2,'Karim','Bennani','karim.bennani@um6p.ma','UM6P','2019-09-01',NULL),
(3,'Salma','Idrissi','salma.idrissi@um6p.ma','UM6P','2020-02-01',NULL),
(4,'Nadia','Tazi','nadia.tazi@inria.fr','INRIA','2023-10-01','2026-09-30'),
(5,'Amal','Chraibi','amal.chraibi@um6p.ma','UM6P','2021-03-15',NULL),
(6,'Youssef','Berrada','youssef.berrada@um6p.ma','UM6P','2022-01-10',NULL),
(7,'Hind','Senhaji','hind.senhaji@um6p.ma','UM6P','2020-06-01',NULL),
(8,'Mehdi','Ouazzani','mehdi.ouazzani@um6p.ma','UM6P','2024-09-01',NULL),
(9,'Firdawse','Zniber','firdawse.zniber@um6p.ma','UM6P','2025-09-01',NULL),
(10,'Ali','Rguibi','ali.rguibi@um6p.ma','UM6P','2026-09-01',NULL);

INSERT INTO Student VALUES (8,'PhD'),(9,'MSc'),(10,'BSc');

INSERT INTO Employee VALUES
(1,'0601','A-100','dean',NULL),
(2,'0602','B-201','faculty',1),
(3,'0603','B-202','faculty',1),
(4,'0604','B-210','postdoc',2),
(5,'0605','A-101','secretary',1),
(6,'0606','C-001','technician',2),
(7,'0607','C-002','lab manager',3);

INSERT INTO Academic VALUES (1),(2),(3),(4);

INSERT INTO Administrative VALUES (5);

INSERT INTO Technical VALUES (6),(7);

INSERT INTO Faculty VALUES (2),(3);

INSERT INTO Advises VALUES (2,8),(3,9),(2,10);

INSERT INTO Laboratory VALUES
(1,'Physics Laboratory','Riad5','R5-110','Physics',2),
(2,'Data Systems Lab','Riad5','R5-210','Data Management',2),
(3,'BioLab','Sciences Building','SB-010','Biochemistry',3);

INSERT INTO Attached VALUES
(2,1),(8,1),(6,1),(3,2),(9,2),(8,2),(4,2),(7,3);

INSERT INTO ResearchProject VALUES
('P1','Vector Search at Scale','2026-01-01','2027-12-31','Active'),
('P2','Green HPC','2026-06-01','2028-05-31','Proposed'),
('P3','Legacy Archive Migration','2025-01-01','2026-06-30','Cancelled');

INSERT INTO Participates VALUES
(2,'P1','PI'),(3,'P1','Co-PI'),(8,'P1','Collaborator'),
(6,'P1','Collaborator'),
(3,'P2','PI'),(9,'P2','Collaborator'),
(2,'P3','PI'),(9,'P3','Collaborator');

INSERT INTO Budget VALUES
('B1',500000.00,120000.00,'2026-01-01','2027-12-31',2),
('B2',200000.00,0.00,'2026-06-01','2028-05-31',4);

INSERT INTO FundsPrj VALUES ('B1','P1'),('B2','P2'),('B1','P3');

INSERT INTO FundsLab VALUES ('B1',1),('B1',2),('B2',3);

INSERT INTO EquipmentModel VALUES
(1,'BX53','Olympus','Optical Microscope','vibration-free bench',FALSE),
(2,'Fluke 1524','Fluke','Thermometer','temperature-controlled room',TRUE),
(3,'Prusa XL','Prusa Research','3D Printer','ventilated room',TRUE),
(4,'Spectro X','Agilent','Spectrometer','vibration-free bench',FALSE);

INSERT INTO EquipmentUnit VALUES
('U1','2025-02-01',15000.00,'InService',FALSE,1,1),
('U2','2025-02-01',15500.00,'InService',FALSE,1,1),
('U3','2025-07-10',32000.00,'InService',FALSE,2,1),
('U4','2026-01-15',33500.00,'InService',FALSE,2,2),
('U5','2024-11-20',3500.00,'InService',TRUE,3,3),
('U6','2023-05-02',14000.00,'UnderMaintenance',FALSE,1,2),
('U7','2026-03-01',16000.00,'InService',FALSE,1,1);

INSERT INTO Certification VALUES
('C1','Laboratory Instrument Safety','UM6P Safety Office',24,'Level 2'),
('C2','Thermal Calibration Procedures','Fluke Academy',12,'Level 1');

INSERT INTO Requires VALUES (2,'C1'),(2,'C2'),(3,'C1');

INSERT INTO Holds VALUES
(2,'C1','2025-01-10','2027-01-10','A'),
(2,'C2','2026-02-01','2027-02-01',NULL),
(8,'C1','2025-06-15','2027-06-15','B'),
(6,'C2','2024-09-01','2025-09-01',NULL);

INSERT INTO Reservation VALUES
(1,'2026-10-20 09:00:00','2026-10-30 09:00:00','2026-11-02 18:00:00','Microscopy imaging session','Approved',8,'P1',3),
(2,'2026-10-22 10:00:00','2026-11-10 08:00:00','2026-11-12 18:00:00','Thermal benchmark run','Pending',2,'P1',NULL),
(3,'2026-10-23 11:00:00','2026-11-15 08:00:00','2026-11-16 18:00:00','Archive scan','Pending',9,'P3',NULL),
(4,'2026-09-01 08:30:00','2026-09-10 08:00:00','2026-09-14 18:00:00','Calibration experiments','Approved',2,'P1',3),
(5,'2026-09-05 14:00:00','2026-09-20 08:00:00','2026-09-21 18:00:00','Ad-hoc test','Rejected',8,'P1',3),
(6,'2026-08-01 09:00:00','2026-08-10 08:00:00','2026-08-12 18:00:00','Prototype print','Completed',6,'P1',NULL);

INSERT INTO Reserves VALUES
(1,'U1'),(1,'U5'),
(2,'U3'),
(3,'U2'),
(4,'U3'),(4,'U4'),
(5,'U2'),
(6,'U5');

INSERT INTO Maintenance VALUES
('U6','2026-10-01 09:00:00','2026-10-01 17:00:00','Corrective','Stage motor failure',1200.00,'FollowUpRequired',6),
('U1','2026-04-12 09:00:00','2026-04-12 12:00:00','Preventive','Lens cleaning',150.00,'Resolved',7);

INSERT INTO CalibrationRecord VALUES
('U3','2026-03-01','thermal sensors','Pass','2026-09-01',NULL),
('U3','2026-09-05','thermal sensors','Adjusted','2027-03-05','drift corrected'),
('U5','2026-06-15','axis alignment','Pass','2026-12-15',NULL);

INSERT INTO Consumable VALUES
(1,'Nitrile Gloves','box','Low',10.00),
(2,'Thermal Paste','tube','Low',5.00),
(3,'Reagent X','bottle','High',3.00);

INSERT INTO Supplier VALUES
(1,'LabSupply Maroc','contact@labsupply.ma','0522-111-222'),
(2,'SciChem SARL','sales@scichem.ma','0522-333-444');

INSERT INTO Supplies VALUES
(1,1,1,45.00),
(2,1,1,42.50),
(1,1,3,50.00),
(2,2,1,30.00),
(1,3,3,120.00);

INSERT INTO Stocks VALUES
(1,1,25.00,'2026-10-01',NULL,6,'2026-01-15'),
(2,1,8.00,'2026-09-20','dry cabinet',6,'2026-02-01'),
(3,1,30.00,'2026-10-05',NULL,7,'2026-03-01'),
(1,2,12.00,'2026-08-11','room temperature',7,'2026-04-01');

INSERT INTO Consumes VALUES
(1,1,1,4.00),
(1,1,2,2.00),
(4,1,2,1.00);

INSERT INTO Person VALUES
(11,'Zineb','El Fassi','zineb.elfassi@um6p.ma','UM6P','2026-10-01',NULL);

INSERT INTO Student VALUES (11,'BEng');

INSERT INTO EquipmentUnit VALUES
('U8','2026-10-20',15800.00,'InService',FALSE,1,2);

INSERT INTO Reservation
(resId, submissionTS, plannedStart, plannedEnd, purpose,
madeByPid, projectCode)
VALUES
(7,'2026-10-27 10:00:00','2026-12-01 09:00:00','2026-12-02 18:00:00',
'Course project runs',11,'P1');

INSERT INTO Reserves VALUES (7,'U8');

UPDATE Reservation
SET status = 'Approved', approverPid = 3
WHERE resId = 2;

UPDATE Stocks
SET quantityOnHand = quantityOnHand + 50, lastRestockDate =
'2026-10-27'
WHERE labId = 1 AND consId = 1;

INSERT INTO Consumes VALUES (4,3,1,2.00);

UPDATE Reservation
SET status = 'Cancelled'
WHERE status = 'Pending'
AND projectCode IN (SELECT code FROM ResearchProject
WHERE status = 'Cancelled');

DELETE FROM Supplies WHERE suppId = 2 AND consId = 2 AND labId =
1;

SELECT pid, firstName, lastName, email FROM Person ORDER BY
lastName, firstName;

SELECT DISTINCT discipline FROM Laboratory;

SELECT pid, firstName, lastName, email FROM Person WHERE email
LIKE '%@um6p.ma';

SELECT pid, firstName, lastName FROM Person WHERE endDate IS
NULL;

SELECT * FROM Reservation WHERE plannedStart BETWEEN '2026-11-01
00:00:00' AND '2026-11-30 23:59:59';

SELECT CONCAT(p.firstName,' ',p.lastName) AS participant,
r.title, pa.role
FROM Participates pa JOIN Person p ON p.pid = pa.pid JOIN
ResearchProject r ON r.code = pa.projectCode;

SELECT b.budgetLine, CONCAT(p.firstName,' ',p.lastName) AS
manager
FROM Budget b JOIN Person p ON p.pid = b.managerPid;

SELECT r.resId, CONCAT(p.firstName,' ',p.lastName) AS madeBy,
pr.title
FROM Reservation r JOIN Person p ON p.pid = r.madeByPid JOIN
ResearchProject pr ON pr.code = r.projectCode;

SELECT rs.resId, u.serialNo, m.commercialName, l.name AS labName
FROM Reserves rs JOIN EquipmentUnit u ON u.serialNo = rs.serialNo
JOIN EquipmentModel m ON m.modelId = u.modelId JOIN Laboratory l
ON l.labId = u.labId;

SELECT r.resId, CONCAT(p.firstName,' ',p.lastName) AS approver
FROM Reservation r JOIN Person p ON p.pid = r.approverPid WHERE
r.status = 'Approved';

SELECT l.name AS labName, c.name AS consumable,
s.quantityOnHand, CONCAT(p.firstName,' ',p.lastName) AS
monitor
FROM Stocks s JOIN Laboratory l ON l.labId = s.labId
JOIN Consumable c ON c.consId = s.consId JOIN Person p ON p.pid
= s.technicalPid;

SELECT labId, COUNT(*) AS nUnits FROM EquipmentUnit GROUP BY
labId;

SELECT consId, SUM(quantityUsed) AS totalUsed FROM Consumes
GROUP BY consId;

SELECT l.name, COUNT(*) AS nUnits
FROM EquipmentUnit u JOIN Laboratory l ON l.labId = u.labId
GROUP BY l.labId, l.name HAVING COUNT(*) > 3;

SELECT pr.title, SUM(b.amountGranted) AS totalGranted
FROM ResearchProject pr JOIN FundsPrj f ON f.projectCode =
pr.code JOIN Budget b ON b.budgetLine = f.budgetLine
GROUP BY pr.code, pr.title;

SELECT l.name, m.category, COUNT(*) AS nUnits,
AVG(u.purchaseCost) AS avgCost
FROM EquipmentUnit u JOIN Laboratory l ON l.labId = u.labId JOIN
EquipmentModel m ON m.modelId = u.modelId
GROUP BY l.labId, l.name, m.category;

SELECT s.suppId, sup.name, COUNT(DISTINCT s.consId) AS
nConsumables
FROM Supplies s JOIN Supplier sup ON sup.suppId = s.suppId
GROUP BY s.suppId, sup.name;

SELECT l.name AS labName, c.name AS consumable, MIN(s.unitPrice)
AS bestPrice
FROM Supplies s JOIN Laboratory l ON l.labId = s.labId JOIN
Consumable c ON c.consId = s.consId
GROUP BY s.labId, l.name, s.consId, c.name;

SELECT r.resId, CONCAT(p.firstName,' ',p.lastName) AS madeBy,
SUM(co.quantityUsed) AS totalUsed
FROM Consumes co JOIN Reservation r ON r.resId = co.resId JOIN
Person p ON p.pid = r.madeByPid
GROUP BY r.resId, p.firstName, p.lastName;

SELECT p.pid, p.firstName, p.lastName
FROM Person p JOIN Laboratory l ON l.supervisorPid = p.pid
INTERSECT
SELECT p.pid, p.firstName, p.lastName
FROM Person p JOIN Budget b ON b.managerPid = p.pid;

SELECT pid FROM Person
EXCEPT
SELECT madeByPid FROM Reservation;

SELECT u.serialNo FROM EquipmentUnit u
WHERE NOT EXISTS (SELECT 1 FROM Reserves rs WHERE rs.serialNo =
u.serialNo);

SELECT serialNo, purchaseCost FROM EquipmentUnit
WHERE purchaseCost >= ALL (SELECT purchaseCost FROM
EquipmentUnit);

SELECT m.modelId, m.commercialName, p.pid, CONCAT(p.firstName,'
',p.lastName) AS qualifiedPerson FROM EquipmentModel m JOIN Person p WHERE EXISTS (SELECT 1 FROM Requires rq WHERE rq.modelId = m.modelId) AND NOT EXISTS ( SELECT 1 FROM Requires rq WHERE rq.modelId = m.modelId AND NOT EXISTS (SELECT 1 FROM Holds h WHERE h.pid = p.pid AND h.certCode = rq.certCode));


-- Lab 7: Views

CREATE VIEW UpcomingApprovedReservationsByLab AS
SELECT u.labId, l.name AS labName, DATE(r.plannedStart) AS
reservationDate,
COUNT(DISTINCT r.resId) AS nApprovedReservations
FROM Reservation r JOIN Reserves rs ON rs.resId = r.resId
JOIN EquipmentUnit u ON u.serialNo = rs.serialNo
JOIN Laboratory l ON l.labId = u.labId
WHERE r.status = 'Approved'
AND r.plannedStart >= CURDATE()
AND r.plannedStart < DATE_ADD(CURDATE(), INTERVAL 14 DAY)
GROUP BY u.labId, l.name, DATE(r.plannedStart);

CREATE VIEW EquipmentInventoryByLab AS
SELECT l.labId, l.name AS labName, m.modelId, m.commercialName,
m.category,
COUNT(u.serialNo) AS totalUnits,
SUM(CASE WHEN u.status = 'InService' THEN 1 ELSE 0 END)
AS nInService,
SUM(CASE WHEN u.status = 'UnderMaintenance' THEN 1 ELSE 0
END) AS nUnderMaintenance
FROM EquipmentUnit u
JOIN Laboratory l ON l.labId = u.labId
JOIN EquipmentModel m ON m.modelId = u.modelId
GROUP BY l.labId, l.name, m.modelId, m.commercialName,
m.category;

CREATE VIEW PersonReservationSummary AS
SELECT p.pid, p.firstName, p.lastName,
COUNT(r.resId) AS totalReservations,
SUM(CASE WHEN r.status = 'Approved' THEN 1 ELSE 0 END)
AS nApproved,
SUM(CASE WHEN r.status = 'Pending' THEN 1 ELSE 0 END)
AS nPending,
SUM(CASE WHEN r.status = 'Cancelled' THEN 1 ELSE 0 END)
AS nCancelled
FROM Person p LEFT JOIN Reservation r ON r.madeByPid = p.pid
GROUP BY p.pid, p.firstName, p.lastName;

CREATE VIEW ProjectReservationSummary AS
SELECT pr.code, pr.title, pr.status,
COUNT(r.resId) AS totalReservations,
SUM(CASE WHEN r.status = 'Approved' THEN 1 ELSE 0 END) AS
nApproved,
MIN(CASE WHEN r.status = 'Approved' AND r.plannedStart >=
CURDATE()
THEN r.plannedStart END) AS nextApprovedStart
FROM ResearchProject pr LEFT JOIN Reservation r ON r.projectCode
= pr.code
GROUP BY pr.code, pr.title, pr.status;

CREATE VIEW LaboratoryStockSummary AS
SELECT s.labId, l.name AS labName, s.consId, c.name AS
consumableName,
c.unitOfMeasure, s.quantityOnHand, c.reorderThreshold,
s.technicalPid, s.monitoringSince,
CASE WHEN s.quantityOnHand <= c.reorderThreshold THEN
'LOW' ELSE 'OK' END AS stockLevel
FROM Stocks s JOIN Laboratory l ON l.labId = s.labId JOIN
Consumable c ON c.consId = s.consId;

-- Lab 7: CHECK constraints

ALTER TABLE Student
ADD CONSTRAINT chk_student_program
CHECK (program IN ('BSc','BEng','MSc','PhD'));

ALTER TABLE Employee
ADD CONSTRAINT chk_emp_position
CHECK (position IN ('dean','faculty','scientist','postdoc',
'secretary','accountant',
'technician','engineer','lab manager'));

ALTER TABLE ResearchProject
ADD CONSTRAINT chk_prj_status
CHECK (status IN
('Proposed','Active','Suspended','Completed','Cancelled'));

ALTER TABLE Participates
ADD CONSTRAINT chk_part_role
CHECK (role IN ('PI','Co-PI','Collaborator'));

ALTER TABLE EquipmentUnit
ADD CONSTRAINT chk_unit_status
CHECK (status IN
('InService','UnderMaintenance','OutOfService','Retired'));

ALTER TABLE Reservation
ADD CONSTRAINT chk_res_status
CHECK (status IN
('Pending','Approved','Rejected','Cancelled','Completed'));

ALTER TABLE Maintenance
ADD CONSTRAINT chk_maint_type
CHECK (type IN ('Preventive','Corrective'));

ALTER TABLE Maintenance
ADD CONSTRAINT chk_maint_outcome
CHECK (outcome IN ('Resolved','FollowUpRequired'));

ALTER TABLE CalibrationRecord
ADD CONSTRAINT chk_calib_result
CHECK (result IN ('Pass','Fail','Adjusted'));

ALTER TABLE Budget
ADD CONSTRAINT chk_budget_amounts
CHECK (amountGranted >= 0 AND amountDisbursed >= 0);

ALTER TABLE EquipmentUnit
ADD CONSTRAINT chk_unit_cost CHECK (purchaseCost >= 0);

ALTER TABLE Supplies
ADD CONSTRAINT chk_supplies_price CHECK (unitPrice >= 0);

ALTER TABLE Stocks
ADD CONSTRAINT chk_stocks_qty CHECK (quantityOnHand >= 0);

ALTER TABLE Consumes
ADD CONSTRAINT chk_consumes_qty CHECK (quantityUsed > 0);

ALTER TABLE Reservation
ADD CONSTRAINT chk_res_interval CHECK (plannedEnd >
plannedStart);

ALTER TABLE Maintenance
ADD CONSTRAINT chk_maint_interval CHECK (endTS >= startTS);

-- Lab 7: Triggers and stored routines
DELIMITER //
CREATE TRIGGER participates_bi BEFORE INSERT ON Participates
FOR EACH ROW
BEGIN
IF EXISTS (SELECT 1 FROM Administrative a WHERE a.pid =
NEW.pid) THEN
SIGNAL SQLSTATE '45000'
SET MESSAGE_TEXT = 'Administrative staff cannot participate (PR2)';
END IF;
IF NEW.role IN ('PI','Co-PI')
AND NOT EXISTS (SELECT 1 FROM Academic a WHERE a.pid =
NEW.pid) THEN
SIGNAL SQLSTATE '45000'
SET MESSAGE_TEXT = 'PI and Co-PI must be academic staff (PR3)';
END IF;
IF NEW.role IN ('PI','Co-PI')
AND EXISTS (SELECT 1 FROM Participates p
WHERE p.projectCode = NEW.projectCode
AND p.role = NEW.role) THEN
SIGNAL SQLSTATE '45000'
SET MESSAGE_TEXT = 'Project already has a participant with this role (PR3)';
END IF;
END//

CREATE TRIGGER participates_bu BEFORE UPDATE ON Participates
FOR EACH ROW
BEGIN
IF EXISTS (SELECT 1 FROM Administrative a WHERE a.pid =
NEW.pid) THEN
SIGNAL SQLSTATE '45000'
SET MESSAGE_TEXT = 'Administrative staff cannot participate (PR2)';
END IF;
IF NEW.role IN ('PI','Co-PI')
AND NOT EXISTS (SELECT 1 FROM Academic a WHERE a.pid =
NEW.pid) THEN
SIGNAL SQLSTATE '45000'
SET MESSAGE_TEXT = 'PI and Co-PI must be academic staff (PR3)';
END IF;
IF NEW.role IN ('PI','Co-PI')
AND EXISTS (SELECT 1 FROM Participates p
WHERE p.projectCode = NEW.projectCode
AND p.role = NEW.role
AND NOT (p.pid = OLD.pid
AND p.projectCode =
OLD.projectCode)) THEN
SIGNAL SQLSTATE '45000'
SET MESSAGE_TEXT = 'Project already has a participant with this role (PR3)';
END IF;
END//

CREATE TRIGGER reserves_overlap_bi BEFORE INSERT ON Reserves
FOR EACH ROW
BEGIN
DECLARE vStatus VARCHAR(20);
DECLARE vStart TIMESTAMP;
DECLARE vEnd TIMESTAMP;
SELECT status, plannedStart, plannedEnd INTO vStatus, vStart,
vEnd
FROM Reservation WHERE resId = NEW.resId;
IF vStatus = 'Approved' AND EXISTS (
SELECT 1
FROM Reserves rs JOIN Reservation r2 ON r2.resId =
rs.resId
WHERE rs.serialNo = NEW.serialNo
AND r2.resId <> NEW.resId
AND r2.status = 'Approved'
AND r2.plannedStart < vEnd
AND r2.plannedEnd > vStart) THEN
SIGNAL SQLSTATE '45000'
SET MESSAGE_TEXT = 'Unit already booked by an overlapping approved reservation';
END IF;
END//

CREATE TRIGGER reservation_overlap_bu BEFORE UPDATE ON
Reservation
FOR EACH ROW
BEGIN
IF NEW.status = 'Approved' AND EXISTS (
SELECT 1
FROM Reserves mine
JOIN Reserves other ON other.serialNo = mine.serialNo
JOIN Reservation r2 ON r2.resId = other.resId
WHERE mine.resId = NEW.resId
AND r2.resId <> NEW.resId
AND r2.status = 'Approved'
AND r2.plannedStart < NEW.plannedEnd
AND r2.plannedEnd > NEW.plannedStart) THEN
SIGNAL SQLSTATE '45000'
SET MESSAGE_TEXT = 'An included unit conflicts with an approved reservation';
END IF;
END//

CREATE TRIGGER reserves_cert_bi BEFORE INSERT ON Reserves
FOR EACH ROW
BEGIN
DECLARE vPid INT;
DECLARE vStart TIMESTAMP;
SELECT madeByPid, plannedStart INTO vPid, vStart
FROM Reservation WHERE resId = NEW.resId;
IF EXISTS (
SELECT 1
FROM Requires rq
JOIN EquipmentUnit u ON u.serialNo = NEW.serialNo
AND u.modelId = rq.modelId
WHERE NOT EXISTS (
SELECT 1 FROM Holds h
WHERE h.pid = vPid
AND h.certCode = rq.certCode
AND h.expirationDate >= DATE(vStart))) THEN
SIGNAL SQLSTATE '45000'
SET MESSAGE_TEXT = 'Maker lacks a valid certification required by this model';
END IF;
END//

CREATE TRIGGER consumes_bi BEFORE INSERT ON Consumes
FOR EACH ROW
BEGIN
DECLARE vQty DECIMAL(12,2);
IF NEW.quantityUsed <= 0 THEN
SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'quantityUsed must be positive';
END IF;
SELECT quantityOnHand INTO vQty
FROM Stocks WHERE labId = NEW.labId AND consId = NEW.consId;
IF vQty IS NULL THEN
SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'No such stock occurrence';
END IF;
IF NEW.quantityUsed > vQty THEN
SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Insufficient stock';
END IF;
END//

CREATE TRIGGER consumes_ai AFTER INSERT ON Consumes
FOR EACH ROW
BEGIN
UPDATE Stocks
SET quantityOnHand = quantityOnHand - NEW.quantityUsed
WHERE labId = NEW.labId AND consId = NEW.consId;
END//

CREATE TRIGGER maintenance_ai AFTER INSERT ON Maintenance
FOR EACH ROW
BEGIN
UPDATE EquipmentUnit
SET status = 'UnderMaintenance'
WHERE serialNo = NEW.serialNo;
END//

CREATE TRIGGER maintenance_au AFTER UPDATE ON Maintenance
FOR EACH ROW
BEGIN
IF NEW.outcome = 'Resolved' AND OLD.outcome <> 'Resolved' THEN
UPDATE EquipmentUnit
SET status = 'InService'
WHERE serialNo = NEW.serialNo;
END IF;
END//

CREATE TRIGGER student_disjoint_bi BEFORE INSERT ON Student
FOR EACH ROW
BEGIN
IF EXISTS (SELECT 1 FROM Employee e WHERE e.pid = NEW.pid) THEN
SIGNAL SQLSTATE '45000'
SET MESSAGE_TEXT = 'Person is already an employee (PE2)';
END IF;
END//

CREATE TRIGGER employee_disjoint_bi BEFORE INSERT ON Employee
FOR EACH ROW
BEGIN
IF EXISTS (SELECT 1 FROM Student s WHERE s.pid = NEW.pid) THEN
SIGNAL SQLSTATE '45000'
SET MESSAGE_TEXT = 'Person is already a student (PE2)';
END IF;
END//

CREATE TRIGGER faculty_dean_bi BEFORE INSERT ON Faculty
FOR EACH ROW
BEGIN
IF NOT EXISTS (SELECT 1 FROM Employee e
JOIN Employee d ON d.pid = e.supervisorPid
WHERE e.pid = NEW.pid AND d.position = 'dean')
THEN
SIGNAL SQLSTATE '45000'
SET MESSAGE_TEXT = 'Faculty must report to the dean (PE5)';
END IF;
END//

CREATE TRIGGER administrative_dean_bi BEFORE INSERT ON
Administrative
FOR EACH ROW
BEGIN
IF NOT EXISTS (SELECT 1 FROM Employee e
JOIN Employee d ON d.pid = e.supervisorPid
WHERE e.pid = NEW.pid AND d.position = 'dean')
THEN
SIGNAL SQLSTATE '45000'
SET MESSAGE_TEXT = 'Administrative staff must report to the dean (PE5)';
END IF;
END//

CREATE TRIGGER employee_dean_bu BEFORE UPDATE ON Employee
FOR EACH ROW
BEGIN
IF NEW.position <> 'dean'
AND (EXISTS (SELECT 1 FROM Faculty f WHERE f.pid = NEW.pid)
OR EXISTS (SELECT 1 FROM Administrative a WHERE a.pid
= NEW.pid))
AND NOT EXISTS (SELECT 1 FROM Employee d
WHERE d.pid = NEW.supervisorPid
AND d.position = 'dean') THEN
SIGNAL SQLSTATE '45000'
SET MESSAGE_TEXT = 'Faculty and administrative staff report to the dean (PE5)';
END IF;
END//

CREATE TRIGGER employee_dean_self_bi BEFORE INSERT ON Employee
FOR EACH ROW
BEGIN
IF NEW.position = 'dean' AND NEW.supervisorPid IS NOT NULL THEN
SIGNAL SQLSTATE '45000'
SET MESSAGE_TEXT = 'The dean reports to no one (PE5)';
END IF;
END//

CREATE TRIGGER employee_dean_self_bu BEFORE UPDATE ON Employee
FOR EACH ROW
BEGIN
IF NEW.position = 'dean' AND NEW.supervisorPid IS NOT NULL THEN
SIGNAL SQLSTATE '45000'
SET MESSAGE_TEXT = 'The dean reports to no one (PE5)';
END IF;
END//

CREATE FUNCTION availableUnits(mId INT) RETURNS INT
READS SQL DATA
BEGIN
DECLARE n INT;
SELECT COUNT(*) INTO n
FROM EquipmentUnit
WHERE modelId = mId AND status = 'InService';
RETURN n;
END//

CREATE PROCEDURE RestockLab(IN p_labId INT,
IN p_consId INT,
IN p_qty DECIMAL(12,2),
OUT p_newQty DECIMAL(12,2))
BEGIN
IF p_qty <= 0 THEN
SIGNAL SQLSTATE '45000'
SET MESSAGE_TEXT = 'Restock quantity must be positive';
END IF;
IF NOT EXISTS (SELECT 1 FROM Stocks
WHERE labId = p_labId AND consId = p_consId)
THEN
SIGNAL SQLSTATE '45000'
SET MESSAGE_TEXT = 'No such stock occurrence';
END IF;
UPDATE Stocks
SET quantityOnHand = quantityOnHand + p_qty,
lastRestockDate = CURDATE()
WHERE labId = p_labId AND consId = p_consId;
SELECT quantityOnHand INTO p_newQty
FROM Stocks
WHERE labId = p_labId AND consId = p_consId;
END//
DELIMITER ;
