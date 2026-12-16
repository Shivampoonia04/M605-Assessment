-- ReelDock triggers
USE reeldock;

DELIMITER $$

-- When a loan is inserted as OPEN, mark the kit OUT
DROP TRIGGER IF EXISTS trg_loan_after_insert$$
CREATE TRIGGER trg_loan_after_insert
AFTER INSERT ON loans
FOR EACH ROW
BEGIN
    IF NEW.status = 'OPEN' THEN
        UPDATE kits SET status = 'OUT' WHERE id = NEW.kit_id;
    END IF;
    INSERT INTO loan_audit (loan_id, old_status, new_status, changed_at)
    VALUES (NEW.id, NULL, NEW.status, NOW());
END$$

-- When a loan status changes, update kit + write audit row
DROP TRIGGER IF EXISTS trg_loan_after_update$$
CREATE TRIGGER trg_loan_after_update
AFTER UPDATE ON loans
FOR EACH ROW
BEGIN
    IF OLD.status <> NEW.status THEN
        INSERT INTO loan_audit (loan_id, old_status, new_status, changed_at)
        VALUES (NEW.id, OLD.status, NEW.status, NOW());

        IF NEW.status IN ('RETURNED', 'LATE') AND NEW.returned_at IS NOT NULL THEN
            UPDATE kits SET status = 'READY' WHERE id = NEW.kit_id;
        ELSEIF NEW.status = 'OPEN' THEN
            UPDATE kits SET status = 'OUT' WHERE id = NEW.kit_id;
        END IF;
    END IF;
END$$

DELIMITER ;

-- How to verify:
-- 1) INSERT an OPEN loan -> kits.status becomes OUT and loan_audit gets a row
-- 2) UPDATE loan to RETURNED with returned_at -> kits.status becomes READY
-- 3) SELECT * FROM loan_audit ORDER BY id DESC LIMIT 5;
