-- ReelDock transactions (ACID demo)
USE reeldock;

-- -------------------------------------------------
-- Example A: successful checkout (COMMIT)
-- Member takes a READY kit; loan OPEN; kit becomes OUT via trigger
-- -------------------------------------------------
START TRANSACTION;

-- pick first READY kit and first member (adjust ids after seed if needed)
SET @kit_id := (SELECT id FROM kits WHERE status = 'READY' ORDER BY id LIMIT 1);
SET @member_id := (SELECT id FROM members ORDER BY id LIMIT 1);

INSERT INTO loans (member_id, kit_id, taken_at, due_at, locker_pin, status, note)
VALUES (
    @member_id,
    @kit_id,
    NOW(),
    DATE_ADD(NOW(), INTERVAL 24 HOUR),
    '654321',
    'OPEN',
    'Transaction COMMIT demo'
);

COMMIT;

SELECT 'AFTER COMMIT' AS step, id, status FROM kits WHERE id = @kit_id;
SELECT * FROM loans ORDER BY id DESC LIMIT 1;

-- -------------------------------------------------
-- Example B: rollback (nothing kept)
-- -------------------------------------------------
START TRANSACTION;

SET @kit2 := (SELECT id FROM kits WHERE status = 'READY' ORDER BY id LIMIT 1);

INSERT INTO loans (member_id, kit_id, taken_at, due_at, locker_pin, status, note)
VALUES (
    @member_id,
    @kit2,
    NOW(),
    DATE_ADD(NOW(), INTERVAL 12 HOUR),
    '111222',
    'OPEN',
    'This row should disappear after ROLLBACK'
);

-- intentional undo
ROLLBACK;

-- confirm the rollback loan is not present
SELECT COUNT(*) AS rollback_loan_count
FROM loans
WHERE note = 'This row should disappear after ROLLBACK';

-- -------------------------------------------------
-- ACID notes (for report):
-- Atomicity  – COMMIT / ROLLBACK keep all-or-nothing
-- Consistency – FK + CHECK still apply inside the transaction
-- Isolation   – other sessions see changes after COMMIT
-- Durability  – committed rows survive restart
