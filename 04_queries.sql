USE AutoSalon;
GO

SELECT c.vin,
       b.brand_name + ' ' + m.model_name AS car,
       c.model_year,
       bt.body_type_name AS body,
       f.fuel_type_name AS fuel,
       t.transmission_name AS gearbox,
       cl.color_name AS color,
       c.price
FROM dbo.car c
JOIN dbo.model m         ON m.model_id = c.model_id
JOIN dbo.brand b         ON b.brand_id = m.brand_id
JOIN dbo.body_type bt    ON bt.body_type_id = m.body_type_id
JOIN dbo.fuel_type f     ON f.fuel_type_id = c.fuel_type_id
JOIN dbo.transmission t  ON t.transmission_id = c.transmission_id
JOIN dbo.color cl        ON cl.color_id = c.color_id
JOIN dbo.car_status s    ON s.status_id = c.status_id
JOIN dbo.showroom sh     ON sh.showroom_id = c.showroom_id
WHERE s.status_name = N'В наявності'
  AND sh.city = N'Київ'
ORDER BY c.price;
GO

SELECT s.contract_no,
       s.sale_date,
       b.brand_name + ' ' + m.model_name AS car,
       cu.last_name + ' ' + cu.first_name AS customer,
       e.last_name + ' ' + LEFT(e.first_name, 1) + '.' AS manager,
       sh.showroom_name AS showroom,
       s.discount_pct,
       s.sale_price
FROM dbo.sale s
JOIN dbo.car c       ON c.car_id = s.car_id
JOIN dbo.model m     ON m.model_id = c.model_id
JOIN dbo.brand b     ON b.brand_id = m.brand_id
JOIN dbo.customer cu ON cu.customer_id = s.customer_id
JOIN dbo.employee e  ON e.employee_id = s.employee_id
JOIN dbo.showroom sh ON sh.showroom_id = e.showroom_id
WHERE s.sale_date >= '2026-11-01' AND s.sale_date < '2026-12-01'
ORDER BY s.sale_date;
GO

SELECT b.brand_name + ' ' + m.model_name AS model,
       COUNT(DISTINCT c.car_id) AS cars_received,
       COUNT(DISTINCT s.sale_id) AS cars_sold,
       COUNT(DISTINCT CASE WHEN c.status_id IN (2, 3) THEN c.car_id END) AS in_stock,
       COUNT(DISTINCT td.test_drive_id) AS test_drives
FROM dbo.model m
JOIN dbo.brand b           ON b.brand_id = m.brand_id
LEFT JOIN dbo.car c        ON c.model_id = m.model_id
LEFT JOIN dbo.sale s       ON s.car_id = c.car_id
LEFT JOIN dbo.test_drive td ON td.car_id = c.car_id
GROUP BY b.brand_name, m.model_name
ORDER BY cars_sold DESC, model;
GO

SELECT cu.last_name + ' ' + cu.first_name AS customer,
       cu.phone,
       b.brand_name + ' ' + m.model_name AS tested_car,
       CAST(td.start_at AS DATE) AS test_date,
       td.rating
FROM dbo.test_drive td
JOIN dbo.customer cu ON cu.customer_id = td.customer_id
JOIN dbo.car c       ON c.car_id = td.car_id
JOIN dbo.model m     ON m.model_id = c.model_id
JOIN dbo.brand b     ON b.brand_id = m.brand_id
LEFT JOIN dbo.sale s ON s.customer_id = td.customer_id
                    AND s.sale_date >= CAST(td.start_at AS DATE)
WHERE td.start_at >= '2026-10-01' AND td.start_at < SYSDATETIME()
  AND s.sale_id IS NULL
ORDER BY td.start_at DESC;
GO

SELECT e.last_name + ' ' + e.first_name AS manager,
       sh.city,
       COUNT(*) AS sales,
       SUM(s.sale_price) AS revenue,
       CAST(AVG(s.sale_price) AS DECIMAL(12, 2)) AS avg_check,
       CAST(AVG(s.discount_pct) AS DECIMAL(4, 1)) AS avg_discount
FROM dbo.sale s
JOIN dbo.employee e  ON e.employee_id = s.employee_id
JOIN dbo.showroom sh ON sh.showroom_id = e.showroom_id
WHERE s.sale_date >= '2026-01-01'
GROUP BY e.last_name, e.first_name, sh.city
HAVING COUNT(*) >= 5
ORDER BY revenue DESC;
GO

DECLARE @vin CHAR(17) = (SELECT TOP (1) c.vin
                         FROM dbo.car c JOIN dbo.repair r ON r.car_id = c.car_id
                         GROUP BY c.car_id, c.vin
                         ORDER BY COUNT(*) DESC, c.car_id);
SELECT c.vin,
       CAST(r.accepted_at AS DATE) AS accepted,
       r.mileage_km,
       r.complaint,
       r.status,
       ISNULL(w.works_cost, 0) AS works_cost,
       ISNULL(p.parts_cost, 0) AS parts_cost,
       ISNULL(w.works_cost, 0) + ISNULL(p.parts_cost, 0) AS total
FROM dbo.repair r
JOIN dbo.car c ON c.car_id = r.car_id
LEFT JOIN (SELECT repair_id, SUM(price) AS works_cost
           FROM dbo.repair_work GROUP BY repair_id) w ON w.repair_id = r.repair_id
LEFT JOIN (SELECT repair_id, SUM(quantity * unit_price) AS parts_cost
           FROM dbo.repair_part GROUP BY repair_id) p ON p.repair_id = r.repair_id
WHERE c.vin = @vin
ORDER BY r.accepted_at;
GO

SELECT p.part_number,
       p.part_name,
       pc.category_name AS category,
       p.stock_qty,
       ISNULL(SUM(rp.quantity), 0) AS used_6m
FROM dbo.part p
JOIN dbo.part_category pc ON pc.category_id = p.category_id
LEFT JOIN dbo.repair_part rp ON rp.part_id = p.part_id
LEFT JOIN dbo.repair r ON r.repair_id = rp.repair_id
                      AND r.accepted_at >= DATEADD(MONTH, -6, SYSDATETIME())
WHERE p.stock_qty < 6
GROUP BY p.part_number, p.part_name, pc.category_name, p.stock_qty
ORDER BY p.stock_qty, used_6m DESC;
GO

SELECT po.preorder_id,
       cu.last_name + ' ' + cu.first_name AS customer,
       b.brand_name + ' ' + m.model_name AS model,
       ps.status_name AS status,
       po.expected_date,
       po.total_price,
       ISNULL(SUM(pay.amount), 0) AS paid,
       po.total_price - ISNULL(SUM(pay.amount), 0) AS to_pay,
       c.vin
FROM dbo.preorder po
JOIN dbo.customer cu        ON cu.customer_id = po.customer_id
JOIN dbo.model m            ON m.model_id = po.model_id
JOIN dbo.brand b            ON b.brand_id = m.brand_id
JOIN dbo.preorder_status ps ON ps.status_id = po.status_id
LEFT JOIN dbo.payment pay   ON pay.preorder_id = po.preorder_id
LEFT JOIN dbo.car c         ON c.car_id = po.car_id
WHERE po.status_id IN (1, 2, 3)
GROUP BY po.preorder_id, cu.last_name, cu.first_name, b.brand_name, m.model_name,
         ps.status_name, po.expected_date, po.total_price, c.vin
ORDER BY po.expected_date;
GO
