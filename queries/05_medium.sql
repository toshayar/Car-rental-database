-- Q5: Customers and their rentals
\pset pager off

SELECT c.customer_id, c.last_name, c.first_name,
       count(r.rental_id) AS rentals_count,
       to_char(max(r.pickup_at) AT TIME ZONE 'Europe/Moscow', 'YYYY-MM-DD') AS last_pickup_msk
FROM customer AS c
LEFT JOIN rental AS r ON r.customer_id = c.customer_id
GROUP BY c.customer_id, c.last_name, c.first_name
ORDER BY rentals_count DESC, c.last_name, c.first_name, c.customer_id;
