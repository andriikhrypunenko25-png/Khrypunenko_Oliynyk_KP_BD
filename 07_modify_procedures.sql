USE AutoSalon;
GO

CREATE OR ALTER PROCEDURE dbo.set_car
    @car_id          INT            = NULL OUTPUT,
    @vin             CHAR(17)       = NULL,
    @model_id        INT            = NULL,
    @model_year      INT            = NULL,
    @color_id        INT            = NULL,
    @fuel_type_id    INT            = NULL,
    @transmission_id INT            = NULL,
    @drive_type_id   INT            = NULL,
    @engine_volume   DECIMAL(3, 1)  = NULL,
    @power_hp        INT            = NULL,
    @mileage_km      INT            = NULL,
    @price           DECIMAL(12, 2) = NULL,
    @status_id       INT            = NULL,
    @showroom_id     INT            = NULL,
    @arrival_date    DATE           = NULL
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        IF @car_id IS NULL
        BEGIN
            IF @vin IS NULL OR @model_id IS NULL OR @model_year IS NULL
               OR @color_id IS NULL OR @fuel_type_id IS NULL OR @transmission_id IS NULL
               OR @drive_type_id IS NULL OR @power_hp IS NULL OR @price IS NULL
               OR @showroom_id IS NULL
                THROW 50020,
                      N'Не заповнено обов''язкові характеристики нового автомобіля.', 1;
            IF EXISTS (SELECT 1 FROM dbo.car WHERE vin = @vin)
                THROW 50021, N'Автомобіль з таким VIN уже є в базі.', 1;

            INSERT INTO dbo.car (vin, model_id, model_year, color_id, fuel_type_id,
                                 transmission_id, drive_type_id, engine_volume, power_hp,
                                 mileage_km, price, status_id, showroom_id, arrival_date)
            VALUES (UPPER(@vin), @model_id, @model_year, @color_id, @fuel_type_id,
                    @transmission_id, @drive_type_id, @engine_volume, @power_hp,
                    ISNULL(@mileage_km, 0), @price, ISNULL(@status_id, 2), @showroom_id,
                    ISNULL(@arrival_date, CAST(GETDATE() AS DATE)));
            SET @car_id = SCOPE_IDENTITY();
        END
        ELSE
        BEGIN
            IF NOT EXISTS (SELECT 1 FROM dbo.car WHERE car_id = @car_id)
                THROW 50022, N'Автомобіль з таким ідентифікатором не знайдено.', 1;
            IF @status_id = 4
                THROW 50023,
                      N'Статус «Продано» встановлюється лише процедурою продажу.', 1;

            UPDATE dbo.car
            SET vin             = ISNULL(UPPER(@vin), vin),
                model_id        = ISNULL(@model_id, model_id),
                model_year      = ISNULL(@model_year, model_year),
                color_id        = ISNULL(@color_id, color_id),
                fuel_type_id    = ISNULL(@fuel_type_id, fuel_type_id),
                transmission_id = ISNULL(@transmission_id, transmission_id),
                drive_type_id   = ISNULL(@drive_type_id, drive_type_id),
                engine_volume   = ISNULL(@engine_volume, engine_volume),
                power_hp        = ISNULL(@power_hp, power_hp),
                mileage_km      = ISNULL(@mileage_km, mileage_km),
                price           = ISNULL(@price, price),
                status_id       = ISNULL(@status_id, status_id),
                showroom_id     = ISNULL(@showroom_id, showroom_id),
                arrival_date    = ISNULL(@arrival_date, arrival_date)
            WHERE car_id = @car_id;
        END;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH;
END;
GO

CREATE OR ALTER PROCEDURE dbo.set_customer
    @customer_id INT           = NULL OUTPUT,
    @last_name   NVARCHAR(50)  = NULL,
    @first_name  NVARCHAR(50)  = NULL,
    @middle_name NVARCHAR(50)  = NULL,
    @birth_date  DATE          = NULL,
    @phone       VARCHAR(13)   = NULL,
    @email       NVARCHAR(100) = NULL,
    @city        NVARCHAR(40)  = NULL
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        IF @phone IS NOT NULL AND EXISTS (SELECT 1 FROM dbo.customer
                                          WHERE phone = @phone
                                            AND customer_id <> ISNULL(@customer_id, 0))
            THROW 50031, N'Клієнт з таким номером телефону вже зареєстрований.', 1;

        IF @customer_id IS NULL
        BEGIN
            IF @last_name IS NULL OR @first_name IS NULL OR @phone IS NULL
                THROW 50030,
                      N'Для нового клієнта потрібно вказати прізвище, ім''я і телефон.', 1;

            INSERT INTO dbo.customer (last_name, first_name, middle_name, birth_date,
                                      phone, email, city)
            VALUES (@last_name, @first_name, @middle_name, @birth_date,
                    @phone, @email, @city);
            SET @customer_id = SCOPE_IDENTITY();
        END
        ELSE
        BEGIN
            IF NOT EXISTS (SELECT 1 FROM dbo.customer WHERE customer_id = @customer_id)
                THROW 50032, N'Клієнта з таким ідентифікатором не знайдено.', 1;

            UPDATE dbo.customer
            SET last_name   = ISNULL(@last_name, last_name),
                first_name  = ISNULL(@first_name, first_name),
                middle_name = ISNULL(@middle_name, middle_name),
                birth_date  = ISNULL(@birth_date, birth_date),
                phone       = ISNULL(@phone, phone),
                email       = ISNULL(@email, email),
                city        = ISNULL(@city, city)
            WHERE customer_id = @customer_id;
        END;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH;
END;
GO

CREATE OR ALTER PROCEDURE dbo.add_sale
    @car_id       INT,
    @customer_id  INT,
    @employee_id  INT,
    @method_id    INT,
    @discount_pct DECIMAL(4, 1) = 0,
    @sale_date    DATE          = NULL,
    @sale_id      INT           = NULL OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @price DECIMAL(12, 2), @prepaid DECIMAL(12, 2) = 0, @preorder_id INT,
            @contract VARCHAR(20), @receipt VARCHAR(20), @n INT, @status_id INT,
            @arrival_date DATE;
    SET @sale_date = ISNULL(@sale_date, CAST(GETDATE() AS DATE));
    BEGIN TRY
        BEGIN TRANSACTION;

        SELECT @price = ROUND(price * (100 - @discount_pct) / 100, 0),
               @status_id = status_id,
               @arrival_date = arrival_date
        FROM dbo.car
        WHERE car_id = @car_id;
        IF @price IS NULL
            THROW 50040, N'Автомобіль з таким ідентифікатором не знайдено.', 1;
        IF @status_id NOT IN (2, 3) OR @sale_date < @arrival_date
            THROW 50042, N'Автомобіль уже продано або він ще не надійшов до салону.', 1;

        SELECT @preorder_id = po.preorder_id,
               @prepaid = ISNULL((SELECT SUM(amount) FROM dbo.payment
                                  WHERE preorder_id = po.preorder_id), 0)
        FROM dbo.preorder po
        WHERE po.car_id = @car_id AND po.customer_id = @customer_id AND po.status_id = 3;

        IF EXISTS (SELECT 1 FROM dbo.preorder
                   WHERE car_id = @car_id AND status_id = 3
                     AND customer_id <> @customer_id)
            THROW 50041,
                  N'Автомобіль зарезервовано за передзамовленням іншого клієнта.', 1;

        SELECT @n = COUNT(*) + 1 FROM dbo.sale
        WHERE contract_no LIKE 'DKP-' + FORMAT(@sale_date, 'yy') + '-%';
        SET @contract = 'DKP-' + FORMAT(@sale_date, 'yy') + '-'
                        + RIGHT('000' + CAST(@n AS VARCHAR(4)), 4);

        INSERT INTO dbo.sale (contract_no, car_id, customer_id, employee_id,
                              sale_date, sale_price, discount_pct)
        VALUES (@contract, @car_id, @customer_id, @employee_id,
                @sale_date, @price, @discount_pct);
        SET @sale_id = SCOPE_IDENTITY();

        UPDATE dbo.car SET status_id = 4 WHERE car_id = @car_id;

        SELECT @n = COUNT(*) + 1 FROM dbo.payment
        WHERE receipt_no LIKE 'DR-' + FORMAT(@sale_date, 'yyMMdd') + '-%';
        SET @receipt = 'DR-' + FORMAT(@sale_date, 'yyMMdd') + '-'
                       + RIGHT('000' + CAST(@n AS VARCHAR(4)), 4);

        IF @price > @prepaid
            INSERT INTO dbo.payment (sale_id, method_id, amount, paid_at, receipt_no)
            VALUES (@sale_id, @method_id, @price - @prepaid, SYSDATETIME(), @receipt);

        IF @preorder_id IS NOT NULL
            UPDATE dbo.preorder SET status_id = 4 WHERE preorder_id = @preorder_id;

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH;
END;
GO
