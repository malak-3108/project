USE rlms_perf;

-- Task 19: how tables are stored on disk

-- innodb_file_per_table = ON
SHOW VARIABLES LIKE 'innodb_file_per_table';

-- Data files of the database: one .ibd file per table, and one per
-- partition of ReservationP (reservationp#p#p2025q2.ibd ... pmax.ibd)
SELECT FILE_NAME
FROM information_schema.FILES
WHERE FILE_NAME LIKE '%rlms_perf%';

-- Tablespace sizes (compare rlms_perf/reservation with the Part 1 baseline)
SELECT NAME, ROUND(FILE_SIZE/1048576) AS sizeMB
FROM information_schema.INNODB_TABLESPACES
WHERE NAME LIKE 'rlms_perf/%'
ORDER BY FILE_SIZE DESC;


-- Task 20: general tablespace for archived data
CREATE TABLESPACE rlms_arch
    ADD DATAFILE 'rlms_arch.ibd' ENGINE = InnoDB;

CREATE TABLE ReservationArchive2025Q1 (
    resId        INT PRIMARY KEY,
    plannedStart DATETIME    NOT NULL,
    plannedEnd   TIMESTAMP   NOT NULL,
    status       VARCHAR(20) NOT NULL,
    madeByPid    INT         NOT NULL
) TABLESPACE rlms_arch;

-- 148001 rows archived, 5.35 sec
INSERT INTO ReservationArchive2025Q1
SELECT resId, plannedStart, plannedEnd, status, madeByPid
FROM Reservation WHERE plannedStart < '2025-04-01';

-- Result: rlms_arch | General
SELECT NAME, SPACE_TYPE
FROM information_schema.INNODB_TABLESPACES
WHERE NAME = 'rlms_arch';

-- Moving the partitioned table into the general tablespace fails
-- Error: ERROR 1478 (HY000): InnoDB : A partitioned table is not allowed in a shared tablespace.
-- ALTER TABLE ReservationP TABLESPACE rlms_arch;
