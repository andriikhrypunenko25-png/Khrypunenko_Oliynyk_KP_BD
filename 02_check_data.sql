USE AutoSalon;
GO

SELECT t.name AS table_name,
       IIF(t.name IN ('car', 'customer', 'employee', 'part', 'sale', 'test_drive',
                      'repair', 'repair_work', 'repair_part', 'preorder', 'payment'),
           N'основна', N'довідник') AS kind,
       (SELECT COUNT(*) FROM sys.columns c WHERE c.object_id = t.object_id) AS column_count,
       (SELECT k.name FROM sys.key_constraints k
        WHERE k.parent_object_id = t.object_id AND k.type = 'PK') AS primary_key,
       (SELECT COUNT(*) FROM sys.foreign_keys f
        WHERE f.parent_object_id = t.object_id) AS foreign_keys,
       (SELECT COUNT(*) FROM sys.key_constraints k
        WHERE k.parent_object_id = t.object_id AND k.type = 'UQ') AS unique_keys
FROM sys.tables t
WHERE t.temporal_type <> 1
ORDER BY kind DESC, t.name;
GO

SELECT t.name AS table_name, SUM(p.rows) AS row_count
FROM sys.tables t
JOIN sys.partitions p ON p.object_id = t.object_id AND p.index_id IN (0, 1)
WHERE t.name IN ('car', 'customer', 'employee', 'part', 'sale', 'test_drive',
                 'repair', 'repair_work', 'repair_part', 'preorder', 'payment')
GROUP BY t.name
ORDER BY row_count DESC;
GO

SELECT m.model_id, b.brand_name, m.model_name, bt.body_type_name, co.country_name
FROM dbo.model m
JOIN dbo.brand b      ON b.brand_id = m.brand_id
JOIN dbo.body_type bt ON bt.body_type_id = m.body_type_id
JOIN dbo.country co   ON co.country_id = b.country_id
ORDER BY b.brand_name, m.model_name;
GO

SELECT TOP (10) car_id, vin, model_id, model_year, color_id, power_hp,
       mileage_km, price, status_id, showroom_id, arrival_date
FROM dbo.car
ORDER BY car_id DESC;
GO
