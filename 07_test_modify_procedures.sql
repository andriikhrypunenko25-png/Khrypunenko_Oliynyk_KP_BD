USE AutoSalon;
GO

DECLARE @id INT;
EXEC dbo.set_car @car_id = @id OUTPUT, @vin = 'TMBJR7NX5TY012345', @model_id = 8,
     @model_year = 2026, @color_id = 3, @fuel_type_id = 2, @transmission_id = 3,
     @drive_type_id = 3, @engine_volume = 2.0, @power_hp = 193, @price = 1860000,
     @showroom_id = 1, @status_id = 1, @arrival_date = '2026-12-20';
EXEC dbo.set_car @car_id = @id, @price = 1840000, @status_id = 2;
SELECT car_id, vin, model_id, model_year, price, status_id, showroom_id, arrival_date
FROM dbo.car
WHERE car_id = @id;
GO

DECLARE @id INT;
EXEC dbo.set_customer @customer_id = @id OUTPUT, @last_name = N'Шкрібляк',
     @first_name = N'Віталій', @middle_name = N'Іванович', @phone = '+380671118090',
     @email = N'v.shkribliak@ukr.net', @city = N'Ірпінь';
EXEC dbo.set_customer @customer_id = @id, @city = N'Київ';
SELECT customer_id, last_name, first_name, middle_name, phone, email, city
FROM dbo.customer
WHERE customer_id = @id;
GO

EXEC dbo.set_customer @last_name = N'Гнатюк', @first_name = N'Ірина',
     @phone = '+380671118090';
GO

DECLARE @sale_id INT;
EXEC dbo.add_sale @car_id = 178, @customer_id = 81, @employee_id = 19,
     @method_id = 4, @sale_id = @sale_id OUTPUT;
SELECT s.contract_no, s.sale_date, s.sale_price, cs.status_name AS car_status,
       ps.status_name AS preorder_status,
       (SELECT SUM(amount) FROM dbo.payment
        WHERE sale_id = s.sale_id OR preorder_id = po.preorder_id) AS paid_total
FROM dbo.sale s
JOIN dbo.car c              ON c.car_id = s.car_id
JOIN dbo.car_status cs      ON cs.status_id = c.status_id
JOIN dbo.preorder po        ON po.car_id = s.car_id
JOIN dbo.preorder_status ps ON ps.status_id = po.status_id
WHERE s.sale_id = @sale_id;
GO

EXEC dbo.add_sale @car_id = 162, @customer_id = 5, @employee_id = 19, @method_id = 2;
GO

EXEC dbo.add_sale @car_id = 178, @customer_id = 81, @employee_id = 19, @method_id = 2;
GO
