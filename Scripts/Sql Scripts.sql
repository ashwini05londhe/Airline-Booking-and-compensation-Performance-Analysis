-- creation of database
create database project; 
-- renaming improper table names to proper table names
rename table `air-travel-insights-v5-csv-airlines` to airlines;
rename table `air-travel-insights-v5-csv-baggage` to baggage;
rename table `air-travel-insights-v5-csv-bookings` to bookings;
rename table `air-travel-insights-v5-csv-frequent_flyer_programs` to ffp;
rename table `air-travel-insights-v5-csv-passengers` to passengers;
rename table `air-travel-insights-v5-csv-flights` to flights;

SELECT 'airlines' AS table_name, COUNT(*) AS records
FROM airlines
UNION ALL
SELECT 'flights', COUNT(*) FROM flights
UNION ALL
SELECT 'passengers', COUNT(*) FROM passengers
UNION ALL
SELECT 'bookings', COUNT(*) FROM bookings
UNION ALL
SELECT 'baggage', COUNT(*) FROM baggage
UNION ALL
SELECT 'frequent_flyer_programs', COUNT(*)
FROM ffp;


# fixing column importing issues by temporarily changing the datatype to text
select count(id),count(full_name),count(email),count(frequent_flyer_program_id),
count(phone_number),count(date_of_birth) from `air-travel-insights-v5-csv-passengers`;
desc `air-travel-insights-v5-csv-passengers`;

SELECT
    COUNT(*) AS total_records,
    MIN(id) AS first_id,
    MAX(id) AS last_id,
    COUNT(DISTINCT id) AS unique_ids
FROM `air-travel-insights-v5-csv-passengers`;

SELECT
    COUNT(*) AS total_passengers,
    SUM(frequent_flyer_program_id IS NULL) AS null_program_ids
FROM `air-travel-insights-v5-csv-passengers`;

SELECT id
FROM `air-travel-insights-v5-csv-passengers`
ORDER BY id;

SELECT
    COUNT(*) AS total_records,
    SUM(
        frequent_flyer_program_id IS NULL
        OR TRIM(frequent_flyer_program_id) = ''
    ) AS missing_program_ids
FROM passengers;

#checking for unique values
SELECT
    COUNT(*) AS total_rows,
    COUNT(DISTINCT id) AS unique_ids,
    COUNT(*) - COUNT(DISTINCT id) AS duplicate_count
FROM bookings; #500

SELECT
    COUNT(*) AS total_rows,
    COUNT(DISTINCT id) AS unique_ids,
    COUNT(*) - COUNT(DISTINCT id) AS duplicate_count
FROM airlines; #20

SELECT
    COUNT(*) AS total_rows,
    COUNT(DISTINCT id) AS unique_ids,
    COUNT(*) - COUNT(DISTINCT id) AS duplicate_count
FROM baggage; #600

SELECT
    COUNT(*) AS total_rows,
    COUNT(DISTINCT id) AS unique_ids,
    COUNT(*) - COUNT(DISTINCT id) AS duplicate_count
FROM ffp; #15

SELECT
    COUNT(*) AS total_rows,
    COUNT(DISTINCT id) AS unique_ids,
    COUNT(*) - COUNT(DISTINCT id) AS duplicate_count
FROM flights;#300

SELECT
    COUNT(*) AS total_rows,
    COUNT(DISTINCT id) AS unique_ids,
    COUNT(*) - COUNT(DISTINCT id) AS duplicate_count
FROM passengers; #400
#chechking missing value
SELECT
    SUM(id IS NULL) AS missing_ids,
    SUM(program_name IS NULL) AS missing_program_name,
    SUM(airline_id IS NULL) AS missing_airline_id,
    SUM(expiration_date IS NULL) AS missing_exp_date,
	SUM(points_balance IS NULL) AS missing_balance_points
FROM ffp; #00000

SELECT
    SUM(id IS NULL) AS missing_ids,
    SUM(name IS NULL) AS missing_name,
    SUM(iata_code IS NULL) AS missing_iata_code,
    SUM(country IS NULL) AS missing_country
FROM airlines; #0000

SELECT
    SUM(id IS NULL) AS missing_ids,
    SUM(name IS NULL) AS missing_names,
    SUM(iata_code IS NULL) AS missing_iata_codes,
    SUM(country IS NULL) AS missing_country
FROM baggage; #0000

SELECT
    SUM(id IS NULL) AS missing_ids,
	SUM(passenger_id IS NULL) AS missing_passenger_id,
    SUM(flight_id IS NULL) AS missing_flight_id,
    SUM(payment_method IS NULL) AS missing_passengers,
    SUM(booking_date IS NULL) AS missing_dates,
	SUM(total_price IS NULL) AS missing_prices
FROM bookings; #0000

SELECT
    SUM(id IS NULL) AS missing_ids,
	SUM(flight_number IS NULL) AS missing_flight_number,
    SUM(departure_airport IS NULL) AS missing_departure_airport,
    SUM(arrival_airport IS NULL) AS missing_arrival_airport,
    SUM(aircraft_model IS NULL) AS missing_aircraft_model,
	SUM(airline_id IS NULL) AS missing_airline_id
FROM flights;#00000

SELECT
    SUM(id IS NULL) AS missing_id,
	SUM(full_name IS NULL) AS missing_full_name,
    SUM(email IS NULL) AS missing_email,
    SUM(frequent_flyer_program_id IS NULL) AS missing_frequent_flyer_program_id,
    SUM(phone_number IS NULL) AS missing_phone_number,
	SUM(date_of_birth IS NULL) AS missing_date_of_birth
FROM passengers;#00000


##checking for invalid relationships
SELECT b.id, b.flight_id
FROM bookings b
LEFT JOIN flights f
    ON b.flight_id = f.id
WHERE f.id IS NULL;

# checking for routes where arrival route is same as departure route
SELECT
    id,
    flight_number,
    departure_airport,
    arrival_airport
FROM flights
WHERE departure_airport = arrival_airport;


#checking for duplicate baggage tracking number
SELECT
    tracking_number,
    COUNT(*) AS occurrences
FROM baggage
GROUP BY tracking_number
HAVING COUNT(*) > 1;
#two such numbers are # tracking_number, occurrences BG-17356,BG-29552 both with  2 occurences

#checking  max&min  prices
SELECT
    MIN(total_price) AS minimum_price,
    MAX(total_price) AS maximum_price,
    AVG(total_price) AS average_price,
    SUM(total_price) AS total_booking_value
FROM bookings; ## minimum_price, maximum_price, average_price, total_booking_value
				## 50, 1482.97, 508.09598, 254047.99


# WHAT IS THE TOTAL VALUE OF BOOKINGS 
SELECT
    COUNT(*) AS total_bookings, #500
    ROUND(SUM(total_price), 2) AS booking_value, #254047.99
    ROUND(AVG(total_price), 2) AS avg_booking_value #508.1
FROM bookings;

# WHICH AIRLINES CONTRIBUTE MORE BOOKING VALUE
SELECT
    a.id AS airline_id,
    a.name AS airline_name,
    COUNT(b.id) AS total_bookings,
    ROUND(SUM(b.total_price), 2) AS booking_value,
    ROUND(AVG(b.total_price), 2) AS avg_booking_value
FROM bookings b
JOIN flights f
    ON b.flight_id = f.id
JOIN airlines a
    ON f.airline_id = a.id
GROUP BY a.id, a.name
ORDER BY booking_value DESC;
/*
# airline_id, airline_name, total_bookings, booking_value, avg_booking_value
'13', 'Southwest', '46', '23942.53', '520.49'
'4', 'Lufthansa Turkish', '36', '17919.34', '497.76'
'11', 'Hawaiian', '30', '17808.66', '593.62'
'16', 'Delta United Hawaiian', '34', '17631.37', '518.57'
'12', 'Southwest KLM Allegiant', '30', '15714.03', '523.8'
'17', 'Iberia', '23', '15574.48', '677.15'
'5', 'JetBlue Alaska Turkish', '31', '14894.73', '480.48'
'19', 'Frontier', '23', '14474.79', '629.34'
'18', 'Delta Emirates JetBlue', '28', '13011.35', '464.69'
'15', 'American', '25', '12841.34', '513.65'
'2', 'Lufthansa Allegiant', '26', '12014.27', '462.09'
'3', 'British', '22', '11583.59', '526.53'
'20', 'Singapore', '20', '10794.22', '539.71'
'6', 'Singapore Turkish', '26', '10668.61', '410.33'
'14', 'British', '19', '9072.46', '477.5'
'7', 'Emirates Southwest', '21', '8563.01', '407.76'
'10', 'AirFrance Frontier Southwest', '17', '7523.42', '442.55'
'9', 'United Allegiant', '12', '7231.5', '602.62'
'1', 'AirFrance', '15', '7053.61', '470.24'
'8', 'AirFrance Turkish', '16', '5730.68', '358.17'

*/

##origin–destination routes generate the most booking value
SELECT
    f.departure_airport,
    f.arrival_airport,
    COUNT(b.id) AS total_bookings,
    ROUND(SUM(b.total_price), 2) AS booking_value,
    ROUND(AVG(b.total_price), 2) AS avg_booking_value
FROM bookings b
JOIN flights f
    ON b.flight_id = f.id
WHERE f.departure_airport <> f.arrival_airport
GROUP BY
    f.departure_airport,
    f.arrival_airport
ORDER BY booking_value DESC;
/*
# departure_airport, arrival_airport, total_bookings, booking_value, avg_booking_value
'LAX', 'JFK', '54', '25603.4', '474.14'
'JFK', 'LAX', '35', '18486.5', '528.19'
'JFK', 'ORD', '37', '17027.1', '460.19'
'DFW', 'JFK', '29', '15062.21', '519.39'
'JFK', 'DFW', '24', '14106.04', '587.75'
'ATL', 'JFK', '24', '12999.51', '541.65'
'ORD', 'LAX', '19', '12678.73', '667.3'
'ORD', 'JFK', '34', '12291.99', '361.53'
'LAX', 'DFW', '12', '9103.37', '758.61'
'LAX', 'ATL', '11', '8672.63', '788.42'
'LAX', 'ORD', '17', '8469.11', '498.18'
'ORD', 'DFW', '14', '7004.99', '500.36'
'DFW', 'LAX', '14', '5898.06', '421.29'
'ATL', 'LAX', '12', '5656.23', '471.35'
'DFW', 'ORD', '12', '5214.45', '434.54'
'ATL', 'ORD', '8', '4688.07', '586.01'
'DFW', 'ATL', '7', '4229.6', '604.23'
'ATL', 'DFW', '11', '3991.83', '362.89'
'ORD', 'ATL', '4', '2600.81', '650.2'
'JFK', 'ATL', '2', '1358.96', '679.48'

*/

