USE AutoSalon;
GO

SELECT t.name AS table_name, t.temporal_type_desc, h.name AS history_table
FROM sys.tables t
LEFT JOIN sys.tables h ON h.object_id = t.history_table_id
WHERE t.temporal_type = 2
ORDER BY t.name;
GO

UPDATE dbo.car SET price = 1805000 WHERE car_id = 17;
WAITFOR DELAY '00:00:01';
UPDATE dbo.car SET showroom_id = 2 WHERE car_id = 17;

SELECT c.vin, c.price, sh.city,
       CONVERT(CHAR(19), c.valid_from, 120) AS valid_from,
       CONVERT(CHAR(19), c.valid_to, 120) AS valid_to
FROM dbo.car FOR SYSTEM_TIME ALL AS c
JOIN dbo.showroom sh ON sh.showroom_id = c.showroom_id
WHERE c.car_id = 17
ORDER BY c.valid_from;
GO

UPDATE dbo.employee SET salary = 26000 WHERE employee_id = 11;
WAITFOR DELAY '00:00:01';
UPDATE dbo.employee SET showroom_id = 3 WHERE employee_id = 11;

SELECT e.last_name, e.first_name, p.position_name, sh.city, e.salary,
       CONVERT(CHAR(19), e.valid_from, 120) AS valid_from,
       CONVERT(CHAR(19), e.valid_to, 120) AS valid_to
FROM dbo.employee FOR SYSTEM_TIME ALL AS e
JOIN dbo.position p  ON p.position_id = e.position_id
JOIN dbo.showroom sh ON sh.showroom_id = e.showroom_id
WHERE e.employee_id = 11
ORDER BY e.valid_from;
GO

DECLARE @before DATETIME2 = SYSUTCDATETIME();
WAITFOR DELAY '00:00:01';

UPDATE dbo.repair SET status = N'У роботі' WHERE repair_id = 274;
INSERT INTO dbo.repair_part (repair_id, part_id, quantity, unit_price)
VALUES (274, 27, 2, 4900);
UPDATE dbo.part SET stock_qty = stock_qty - 2 WHERE part_id = 27;

SELECT N'на початок ремонту' AS moment, part_number, part_name, stock_qty
FROM dbo.part FOR SYSTEM_TIME AS OF @before
WHERE part_id = 27
UNION ALL
SELECT N'поточний стан', part_number, part_name, stock_qty
FROM dbo.part
WHERE part_id = 27;
GO
