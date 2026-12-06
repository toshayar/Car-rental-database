-- Q2: Unfinished rentals and overdue flag at query time
\pset pager off

SELECT rental_id, car_id,
       to_char(pickup_at AT TIME ZONE 'Europe/Moscow', 'YYYY-MM-DD HH24:MI') AS pickup_msk,
       to_char(planned_return_at AT TIME ZONE 'Europe/Moscow', 'YYYY-MM-DD HH24:MI') AS planned_return_msk,
       planned_return_at < current_timestamp AS is_overdue
FROM rental
WHERE returned_at IS NULL
ORDER BY pickup_at, rental_id;
