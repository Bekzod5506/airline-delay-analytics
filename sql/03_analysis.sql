USE AirlineDelays;
GO

--Page1

SELECT
    COUNT(*) AS flights,
    CAST(AVG(CASE status WHEN 'Late' THEN 100.0 WHEN 'On time' THEN 0 END) AS DECIMAL(5,2)) AS late_pct,
    CAST(AVG(CASE status WHEN 'Cancelled' THEN 100.0 ELSE 0 END) AS DECIMAL(5,2)) AS cancelled_pct,
    CAST(AVG(arrival_delay * 1.0) AS DECIMAL(6,2)) AS avg_delay_min
FROM dbo.fact_flights;

--Page2

SELECT
    al.airline_name,
    COUNT(*) AS flights,
    CAST(AVG(CASE f.status WHEN 'Late' THEN 100.0 WHEN 'On time' THEN 0 END) AS DECIMAL(5,2)) AS late_pct,
    CAST(AVG(f.arrival_delay * 1.0) AS DECIMAL(6,2)) AS avg_delay_min
FROM dbo.fact_flights f
JOIN dbo.dim_airline al ON al.airline_key = f.airline_key
GROUP BY al.airline_name
ORDER BY late_pct;

--Page3

SELECT
    c.cause,
    SUM(c.minutes) AS total_minutes,
    CAST(100.0 * SUM(c.minutes) / SUM(SUM(c.minutes)) OVER () AS DECIMAL(5,2)) AS share_pct
FROM dbo.fact_flights f
CROSS APPLY (VALUES
    ('Late aircraft', f.late_aircraft_delay),
    ('Airline',       f.airline_delay),
    ('Air system',    f.air_system_delay),
    ('Weather',       f.weather_delay),
    ('Security',      f.security_delay)
) c(cause, minutes)
WHERE f.status = 'Late'
GROUP BY c.cause
ORDER BY total_minutes DESC;

--Page4

SELECT
    f.dep_hour,
    COUNT(*) AS flights,
    CAST(AVG(CASE f.status WHEN 'Late' THEN 100.0 WHEN 'On time' THEN 0 END) AS DECIMAL(5,2)) AS late_pct
FROM dbo.fact_flights f
GROUP BY f.dep_hour
ORDER BY f.dep_hour;

--Page5

SELECT TOP 10
    a.airport_code, a.city,
    COUNT(*) AS departures,
    CAST(AVG(CASE f.status WHEN 'Late' THEN 100.0 WHEN 'On time' THEN 0 END) AS DECIMAL(5,2)) AS late_pct
FROM dbo.fact_flights f
JOIN dbo.dim_airport a ON a.airport_key = f.origin_key
GROUP BY a.airport_code, a.city
HAVING COUNT(*) >= 50000
ORDER BY late_pct DESC;

--The month query

SELECT
    dd.month_number, dd.month_name,
    COUNT(*) AS flights,
    CAST(AVG(CASE f.status WHEN 'Late' THEN 100.0 WHEN 'On time' THEN 0 END) AS DECIMAL(5,2)) AS late_pct
FROM dbo.fact_flights f
JOIN dbo.dim_date dd ON dd.flight_date = f.flight_date
GROUP BY dd.month_number, dd.month_name
ORDER BY dd.month_number;


