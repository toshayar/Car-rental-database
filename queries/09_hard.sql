-- Q9: Branch rating by average duration of completed rentals, first half of 2026
\pset pager off

SELECT rank() OVER (ORDER BY avg(extract(epoch FROM r.returned_at - r.pickup_at) / 86400) DESC) AS place,
       b.name,
       count(*) AS completed_rentals,
       count(DISTINCT r.customer_id) AS customers,
       round(avg(extract(epoch FROM r.returned_at - r.pickup_at) / 86400), 2) AS avg_days
FROM branch AS b
JOIN rental AS r
  ON r.pickup_branch_id = b.branch_id
 AND r.returned_at >= timestamptz '2026-01-01 00:00:00+03'
 AND r.returned_at <  timestamptz '2026-07-01 00:00:00+03'
GROUP BY b.branch_id, b.name
HAVING count(DISTINCT r.customer_id) >= 2
ORDER BY place, b.name;
