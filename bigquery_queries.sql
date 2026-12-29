-- BigQuery SQL exercise and hotel warehouse checks.
-- Reconstructed from the original query screenshots captured on 27 December 2026.
-- Where the editor was scrolled, the missing visible-query context is completed
-- using the displayed result columns and the same January 2018 date filter.
-- Run one statement at a time in BigQuery Studio (GoogleSQL).
-- No API keys, passwords or service account credentials are included.

-- Hotel warehouse read-back (screenshot 082).
SELECT *
FROM `bda-akmal.sales_dw.booking_transactions`
LIMIT 5;

-- Query 1: Inspect the NYC yellow taxi table schema (screenshot 112).
SELECT column_name, data_type
FROM `bigquery-public-data.new_york_taxi_trips.INFORMATION_SCHEMA.COLUMNS`
WHERE table_name = 'tlc_yellow_trips_2018'
ORDER BY ordinal_position;

-- Query 2: Count January trips (screenshot 113).
SELECT COUNT(*) AS total_trips
FROM `bigquery-public-data.new_york_taxi_trips.tlc_yellow_trips_2018`
WHERE DATE(pickup_datetime) BETWEEN '2018-01-01' AND '2018-01-31';

-- Query 3: Trips per day (screenshot 114).
SELECT DATE(pickup_datetime) AS trip_date,
       COUNT(*) AS total_trips
FROM `bigquery-public-data.new_york_taxi_trips.tlc_yellow_trips_2018`
WHERE DATE(pickup_datetime) BETWEEN '2018-01-01' AND '2018-01-31'
GROUP BY trip_date
ORDER BY trip_date;

-- Query 4: Average distance, fare and total payment (screenshot 115).
SELECT ROUND(AVG(trip_distance), 2) AS average_distance,
       ROUND(AVG(fare_amount), 2) AS average_fare,
       ROUND(AVG(total_amount), 2) AS average_total_amount
FROM `bigquery-public-data.new_york_taxi_trips.tlc_yellow_trips_2018`
WHERE DATE(pickup_datetime) BETWEEN '2018-01-01' AND '2018-01-31';

-- Query 5: Payment method analysis (screenshot 116).
SELECT payment_type,
       COUNT(*) AS trips,
       ROUND(AVG(total_amount), 2) AS average_payment
FROM `bigquery-public-data.new_york_taxi_trips.tlc_yellow_trips_2018`
WHERE DATE(pickup_datetime) BETWEEN '2018-01-01' AND '2018-01-31'
GROUP BY payment_type
ORDER BY trips DESC;

-- Query 6: Ten busiest pickup locations (screenshot 117).
SELECT pickup_location_id,
       COUNT(*) AS trips
FROM `bigquery-public-data.new_york_taxi_trips.tlc_yellow_trips_2018`
WHERE DATE(pickup_datetime) BETWEEN '2018-01-01' AND '2018-01-31'
GROUP BY pickup_location_id
ORDER BY trips DESC
LIMIT 10;

-- Query 7: Ten busiest pickup and dropoff pairs (screenshot 118).
SELECT pickup_location_id,
       dropoff_location_id,
       COUNT(*) AS trips,
       ROUND(AVG(fare_amount), 2) AS average_fare
FROM `bigquery-public-data.new_york_taxi_trips.tlc_yellow_trips_2018`
WHERE DATE(pickup_datetime) BETWEEN '2018-01-01' AND '2018-01-31'
GROUP BY pickup_location_id, dropoff_location_id
ORDER BY trips DESC
LIMIT 10;

-- Additional passenger-count analysis (screenshot 119).
SELECT passenger_count,
       COUNT(*) AS trips,
       ROUND(AVG(fare_amount), 2) AS average_fare
FROM `bigquery-public-data.new_york_taxi_trips.tlc_yellow_trips_2018`
WHERE DATE(pickup_datetime) BETWEEN '2018-01-01' AND '2018-01-31'
GROUP BY passenger_count
ORDER BY passenger_count;

-- Daily ranks and cumulative trips (screenshot 120).
WITH daily AS (
  SELECT DATE(pickup_datetime) AS trip_date,
         COUNT(*) AS trips
  FROM `bigquery-public-data.new_york_taxi_trips.tlc_yellow_trips_2018`
  WHERE DATE(pickup_datetime) BETWEEN '2018-01-01' AND '2018-01-31'
  GROUP BY trip_date
)
SELECT *,
       RANK() OVER (ORDER BY trips DESC) AS trip_rank,
       SUM(trips) OVER (ORDER BY trip_date) AS cumulative_trips
FROM daily
ORDER BY trip_date;

-- Previous day's average fare (screenshot 121).
WITH daily AS (
  SELECT DATE(pickup_datetime) AS trip_date,
         ROUND(AVG(fare_amount), 2) AS average_fare
  FROM `bigquery-public-data.new_york_taxi_trips.tlc_yellow_trips_2018`
  WHERE DATE(pickup_datetime) BETWEEN '2018-01-01' AND '2018-01-31'
  GROUP BY trip_date
)
SELECT *,
       LAG(average_fare) OVER (ORDER BY trip_date) AS previous_day_fare
FROM daily
ORDER BY trip_date;

-- Data quality check on taxi trips (screenshot 122).
SELECT COUNTIF(trip_distance <= 0) AS zero_or_negative_distance,
       COUNTIF(fare_amount < 0) AS negative_fare,
       COUNTIF(trip_distance > 100) AS unusually_long_trips,
       COUNTIF(dropoff_datetime <= pickup_datetime) AS invalid_trip_duration
FROM `bigquery-public-data.new_york_taxi_trips.tlc_yellow_trips_2018`
WHERE DATE(pickup_datetime) BETWEEN '2018-01-01' AND '2018-01-31';

-- Hotel-specific question: compare hotel types (screenshot 123).
SELECT h.hotel,
       COUNT(*) AS total_bookings,
       SUM(t.is_canceled) AS cancellations,
       ROUND(AVG(t.adr), 2) AS average_adr,
       ROUND(AVG(t.is_canceled) * 100, 2) AS cancellation_rate
FROM `bda-akmal.sales_dw.booking_transactions` AS t
JOIN `bda-akmal.sales_dw.hotel_dim` AS h
  ON t.hotel_id = h.hotel_id
GROUP BY h.hotel
ORDER BY total_bookings DESC;
