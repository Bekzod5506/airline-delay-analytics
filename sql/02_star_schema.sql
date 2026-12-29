USE AirlineDelays;
GO

CREATE TABLE dbo.dim_airline (
    airline_key   INT IDENTITY(1,1) PRIMARY KEY,
    airline_code  VARCHAR(5),
    airline_name  NVARCHAR(100)
);

INSERT INTO dbo.dim_airline (airline_code, airline_name)
SELECT iata_code, airline FROM stg.airlines;


CREATE TABLE dbo.dim_airport (
    airport_key   INT IDENTITY(1,1) PRIMARY KEY,
    airport_code  CHAR(3),
    airport_name  NVARCHAR(150),
    city          NVARCHAR(100),
    state         VARCHAR(5),
    latitude      DECIMAL(9,5),
    longitude     DECIMAL(9,5)
);

INSERT INTO dbo.dim_airport (airport_code, airport_name, city, state, latitude, longitude)
SELECT iata_code, airport, city, state, latitude, longitude FROM stg.airports;


CREATE TABLE dbo.dim_date (
    flight_date   DATE PRIMARY KEY,
    month_number  TINYINT,
    month_name    VARCHAR(10),
    day_number    TINYINT,
    weekday_number TINYINT,
    weekday_name  VARCHAR(10)
);
WITH days AS (
    SELECT CAST('2015-01-01' AS DATE) AS d
    UNION ALL
    SELECT DATEADD(DAY, 1, d) FROM days WHERE d < '2015-12-31'
)
INSERT INTO dbo.dim_date
SELECT d, MONTH(d), DATENAME(MONTH, d), DAY(d),
       DATEDIFF(DAY, '19000101', d) % 7 + 1,
       DATENAME(WEEKDAY, d)
FROM days
OPTION (MAXRECURSION 366);


SELECT
    f.flight_date, al.airline_key,
    o.airport_key AS origin_key,
    d.airport_key AS destination_key,
    f.flight_number, f.tail_number, f.dep_hour, f.distance, f.status, f.cancellation_reason,
    f.departure_delay, f.arrival_delay, f.taxi_out, f.air_time,
    f.air_system_delay, f.security_delay, f.airline_delay,
    f.late_aircraft_delay, f.weather_delay
INTO dbo.fact_flights
FROM stg.flights f
LEFT JOIN dbo.dim_airline al ON al.airline_code = f.airline
LEFT JOIN dbo.dim_airport o  ON o.airport_code  = f.origin_airport
LEFT JOIN dbo.dim_airport d  ON d.airport_code  = f.destination_airport;

CREATE CLUSTERED COLUMNSTORE INDEX cci_fact_flights ON dbo.fact_flights;

SELECT
    COUNT(*) AS total_flights,
    SUM(CASE WHEN airline_key IS NULL THEN 1 ELSE 0 END) AS no_airline,
    SUM(CASE WHEN origin_key IS NULL OR destination_key IS NULL THEN 1 ELSE 0 END) AS no_airport
FROM dbo.fact_flights;

SELECT COUNT(*) AS days FROM dbo.dim_date;
SELECT TOP 7 * FROM dbo.dim_date ORDER BY flight_date;