USE rlms_perf;


-- Task 15: three attempts to create ReservationP

-- Attempt (a): keep PRIMARY KEY (resId) and the three foreign keys
-- Error: ERROR 1506 (HY000): Foreign keys are not yet supported in conjunction with partitioning
-- (The first run was interrupted by "ERROR 2013: Lost connection to MySQL
--  server during query"; the client reconnected and the statement returned
--  the error above.)
-- CREATE TABLE ReservationP (
--     resId        INT PRIMARY KEY,
--     submissionTS TIMESTAMP    NOT NULL,
--     plannedStart DATETIME     NOT NULL,
--     plannedEnd   TIMESTAMP    NOT NULL,
--     purpose      VARCHAR(255) NOT NULL,
--     status       VARCHAR(20)  NOT NULL DEFAULT 'Pending',
--     madeByPid    INT          NOT NULL,
--     projectCode  VARCHAR(50)  NOT NULL,
--     approverPid  INT,
--     FOREIGN KEY (madeByPid)   REFERENCES Person(pid),
--     FOREIGN KEY (projectCode) REFERENCES ResearchProject(code),
--     FOREIGN KEY (approverPid) REFERENCES Person(pid) ON DELETE SET NULL
-- )
-- PARTITION BY RANGE COLUMNS (plannedStart) (
--     PARTITION p2025q1 VALUES LESS THAN ('2025-04-01'),
--     PARTITION p2025q2 VALUES LESS THAN ('2025-07-01'),
--     PARTITION p2025q3 VALUES LESS THAN ('2025-10-01'),
--     PARTITION p2025q4 VALUES LESS THAN ('2026-01-01'),
--     PARTITION p2026q1 VALUES LESS THAN ('2026-04-01'),
--     PARTITION p2026q2 VALUES LESS THAN ('2026-07-01'),
--     PARTITION p2026q3 VALUES LESS THAN ('2026-10-01'),
--     PARTITION p2026q4 VALUES LESS THAN ('2027-01-01'),
--     PARTITION pmax    VALUES LESS THAN (MAXVALUE)
-- );

-- Attempt (b): primary key fixed to (resId, plannedStart), foreign keys kept
-- Error: ERROR 1506 (HY000): Foreign keys are not yet supported in conjunction with partitioning
-- CREATE TABLE ReservationP (
--     resId        INT          NOT NULL,
--     submissionTS TIMESTAMP    NOT NULL,
--     plannedStart DATETIME     NOT NULL,
--     plannedEnd   TIMESTAMP    NOT NULL,
--     purpose      VARCHAR(255) NOT NULL,
--     status       VARCHAR(20)  NOT NULL DEFAULT 'Pending',
--     madeByPid    INT          NOT NULL,
--     projectCode  VARCHAR(50)  NOT NULL,
--     approverPid  INT,
--     PRIMARY KEY (resId, plannedStart),
--     FOREIGN KEY (madeByPid)   REFERENCES Person(pid),
--     FOREIGN KEY (projectCode) REFERENCES ResearchProject(code),
--     FOREIGN KEY (approverPid) REFERENCES Person(pid) ON DELETE SET NULL
-- )
-- PARTITION BY RANGE COLUMNS (plannedStart) (
--     PARTITION p2025q1 VALUES LESS THAN ('2025-04-01'),
--     PARTITION p2025q2 VALUES LESS THAN ('2025-07-01'),
--     PARTITION p2025q3 VALUES LESS THAN ('2025-10-01'),
--     PARTITION p2025q4 VALUES LESS THAN ('2026-01-01'),
--     PARTITION p2026q1 VALUES LESS THAN ('2026-04-01'),
--     PARTITION p2026q2 VALUES LESS THAN ('2026-07-01'),
--     PARTITION p2026q3 VALUES LESS THAN ('2026-10-01'),
--     PARTITION p2026q4 VALUES LESS THAN ('2027-01-01'),
--     PARTITION pmax    VALUES LESS THAN (MAXVALUE)
-- );

-- Attempt (c): the working version (no foreign keys), 0.20 sec
CREATE TABLE ReservationP (
    resId        INT          NOT NULL,
    submissionTS TIMESTAMP    NOT NULL,
    plannedStart DATETIME     NOT NULL,
    plannedEnd   TIMESTAMP    NOT NULL,
    purpose      VARCHAR(255) NOT NULL,
    status       VARCHAR(20)  NOT NULL DEFAULT 'Pending',
    madeByPid    INT          NOT NULL,
    projectCode  VARCHAR(50)  NOT NULL,
    approverPid  INT,
    PRIMARY KEY (resId, plannedStart)
)
PARTITION BY RANGE COLUMNS (plannedStart) (
    PARTITION p2025q1 VALUES LESS THAN ('2025-04-01'),
    PARTITION p2025q2 VALUES LESS THAN ('2025-07-01'),
    PARTITION p2025q3 VALUES LESS THAN ('2025-10-01'),
    PARTITION p2025q4 VALUES LESS THAN ('2026-01-01'),
    PARTITION p2026q1 VALUES LESS THAN ('2026-04-01'),
    PARTITION p2026q2 VALUES LESS THAN ('2026-07-01'),
    PARTITION p2026q3 VALUES LESS THAN ('2026-10-01'),
    PARTITION p2026q4 VALUES LESS THAN ('2027-01-01'),
    PARTITION pmax    VALUES LESS THAN (MAXVALUE)
);

-- Task 15: fill ReservationP (1,200,000 rows, 33.46 sec)
INSERT INTO ReservationP SELECT * FROM Reservation;

-- Task 16: partition pruning
-- Pruning works: partitions = p2026q3 only
EXPLAIN SELECT COUNT(*) FROM ReservationP
WHERE plannedStart >= '2026-07-01' AND plannedStart < '2026-10-01';

-- Timing on the partitioned table (151420 rows counted, 0.10 sec)
SELECT COUNT(*) FROM ReservationP
WHERE plannedStart >= '2026-07-01' AND plannedStart < '2026-10-01';

-- Same range on the unpartitioned table, ix_cover disabled (1.60 sec)
SELECT COUNT(*) FROM Reservation IGNORE INDEX (ix_cover)
WHERE plannedStart >= '2026-07-01' AND plannedStart < '2026-10-01';

-- Function on the partitioning column: no pruning, all 9 partitions accessed
EXPLAIN SELECT COUNT(*) FROM ReservationP
WHERE MONTH(plannedStart) = 9;

-- Task 17: partition row counts (estimates), then refresh statistics

SELECT PARTITION_NAME, TABLE_ROWS
FROM information_schema.PARTITIONS
WHERE TABLE_SCHEMA = 'rlms_perf'
  AND TABLE_NAME = 'reservationp'
ORDER BY PARTITION_ORDINAL_POSITION;

ANALYZE TABLE ReservationP;

-- Task 18: archival of 2025-Q1

-- (a) DELETE, then restore
SELECT COUNT(*) FROM ReservationP WHERE plannedStart < '2025-04-01';   -- 148001

DELETE FROM ReservationP WHERE plannedStart < '2025-04-01';            -- 1.57 sec

INSERT INTO ReservationP                                               -- 5.65 sec
SELECT * FROM Reservation WHERE plannedStart < '2025-04-01';

-- (b) DROP PARTITION (0.08 sec)
ALTER TABLE ReservationP DROP PARTITION p2025q1;
