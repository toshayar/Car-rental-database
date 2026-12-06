-- Q8: Most popular branches (ties included)
\pset pager off

WITH branch_pickups AS (
    SELECT b.branch_id, b.name, count(r.rental_id) AS pickups
    FROM branch AS b
    LEFT JOIN rental AS r ON r.pickup_branch_id = b.branch_id
    GROUP BY b.branch_id, b.name
)
SELECT bp.name, bp.pickups
FROM branch_pickups AS bp
LEFT JOIN branch_pickups AS better ON better.pickups > bp.pickups
WHERE better.branch_id IS NULL
ORDER BY bp.name;
