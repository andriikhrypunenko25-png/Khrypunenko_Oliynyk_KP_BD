USE AutoSalon;
GO

INSERT INTO dbo.car (vin, model_id, model_year, color_id, fuel_type_id, transmission_id,
                     drive_type_id, engine_volume, power_hp, price, showroom_id, arrival_date)
VALUES ('WVGZZZ5NZOW123456', 5, 2026, 1, 1, 3, 3, 2.0, 204, 1950000, 1, '2026-12-09');
GO

INSERT INTO dbo.customer (last_name, first_name, phone)
VALUES (N'Кравець', N'Олег', '0671234567');
GO

INSERT INTO dbo.preorder (customer_id, model_id, employee_id, order_date, expected_date,
                          total_price, prepayment)
VALUES (5, 2, 3, '2026-12-09', '2027-01-20', 1790000, 1900000);
GO

INSERT INTO dbo.payment (sale_id, repair_id, method_id, amount, receipt_no)
VALUES (1, 1, 2, 5000, 'DR-261209-0099');
GO
