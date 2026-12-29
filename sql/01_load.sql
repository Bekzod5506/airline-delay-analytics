CREATE DATABASE AirlineDelays;
GO
USE AirlineDelays;
GO
CREATE SCHEMA stg;
GO

CREATE TABLE stg.flights (
    airline              VARCHAR(5),
    flight_number        INT,
    tail_number          VARCHAR(10),
    origin_airport       CHAR(3),
    destination_airport  CHAR(3),
    scheduled_departure  SMALLINT,
    departure_delay      SMALLINT,
    taxi_out             SMALLINT,
    air_time             SMALLINT,
    distance             SMALLINT,
    arrival_delay        SMALLINT,
    diverted             BIT,
    cancelled            BIT,
    cancellation_reason  VARCHAR(20),
    air_system_delay     SMALLINT,
    security_delay       SMALLINT,
    airline_delay        SMALLINT,
    late_aircraft_delay  SMALLINT,
    weather_delay        SMALLINT,
    flight_date          DATE,
    dep_hour             TINYINT,
    status               VARCHAR(10)
);

CREATE TABLE stg.airlines (
    iata_code  VARCHAR(5),
    airline    NVARCHAR(100)
);

CREATE TABLE stg.airports (
    iata_code  CHAR(3),
    airport    NVARCHAR(150),
    city       NVARCHAR(100),
    state      VARCHAR(5),
    country    VARCHAR(10),
    latitude   DECIMAL(9,5),
    longitude  DECIMAL(9,5)
);

BULK INSERT stg.flights
FROM 'C:\Data_analytics\Projects\Airline_Delay_Analytics\data\cleaned\flights_clean.csv'
WITH (FORMAT = 'CSV', FIRSTROW = 2, ROWTERMINATOR = '\n', CODEPAGE = '65001', TABLOCK);

BULK INSERT stg.airlines
FROM 'C:\Data_analytics\Projects\Airline_Delay_Analytics\data\cleaned\airlines_clean.csv'
WITH (FORMAT = 'CSV', FIRSTROW = 2, ROWTERMINATOR = '\n', CODEPAGE = '65001', TABLOCK);

BULK INSERT stg.airports
FROM 'C:\Data_analytics\Projects\Airline_Delay_Analytics\data\cleaned\airports_clean.csv'
WITH (FORMAT = 'CSV', FIRSTROW = 2, ROWTERMINATOR = '\n', CODEPAGE = '65001', TABLOCK);



SELECT COUNT(*) AS airlines FROM stg.airlines;
SELECT COUNT(*) AS airports FROM stg.airports;

SELECT status, COUNT(*) AS flights
FROM stg.flights
GROUP BY status
ORDER BY flights DESC;