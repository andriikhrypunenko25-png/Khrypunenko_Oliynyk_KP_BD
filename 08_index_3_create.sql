USE AutoSalon;
GO

CREATE NONCLUSTERED INDEX IX_customer_last_first
    ON dbo.customer (last_name, first_name)
    INCLUDE (middle_name, phone, city);
GO
