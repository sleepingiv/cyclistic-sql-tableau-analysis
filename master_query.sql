-- 1. Use a CTE (Common Table Expression) to combine all 12 months of data into one massive table
WITH combined_trips AS (
  SELECT * FROM `titanium-gamma-500116-f3.trip_data.trips_2025_03`
  UNION ALL
  SELECT * FROM `titanium-gamma-500116-f3.trip_data.trips_2025_04`
  UNION ALL
  SELECT * FROM `titanium-gamma-500116-f3.trip_data.trips_2025_05`
  UNION ALL
  SELECT * FROM `titanium-gamma-500116-f3.trip_data.trips_2025_06`
  UNION ALL
  SELECT * FROM `titanium-gamma-500116-f3.trip_data.trips_2025_07`
  UNION ALL
  SELECT * FROM `titanium-gamma-500116-f3.trip_data.trips_2025_08`
  UNION ALL
  SELECT * FROM `titanium-gamma-500116-f3.trip_data.trips_2025_09`
  UNION ALL
  SELECT * FROM `titanium-gamma-500116-f3.trip_data.trips_2025_10`
  UNION ALL
  SELECT * FROM `titanium-gamma-500116-f3.trip_data.trips_2025_11`
  UNION ALL
  SELECT * FROM `titanium-gamma-500116-f3.trip_data.trips_2025_12`
  UNION ALL
  SELECT * FROM `titanium-gamma-500116-f3.trip_data.trips_2026_02`
  UNION ALL
  SELECT * FROM `titanium-gamma-500116-f3.trip_data.trips_2026_03`
)

-- 2. Select the columns we need, create our new columns, and clean the data
SELECT 
  ride_id,
  rideable_type,
  member_casual,
  started_at,
  ended_at,
  start_station_name,
  start_lat,
  start_lng,
  end_lat,
  end_lng,
  
  -- Calculate ride length in minutes
  TIMESTAMP_DIFF(ended_at, started_at, MINUTE) AS ride_length_mins,
  
  -- Extract the day of the week (e.g., 'Monday', 'Tuesday')
  FORMAT_TIMESTAMP('%A', started_at) AS day_of_week,
  
  -- Extract the month name for seasonality analysis
  FORMAT_TIMESTAMP('%B', started_at) AS month

FROM combined_trips

WHERE 
  -- CLEANING: Remove rows with missing crucial data
  start_station_name IS NOT NULL
  AND end_station_name IS NOT NULL
  
  -- CLEANING: Remove false starts (under 1 minute) and stolen/unreturned bikes (over 24 hours / 1440 mins)
  AND TIMESTAMP_DIFF(ended_at, started_at, MINUTE) > 1
  AND TIMESTAMP_DIFF(ended_at, started_at, MINUTE) < 1440