-- Q7: All cars and their rentals
\pset pager off

SELECT c.plate_number, m.brand, m.model_name, r.rental_id,
       to_char(r.pickup_at AT TIME ZONE 'Europe/Moscow', 'YYYY-MM-DD') AS pickup_date_msk,
       to_char(r.returned_at AT TIME ZONE 'Europe/Moscow', 'YYYY-MM-DD') AS returned_date_msk
FROM car AS c
JOIN car_model AS m ON m.car_model_id = c.car_model_id
LEFT JOIN rental AS r ON r.car_id = c.car_id
ORDER BY c.plate_number, r.pickup_at;
