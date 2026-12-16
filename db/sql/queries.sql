-- ReelDock day-to-day SQL queries
USE reeldock;

-- Ready kits in a bay
SELECT tag, label, kind, day_rate_cents
FROM kits
WHERE status = 'READY' AND bay = 'Colour Bay'
ORDER BY kind, tag;

-- Open loans for one campus id
SELECT l.id, k.tag, l.taken_at, l.due_at, l.locker_pin, l.status
FROM loans l
JOIN members m ON m.id = l.member_id
JOIN kits k ON k.id = l.kit_id
WHERE m.campus_id = 'GH1061529' AND l.status = 'OPEN';

-- Return a loan (application also does this)
-- UPDATE loans
-- SET status = 'RETURNED', returned_at = NOW()
-- WHERE id = ? AND status = 'OPEN';

-- Performance compare: loans by kit without forcing index hint
EXPLAIN SELECT * FROM loans WHERE kit_id = 1 AND status = 'OPEN';

-- Same pattern after index exists (idx_loans_kit_status)
EXPLAIN SELECT k.kind, COUNT(*) 
FROM loans l
JOIN kits k ON k.id = l.kit_id
WHERE l.status = 'OPEN'
GROUP BY k.kind;
