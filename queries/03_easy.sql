-- Q3: Newest cars
\pset pager off

SELECT car_id, plate_number, production_year, color, home_branch_id
FROM car
WHERE production_year >= 2024
ORDER BY production_year DESC, plate_number;
