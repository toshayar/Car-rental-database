-- Q1: Expensive SUV and premium models
\pset pager off

SELECT brand, model_name, car_class, seat_count, daily_rate
FROM car_model
WHERE car_class IN ('suv', 'premium')
  AND daily_rate >= 4500
ORDER BY daily_rate DESC, brand, model_name;
