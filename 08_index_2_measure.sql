USE AutoSalon;
GO

SET SHOWPLAN_TEXT ON;
GO
SELECT customer_id, last_name, first_name, middle_name, phone, city
FROM dbo.customer
WHERE last_name = N'Гнатюк' AND first_name = N'Оксана';
GO
SELECT customer_id, last_name, first_name, middle_name, phone, city
FROM dbo.customer
WHERE last_name LIKE N'Стеф%'
ORDER BY last_name, first_name;
GO
SET SHOWPLAN_TEXT OFF;
GO

DBCC FREEPROCCACHE WITH NO_INFOMSGS;
GO
PRINT N'=== Запит 1: пошук клієнта за прізвищем та ім''ям ===';
SET STATISTICS IO ON;
SET STATISTICS TIME ON;
SELECT customer_id, last_name, first_name, middle_name, phone, city
FROM dbo.customer
WHERE last_name = N'Гнатюк' AND first_name = N'Оксана';
SET STATISTICS TIME OFF;
SET STATISTICS IO OFF;
GO
PRINT N'=== Запит 2: пошук клієнтів за початком прізвища ===';
SET STATISTICS IO ON;
SET STATISTICS TIME ON;
SELECT customer_id, last_name, first_name, middle_name, phone, city
FROM dbo.customer
WHERE last_name LIKE N'Стеф%'
ORDER BY last_name, first_name;
SET STATISTICS TIME OFF;
SET STATISTICS IO OFF;
GO
SET NOCOUNT ON;
DECLARE @t0 DATETIME2(7), @i INT, @id INT, @ln NVARCHAR(50), @fn NVARCHAR(50),
        @mn NVARCHAR(50), @ph VARCHAR(13), @ct NVARCHAR(40);
SET @i = 0; SET @t0 = SYSDATETIME();
WHILE @i < 1000
BEGIN
    SELECT @id = customer_id, @ln = last_name, @fn = first_name,
           @mn = middle_name, @ph = phone, @ct = city
    FROM dbo.customer
    WHERE last_name = N'Гнатюк' AND first_name = N'Оксана';
    SET @i += 1;
END;
PRINT CONCAT(N'Запит 1, середній час виконання: ',
             FORMAT(DATEDIFF(MICROSECOND, @t0, SYSDATETIME()) / 1000000.0, 'N3'), N' мс');
SET @i = 0; SET @t0 = SYSDATETIME();
WHILE @i < 1000
BEGIN
    SELECT @id = customer_id, @ln = last_name, @fn = first_name,
           @mn = middle_name, @ph = phone, @ct = city
    FROM dbo.customer
    WHERE last_name LIKE N'Стеф%';
    SET @i += 1;
END;
PRINT CONCAT(N'Запит 2, середній час виконання: ',
             FORMAT(DATEDIFF(MICROSECOND, @t0, SYSDATETIME()) / 1000000.0, 'N3'), N' мс');
GO
