USE AutoSalon;
GO

ALTER TABLE dbo.car WITH CHECK ADD
    CONSTRAINT CK_car_vin
        CHECK (LEN(vin) = 17
               AND vin COLLATE Latin1_General_BIN NOT LIKE '%[^A-HJ-NPR-Z0-9]%'),
    CONSTRAINT CK_car_year
        CHECK (model_year BETWEEN 1950 AND YEAR(GETDATE()) + 1),
    CONSTRAINT CK_car_engine
        CHECK (engine_volume IS NULL OR engine_volume > 0),
    CONSTRAINT CK_car_power CHECK (power_hp > 0),
    CONSTRAINT CK_car_mileage CHECK (mileage_km >= 0),
    CONSTRAINT CK_car_price CHECK (price > 0);
GO

ALTER TABLE dbo.customer WITH CHECK ADD
    CONSTRAINT CK_customer_last_name
        CHECK (last_name NOT LIKE N'%[^а-яА-ЯьЬіїєґІЇЄҐ’'' -]%'),
    CONSTRAINT CK_customer_first_name
        CHECK (first_name NOT LIKE N'%[^а-яА-ЯьЬіїєґІЇЄҐ’'' -]%'),
    CONSTRAINT CK_customer_phone
        CHECK (phone LIKE '+380[0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9]'),
    CONSTRAINT CK_customer_email
        CHECK (email IS NULL OR email LIKE N'%_@_%._%'),
    CONSTRAINT CK_customer_age
        CHECK (birth_date IS NULL
               OR birth_date <= DATEADD(YEAR, -18, CAST(registered_at AS DATE)));
GO

ALTER TABLE dbo.employee WITH CHECK ADD
    CONSTRAINT CK_employee_last_name
        CHECK (last_name NOT LIKE N'%[^а-яА-ЯьЬіїєґІЇЄҐ’'' -]%'),
    CONSTRAINT CK_employee_phone
        CHECK (phone LIKE '+380[0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9]'),
    CONSTRAINT CK_employee_email
        CHECK (email IS NULL OR email LIKE N'%_@_%._%'),
    CONSTRAINT CK_employee_salary CHECK (salary > 0);
GO

ALTER TABLE dbo.showroom WITH CHECK ADD
    CONSTRAINT CK_showroom_phone
        CHECK (phone LIKE '+380[0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9]');
ALTER TABLE dbo.work_type WITH CHECK ADD
    CONSTRAINT CK_work_type_code CHECK (work_code LIKE '[A-Z][A-Z]-[0-9][0-9]'),
    CONSTRAINT CK_work_type_hours CHECK (norm_hours > 0),
    CONSTRAINT CK_work_type_price CHECK (price > 0);
ALTER TABLE dbo.part WITH CHECK ADD
    CONSTRAINT CK_part_price CHECK (price > 0),
    CONSTRAINT CK_part_stock CHECK (stock_qty >= 0);
GO

ALTER TABLE dbo.sale WITH CHECK ADD
    CONSTRAINT CK_sale_contract
        CHECK (contract_no LIKE 'DKP-[0-9][0-9]-[0-9][0-9][0-9][0-9]'),
    CONSTRAINT CK_sale_price CHECK (sale_price > 0),
    CONSTRAINT CK_sale_discount CHECK (discount_pct BETWEEN 0 AND 100);
ALTER TABLE dbo.test_drive WITH CHECK ADD
    CONSTRAINT CK_test_drive_duration CHECK (duration_min > 0),
    CONSTRAINT CK_test_drive_rating CHECK (rating IS NULL OR rating BETWEEN 1 AND 5),
    CONSTRAINT CK_test_drive_hours
        CHECK (CAST(start_at AS TIME) BETWEEN '08:00' AND '19:00');
GO

ALTER TABLE dbo.repair WITH CHECK ADD
    CONSTRAINT CK_repair_status
        CHECK (status IN (N'Прийнято', N'У роботі', N'Готово', N'Видано')),
    CONSTRAINT CK_repair_completed
        CHECK ((status IN (N'Прийнято', N'У роботі') AND completed_at IS NULL)
               OR (status IN (N'Готово', N'Видано') AND completed_at >= accepted_at)),
    CONSTRAINT CK_repair_mileage CHECK (mileage_km >= 0);
ALTER TABLE dbo.repair_work WITH CHECK ADD
    CONSTRAINT CK_repair_work_hours CHECK (hours > 0),
    CONSTRAINT CK_repair_work_price CHECK (price >= 0);
ALTER TABLE dbo.repair_part WITH CHECK ADD
    CONSTRAINT CK_repair_part_qty CHECK (quantity > 0),
    CONSTRAINT CK_repair_part_price CHECK (unit_price >= 0);
GO

ALTER TABLE dbo.preorder WITH CHECK ADD
    CONSTRAINT CK_preorder_prepayment
        CHECK (prepayment > 0 AND prepayment <= total_price),
    CONSTRAINT CK_preorder_dates CHECK (expected_date >= order_date),
    CONSTRAINT CK_preorder_car
        CHECK (status_id NOT IN (3, 4) OR car_id IS NOT NULL);
ALTER TABLE dbo.payment WITH CHECK ADD
    CONSTRAINT CK_payment_amount CHECK (amount > 0),
    CONSTRAINT CK_payment_receipt
        CHECK (receipt_no LIKE 'DR-[0-9][0-9][0-9][0-9][0-9][0-9]-[0-9][0-9][0-9][0-9]'),
    CONSTRAINT CK_payment_one_target
        CHECK (IIF(sale_id IS NULL, 0, 1) + IIF(preorder_id IS NULL, 0, 1)
               + IIF(repair_id IS NULL, 0, 1) = 1);
GO
