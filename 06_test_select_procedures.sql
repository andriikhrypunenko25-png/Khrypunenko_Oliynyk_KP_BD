USE AutoSalon;
GO

EXEC dbo.get_cars @body_type = N'Кросовер', @sort_column = 'price', @sort_desc = 1,
     @page_number = 2, @page_size = 5;
GO

EXEC dbo.get_customers @last_name = N'Ковальчук', @sort_column = 'purchases',
     @sort_desc = 1;
GO

EXEC dbo.get_repairs @status = N'Видано', @date_from = '2026-11-01', @city = N'Львів',
     @sort_column = 'total', @sort_desc = 1;
GO

EXEC dbo.get_cars @sort_column = 'color';
GO

EXEC dbo.get_customers @page_size = 500;
GO
