-- ReelDock analytical queries (run after app seed / data load)
USE reeldock;

-- Q1: Which kit categories have the highest borrowing demand?
SELECT k.kind AS category, COUNT(*) AS loan_count
FROM loans l
JOIN kits k ON k.id = l.kit_id
GROUP BY k.kind
ORDER BY loan_count DESC;

-- Q2: Which equipment items are borrowed most frequently?
SELECT k.tag, k.label, k.kind, COUNT(*) AS times_borrowed
FROM loans l
JOIN kits k ON k.id = l.kit_id
GROUP BY k.id, k.tag, k.label, k.kind
ORDER BY times_borrowed DESC
LIMIT 10;

-- Q3: Average duration of equipment loans (hours)
SELECT ROUND(AVG(TIMESTAMPDIFF(HOUR, taken_at, COALESCE(returned_at, due_at))), 2) AS avg_loan_hours
FROM loans;

-- Q4: Which members have overdue / late equipment?
SELECT m.campus_id, m.display_name, k.tag, l.due_at, l.status
FROM loans l
JOIN members m ON m.id = l.member_id
JOIN kits k ON k.id = l.kit_id
WHERE l.status = 'LATE'
   OR (l.status = 'OPEN' AND l.due_at < NOW())
ORDER BY l.due_at;

-- Q5: Which productions use the most linked kit activity (by owner loans)?
SELECT p.slug, p.title, m.display_name AS owner, COUNT(l.id) AS owner_loan_count
FROM productions p
JOIN members m ON m.id = p.owner_id
LEFT JOIN loans l ON l.member_id = p.owner_id
GROUP BY p.id, p.slug, p.title, m.display_name
ORDER BY owner_loan_count DESC
LIMIT 10;

-- Q6: Highest review ratings by production
SELECT p.title, ROUND(AVG(r.stars), 2) AS avg_stars, COUNT(*) AS review_count
FROM reviews r
JOIN productions p ON p.id = r.production_id
GROUP BY p.id, p.title
HAVING COUNT(*) >= 2
ORDER BY avg_stars DESC, review_count DESC
LIMIT 10;

-- Q7: Borrowing trend by day
SELECT DATE(taken_at) AS loan_day, COUNT(*) AS loans_started
FROM loans
GROUP BY DATE(taken_at)
ORDER BY loan_day;

-- Record counts (brief requirement evidence)
SELECT 'members' AS table_name, COUNT(*) AS n FROM members
UNION ALL SELECT 'kits', COUNT(*) FROM kits
UNION ALL SELECT 'loans', COUNT(*) FROM loans
UNION ALL SELECT 'productions', COUNT(*) FROM productions
UNION ALL SELECT 'reviews', COUNT(*) FROM reviews;
