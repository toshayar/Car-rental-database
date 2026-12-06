-- Q6: Pickups per branch, including zero
\pset pager off

SELECT b.branch_id, b.name, b.city, count(r.rental_id) AS pickups
FROM branch AS b
LEFT JOIN rental AS r ON r.pickup_branch_id = b.branch_id
GROUP BY b.branch_id, b.name, b.city
ORDER BY pickups DESC, b.name;
