-- Q4: Late returns
\pset pager off

SELECT rental_id, car_id,
       to_char(planned_return_at AT TIME ZONE 'Europe/Moscow', 'YYYY-MM-DD HH24:MI') AS planned_return_msk,
       to_char(returned_at AT TIME ZONE 'Europe/Moscow', 'YYYY-MM-DD HH24:MI') AS returned_msk,
       round(extract(epoch FROM returned_at - planned_return_at) / 3600, 1) AS late_hours
FROM rental
WHERE returned_at > planned_return_at
ORDER BY late_hours DESC, rental_id;
