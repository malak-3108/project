USE rlms_perf;

-- Task 8: first instinct, index the equality column (build time 9.24 s)
CREATE INDEX ix_status ON Reservation (status);

-- Task 9: ix_status rejected (not selective, W2 got slower), dropped
DROP INDEX ix_status ON Reservation;

-- Task 10: candidate order 1, equality column first (build time 11.54 s)
CREATE INDEX comp_idx1 ON Reservation (status, plannedStart);

-- Task 10: candidate 1 measured, dropped before testing candidate 2
DROP INDEX comp_idx1 ON Reservation;

-- Task 10: candidate order 2, range column first (build time 9.70 s)
CREATE INDEX comp_idx2 ON Reservation (plannedStart, status);

-- Task 10: candidate 2 measured, dropped (order 1 wins)
DROP INDEX comp_idx2 ON Reservation;

-- Task 11: covering index extending the winning order (build time 12.43 s)
-- Kept for the rest of the lab.
CREATE INDEX ix_cover
    ON Reservation (status, plannedStart, plannedEnd);
