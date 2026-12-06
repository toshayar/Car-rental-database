-- Q10: Most demanded option in the Pulkovo Airport branch (ties included)
\pset pager off

WITH option_demand AS (
    SELECT e.extra_option_id, e.name, count(*) AS rentals_count
    FROM branch AS b
    JOIN rental AS r ON r.pickup_branch_id = b.branch_id
    JOIN rental_option AS ro ON ro.rental_id = r.rental_id
    JOIN extra_option AS e ON e.extra_option_id = ro.extra_option_id
    -- branch_id 2 is Pulkovo Airport in db/seed.sql
    WHERE b.branch_id = 2
    GROUP BY e.extra_option_id, e.name
)
SELECT od.name, od.rentals_count
FROM option_demand AS od
LEFT JOIN option_demand AS better ON better.rentals_count > od.rentals_count
WHERE better.extra_option_id IS NULL
ORDER BY od.name;
