USE AutoSalon;
GO

CREATE OR ALTER PROCEDURE dbo.get_cars
    @brand        NVARCHAR(40)   = NULL,
    @model        NVARCHAR(40)   = NULL,
    @body_type    NVARCHAR(30)   = NULL,
    @fuel_type    NVARCHAR(30)   = NULL,
    @transmission NVARCHAR(30)   = NULL,
    @price_min    DECIMAL(12, 2) = NULL,
    @price_max    DECIMAL(12, 2) = NULL,
    @year_min     INT            = NULL,
    @city         NVARCHAR(40)   = NULL,
    @status       NVARCHAR(30)   = N'В наявності',
    @sort_column  VARCHAR(20)    = 'price',
    @sort_desc    BIT            = 0,
    @page_number  INT            = 1,
    @page_size    INT            = 10
AS
BEGIN
    SET NOCOUNT ON;
    IF @page_number < 1 OR @page_size NOT BETWEEN 1 AND 100
        THROW 50010, N'Номер сторінки має бути від 1, розмір сторінки від 1 до 100.', 1;
    IF @sort_column NOT IN ('price', 'year', 'mileage', 'arrival', 'model')
        THROW 50011,
              N'Сортування можливе за полями: price, year, mileage, arrival, model.', 1;

    SELECT c.car_id,
           c.vin,
           b.brand_name + ' ' + m.model_name AS car,
           c.model_year,
           bt.body_type_name AS body,
           f.fuel_type_name AS fuel,
           t.transmission_name AS gearbox,
           c.power_hp,
           c.mileage_km,
           cl.color_name AS color,
           sh.city,
           s.status_name AS status,
           c.price,
           COUNT(*) OVER () AS total_rows
    FROM dbo.car c
    JOIN dbo.model m        ON m.model_id = c.model_id
    JOIN dbo.brand b        ON b.brand_id = m.brand_id
    JOIN dbo.body_type bt   ON bt.body_type_id = m.body_type_id
    JOIN dbo.fuel_type f    ON f.fuel_type_id = c.fuel_type_id
    JOIN dbo.transmission t ON t.transmission_id = c.transmission_id
    JOIN dbo.color cl       ON cl.color_id = c.color_id
    JOIN dbo.showroom sh    ON sh.showroom_id = c.showroom_id
    JOIN dbo.car_status s   ON s.status_id = c.status_id
    WHERE (@brand IS NULL OR b.brand_name = @brand)
      AND (@model IS NULL OR m.model_name LIKE @model + N'%')
      AND (@body_type IS NULL OR bt.body_type_name = @body_type)
      AND (@fuel_type IS NULL OR f.fuel_type_name = @fuel_type)
      AND (@transmission IS NULL OR t.transmission_name = @transmission)
      AND (@price_min IS NULL OR c.price >= @price_min)
      AND (@price_max IS NULL OR c.price <= @price_max)
      AND (@year_min IS NULL OR c.model_year >= @year_min)
      AND (@city IS NULL OR sh.city = @city)
      AND (@status IS NULL OR s.status_name = @status)
    ORDER BY
        CASE WHEN @sort_desc = 0 AND @sort_column = 'price'   THEN c.price END ASC,
        CASE WHEN @sort_desc = 1 AND @sort_column = 'price'   THEN c.price END DESC,
        CASE WHEN @sort_desc = 0 AND @sort_column = 'year'    THEN c.model_year END ASC,
        CASE WHEN @sort_desc = 1 AND @sort_column = 'year'    THEN c.model_year END DESC,
        CASE WHEN @sort_desc = 0 AND @sort_column = 'mileage' THEN c.mileage_km END ASC,
        CASE WHEN @sort_desc = 1 AND @sort_column = 'mileage' THEN c.mileage_km END DESC,
        CASE WHEN @sort_desc = 0 AND @sort_column = 'arrival' THEN c.arrival_date END ASC,
        CASE WHEN @sort_desc = 1 AND @sort_column = 'arrival' THEN c.arrival_date END DESC,
        CASE WHEN @sort_desc = 0 AND @sort_column = 'model'
             THEN b.brand_name + m.model_name END ASC,
        CASE WHEN @sort_desc = 1 AND @sort_column = 'model'
             THEN b.brand_name + m.model_name END DESC,
        c.car_id
    OFFSET (@page_number - 1) * @page_size ROWS
    FETCH NEXT @page_size ROWS ONLY;
END;
GO

CREATE OR ALTER PROCEDURE dbo.get_customers
    @last_name   NVARCHAR(50) = NULL,
    @first_name  NVARCHAR(50) = NULL,
    @phone       VARCHAR(13)  = NULL,
    @city        NVARCHAR(40) = NULL,
    @buyers_only BIT          = 0,
    @sort_column VARCHAR(20)  = 'name',
    @sort_desc   BIT          = 0,
    @page_number INT          = 1,
    @page_size   INT          = 10
AS
BEGIN
    SET NOCOUNT ON;
    IF @page_number < 1 OR @page_size NOT BETWEEN 1 AND 100
        THROW 50010, N'Номер сторінки має бути від 1, розмір сторінки від 1 до 100.', 1;
    IF @sort_column NOT IN ('name', 'registered', 'purchases')
        THROW 50011, N'Сортування можливе за полями: name, registered, purchases.', 1;

    SELECT cu.customer_id,
           cu.last_name,
           cu.first_name,
           cu.middle_name,
           cu.phone,
           cu.city,
           CAST(cu.registered_at AS DATE) AS registered,
           ISNULL(sl.purchases, 0) AS purchases,
           sl.last_purchase,
           COUNT(*) OVER () AS total_rows
    FROM dbo.customer cu
    LEFT JOIN (SELECT customer_id,
                      COUNT(*) AS purchases,
                      MAX(sale_date) AS last_purchase
               FROM dbo.sale
               GROUP BY customer_id) sl ON sl.customer_id = cu.customer_id
    WHERE (@last_name IS NULL OR cu.last_name LIKE @last_name + N'%')
      AND (@first_name IS NULL OR cu.first_name = @first_name)
      AND (@phone IS NULL OR cu.phone LIKE '%' + @phone)
      AND (@city IS NULL OR cu.city = @city)
      AND (@buyers_only = 0 OR sl.purchases > 0)
    ORDER BY
        CASE WHEN @sort_desc = 0 AND @sort_column = 'name' THEN cu.last_name END ASC,
        CASE WHEN @sort_desc = 1 AND @sort_column = 'name' THEN cu.last_name END DESC,
        CASE WHEN @sort_desc = 0 AND @sort_column = 'name' THEN cu.first_name END ASC,
        CASE WHEN @sort_desc = 1 AND @sort_column = 'name' THEN cu.first_name END DESC,
        CASE WHEN @sort_desc = 0 AND @sort_column = 'registered'
             THEN cu.registered_at END ASC,
        CASE WHEN @sort_desc = 1 AND @sort_column = 'registered'
             THEN cu.registered_at END DESC,
        CASE WHEN @sort_desc = 0 AND @sort_column = 'purchases'
             THEN ISNULL(sl.purchases, 0) END ASC,
        CASE WHEN @sort_desc = 1 AND @sort_column = 'purchases'
             THEN ISNULL(sl.purchases, 0) END DESC,
        cu.customer_id
    OFFSET (@page_number - 1) * @page_size ROWS
    FETCH NEXT @page_size ROWS ONLY;
END;
GO

CREATE OR ALTER PROCEDURE dbo.get_repairs
    @vin         CHAR(17)     = NULL,
    @status      NVARCHAR(20) = NULL,
    @date_from   DATE         = NULL,
    @date_to     DATE         = NULL,
    @city        NVARCHAR(40) = NULL,
    @sort_column VARCHAR(20)  = 'accepted',
    @sort_desc   BIT          = 1,
    @page_number INT          = 1,
    @page_size   INT          = 10
AS
BEGIN
    SET NOCOUNT ON;
    IF @page_number < 1 OR @page_size NOT BETWEEN 1 AND 100
        THROW 50010, N'Номер сторінки має бути від 1, розмір сторінки від 1 до 100.', 1;
    IF @sort_column NOT IN ('accepted', 'total')
        THROW 50011, N'Сортування можливе за полями: accepted, total.', 1;

    SELECT r.repair_id,
           CAST(r.accepted_at AS DATE) AS accepted,
           c.vin,
           b.brand_name + ' ' + m.model_name AS car,
           cu.last_name + ' ' + cu.first_name AS customer,
           r.complaint,
           r.status,
           ISNULL(w.works_cost, 0) + ISNULL(p.parts_cost, 0) AS total,
           COUNT(*) OVER () AS total_rows
    FROM dbo.repair r
    JOIN dbo.car c       ON c.car_id = r.car_id
    JOIN dbo.model m     ON m.model_id = c.model_id
    JOIN dbo.brand b     ON b.brand_id = m.brand_id
    JOIN dbo.customer cu ON cu.customer_id = r.customer_id
    JOIN dbo.employee e  ON e.employee_id = r.employee_id
    JOIN dbo.showroom sh ON sh.showroom_id = e.showroom_id
    LEFT JOIN (SELECT repair_id, SUM(price) AS works_cost
               FROM dbo.repair_work
               GROUP BY repair_id) w ON w.repair_id = r.repair_id
    LEFT JOIN (SELECT repair_id, SUM(quantity * unit_price) AS parts_cost
               FROM dbo.repair_part
               GROUP BY repair_id) p ON p.repair_id = r.repair_id
    WHERE (@vin IS NULL OR c.vin = @vin)
      AND (@status IS NULL OR r.status = @status)
      AND (@date_from IS NULL OR r.accepted_at >= @date_from)
      AND (@date_to IS NULL OR r.accepted_at < DATEADD(DAY, 1, @date_to))
      AND (@city IS NULL OR sh.city = @city)
    ORDER BY
        CASE WHEN @sort_desc = 0 AND @sort_column = 'accepted' THEN r.accepted_at END ASC,
        CASE WHEN @sort_desc = 1 AND @sort_column = 'accepted' THEN r.accepted_at END DESC,
        CASE WHEN @sort_desc = 0 AND @sort_column = 'total'
             THEN ISNULL(w.works_cost, 0) + ISNULL(p.parts_cost, 0) END ASC,
        CASE WHEN @sort_desc = 1 AND @sort_column = 'total'
             THEN ISNULL(w.works_cost, 0) + ISNULL(p.parts_cost, 0) END DESC,
        r.repair_id
    OFFSET (@page_number - 1) * @page_size ROWS
    FETCH NEXT @page_size ROWS ONLY;
END;
GO
