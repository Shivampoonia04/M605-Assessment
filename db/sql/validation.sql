-- ReelDock validation / verification scripts
USE reeldock;

-- 1) Record counts (expect >= 100 after seed)
SELECT 'members' t, COUNT(*) n FROM members
UNION ALL SELECT 'kits', COUNT(*) FROM kits
UNION ALL SELECT 'loans', COUNT(*) FROM loans
UNION ALL SELECT 'productions', COUNT(*) FROM productions
UNION ALL SELECT 'reviews', COUNT(*) FROM reviews;

-- 2) Primary key uniqueness (should return 0 duplicates)
SELECT campus_id, COUNT(*) c FROM members GROUP BY campus_id HAVING c > 1;
SELECT tag, COUNT(*) c FROM kits GROUP BY tag HAVING c > 1;

-- 3) Foreign key check – orphan loans (should be empty)
SELECT l.id
FROM loans l
LEFT JOIN members m ON m.id = l.member_id
WHERE m.id IS NULL;

SELECT l.id
FROM loans l
LEFT JOIN kits k ON k.id = l.kit_id
WHERE k.id IS NULL;

-- 4) Invalid data rejection examples (each should ERROR)
-- Duplicate campus_id
-- INSERT INTO members (campus_id, display_name, mail, programme, cohort)
-- VALUES ('GH1061529', 'Dup', 'dup@test.edu', 'MSc', '2026.3');

-- Negative day rate (CHECK)
-- INSERT INTO kits (tag, label, kind, serial, bay, day_rate_cents, status)
-- VALUES ('BAD-1', 'Broken rate', 'CAMERA', 'SN-BAD', 'Bay', -5, 'READY');

-- Invalid stars
-- INSERT INTO reviews (production_id, member_id, stars, body)
-- VALUES (1, 1, 9, 'Too many stars');

-- Invalid foreign key
-- INSERT INTO loans (member_id, kit_id, taken_at, due_at, locker_pin, status)
-- VALUES (999999, 1, NOW(), DATE_ADD(NOW(), INTERVAL 1 DAY), '000111', 'OPEN');

-- due_at before taken_at
-- INSERT INTO loans (member_id, kit_id, taken_at, due_at, locker_pin, status)
-- VALUES (1, 1, NOW(), DATE_SUB(NOW(), INTERVAL 1 DAY), '000222', 'OPEN');

-- 5) Trigger verification helper
SELECT * FROM loan_audit ORDER BY id DESC LIMIT 10;

-- 6) Index presence
SHOW INDEX FROM loans;
SHOW INDEX FROM kits;
