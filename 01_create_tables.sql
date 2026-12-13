CREATE DATABASE AutoSalon COLLATE Ukrainian_100_CI_AS;
GO
USE AutoSalon;
GO

CREATE TABLE dbo.country (
    country_id    INT IDENTITY(1, 1) NOT NULL,
    country_name  NVARCHAR(50)  NOT NULL,
    CONSTRAINT PK_country PRIMARY KEY (country_id),
    CONSTRAINT UQ_country_name UNIQUE (country_name)
);

CREATE TABLE dbo.brand (
    brand_id      INT IDENTITY(1, 1) NOT NULL,
    brand_name    NVARCHAR(40)  NOT NULL,
    country_id    INT           NOT NULL,
    CONSTRAINT PK_brand PRIMARY KEY (brand_id),
    CONSTRAINT UQ_brand_name UNIQUE (brand_name),
    CONSTRAINT FK_brand_country FOREIGN KEY (country_id)
        REFERENCES dbo.country (country_id)
);

CREATE TABLE dbo.body_type (
    body_type_id    INT IDENTITY(1, 1) NOT NULL,
    body_type_name  NVARCHAR(30) NOT NULL,
    CONSTRAINT PK_body_type PRIMARY KEY (body_type_id),
    CONSTRAINT UQ_body_type_name UNIQUE (body_type_name)
);

CREATE TABLE dbo.model (
    model_id      INT IDENTITY(1, 1) NOT NULL,
    brand_id      INT           NOT NULL,
    model_name    NVARCHAR(40)  NOT NULL,
    body_type_id  INT           NOT NULL,
    CONSTRAINT PK_model PRIMARY KEY (model_id),
    CONSTRAINT UQ_model_brand_name UNIQUE (brand_id, model_name),
    CONSTRAINT FK_model_brand FOREIGN KEY (brand_id) REFERENCES dbo.brand (brand_id),
    CONSTRAINT FK_model_body_type FOREIGN KEY (body_type_id)
        REFERENCES dbo.body_type (body_type_id)
);

CREATE TABLE dbo.fuel_type (
    fuel_type_id    INT IDENTITY(1, 1) NOT NULL,
    fuel_type_name  NVARCHAR(30) NOT NULL,
    CONSTRAINT PK_fuel_type PRIMARY KEY (fuel_type_id),
    CONSTRAINT UQ_fuel_type_name UNIQUE (fuel_type_name)
);

CREATE TABLE dbo.transmission (
    transmission_id    INT IDENTITY(1, 1) NOT NULL,
    transmission_name  NVARCHAR(30) NOT NULL,
    CONSTRAINT PK_transmission PRIMARY KEY (transmission_id),
    CONSTRAINT UQ_transmission_name UNIQUE (transmission_name)
);

CREATE TABLE dbo.drive_type (
    drive_type_id    INT IDENTITY(1, 1) NOT NULL,
    drive_type_name  NVARCHAR(30) NOT NULL,
    CONSTRAINT PK_drive_type PRIMARY KEY (drive_type_id),
    CONSTRAINT UQ_drive_type_name UNIQUE (drive_type_name)
);

CREATE TABLE dbo.color (
    color_id    INT IDENTITY(1, 1) NOT NULL,
    color_name  NVARCHAR(30) NOT NULL,
    CONSTRAINT PK_color PRIMARY KEY (color_id),
    CONSTRAINT UQ_color_name UNIQUE (color_name)
);

CREATE TABLE dbo.car_status (
    status_id    INT          NOT NULL,
    status_name  NVARCHAR(30) NOT NULL,
    CONSTRAINT PK_car_status PRIMARY KEY (status_id),
    CONSTRAINT UQ_car_status_name UNIQUE (status_name)
);

CREATE TABLE dbo.showroom (
    showroom_id    INT IDENTITY(1, 1) NOT NULL,
    showroom_name  NVARCHAR(60)  NOT NULL,
    city           NVARCHAR(40)  NOT NULL,
    address        NVARCHAR(120) NOT NULL,
    phone          VARCHAR(13)   NOT NULL,
    CONSTRAINT PK_showroom PRIMARY KEY (showroom_id),
    CONSTRAINT UQ_showroom_name UNIQUE (showroom_name)
);

CREATE TABLE dbo.position (
    position_id    INT IDENTITY(1, 1) NOT NULL,
    position_name  NVARCHAR(50) NOT NULL,
    CONSTRAINT PK_position PRIMARY KEY (position_id),
    CONSTRAINT UQ_position_name UNIQUE (position_name)
);

CREATE TABLE dbo.payment_method (
    method_id    INT IDENTITY(1, 1) NOT NULL,
    method_name  NVARCHAR(40) NOT NULL,
    CONSTRAINT PK_payment_method PRIMARY KEY (method_id),
    CONSTRAINT UQ_payment_method_name UNIQUE (method_name)
);

CREATE TABLE dbo.work_type (
    work_type_id  INT IDENTITY(1, 1) NOT NULL,
    work_code     VARCHAR(10)   NOT NULL,
    work_name     NVARCHAR(100) NOT NULL,
    norm_hours    DECIMAL(4, 1) NOT NULL,
    price         DECIMAL(10, 2) NOT NULL,
    CONSTRAINT PK_work_type PRIMARY KEY (work_type_id),
    CONSTRAINT UQ_work_type_code UNIQUE (work_code)
);

CREATE TABLE dbo.part_category (
    category_id    INT IDENTITY(1, 1) NOT NULL,
    category_name  NVARCHAR(50) NOT NULL,
    CONSTRAINT PK_part_category PRIMARY KEY (category_id),
    CONSTRAINT UQ_part_category_name UNIQUE (category_name)
);

CREATE TABLE dbo.preorder_status (
    status_id    INT          NOT NULL,
    status_name  NVARCHAR(30) NOT NULL,
    CONSTRAINT PK_preorder_status PRIMARY KEY (status_id),
    CONSTRAINT UQ_preorder_status_name UNIQUE (status_name)
);
GO

CREATE TABLE dbo.car (
    car_id           INT IDENTITY(1, 1) NOT NULL,
    vin              CHAR(17)       NOT NULL,
    model_id         INT            NOT NULL,
    model_year       INT            NOT NULL,
    color_id         INT            NOT NULL,
    fuel_type_id     INT            NOT NULL,
    transmission_id  INT            NOT NULL,
    drive_type_id    INT            NOT NULL,
    engine_volume    DECIMAL(3, 1)  NULL,
    power_hp         INT            NOT NULL,
    mileage_km       INT            NOT NULL CONSTRAINT DF_car_mileage DEFAULT (0),
    price            DECIMAL(12, 2) NOT NULL,
    status_id        INT            NOT NULL CONSTRAINT DF_car_status DEFAULT (2),
    showroom_id      INT            NOT NULL,
    arrival_date     DATE           NOT NULL,
    CONSTRAINT PK_car PRIMARY KEY (car_id),
    CONSTRAINT UQ_car_vin UNIQUE (vin),
    CONSTRAINT FK_car_model FOREIGN KEY (model_id) REFERENCES dbo.model (model_id),
    CONSTRAINT FK_car_color FOREIGN KEY (color_id) REFERENCES dbo.color (color_id),
    CONSTRAINT FK_car_fuel FOREIGN KEY (fuel_type_id)
        REFERENCES dbo.fuel_type (fuel_type_id),
    CONSTRAINT FK_car_transmission FOREIGN KEY (transmission_id)
        REFERENCES dbo.transmission (transmission_id),
    CONSTRAINT FK_car_drive FOREIGN KEY (drive_type_id)
        REFERENCES dbo.drive_type (drive_type_id),
    CONSTRAINT FK_car_status FOREIGN KEY (status_id)
        REFERENCES dbo.car_status (status_id),
    CONSTRAINT FK_car_showroom FOREIGN KEY (showroom_id)
        REFERENCES dbo.showroom (showroom_id)
);

CREATE TABLE dbo.customer (
    customer_id    INT IDENTITY(1, 1) NOT NULL,
    last_name      NVARCHAR(50)  NOT NULL,
    first_name     NVARCHAR(50)  NOT NULL,
    middle_name    NVARCHAR(50)  NULL,
    birth_date     DATE          NULL,
    phone          VARCHAR(13)   NOT NULL,
    email          NVARCHAR(100) NULL,
    city           NVARCHAR(40)  NULL,
    registered_at  DATETIME2(0)  NOT NULL
                   CONSTRAINT DF_customer_registered DEFAULT (SYSDATETIME()),
    CONSTRAINT PK_customer PRIMARY KEY (customer_id),
    CONSTRAINT UQ_customer_phone UNIQUE (phone)
);

CREATE TABLE dbo.employee (
    employee_id   INT IDENTITY(1, 1) NOT NULL,
    last_name     NVARCHAR(50)  NOT NULL,
    first_name    NVARCHAR(50)  NOT NULL,
    middle_name   NVARCHAR(50)  NULL,
    position_id   INT           NOT NULL,
    showroom_id   INT           NOT NULL,
    phone         VARCHAR(13)   NOT NULL,
    email         NVARCHAR(100) NULL,
    hire_date     DATE          NOT NULL,
    salary        DECIMAL(10, 2) NOT NULL,
    is_active     BIT           NOT NULL CONSTRAINT DF_employee_active DEFAULT (1),
    CONSTRAINT PK_employee PRIMARY KEY (employee_id),
    CONSTRAINT UQ_employee_phone UNIQUE (phone),
    CONSTRAINT FK_employee_position FOREIGN KEY (position_id)
        REFERENCES dbo.position (position_id),
    CONSTRAINT FK_employee_showroom FOREIGN KEY (showroom_id)
        REFERENCES dbo.showroom (showroom_id)
);

CREATE TABLE dbo.part (
    part_id      INT IDENTITY(1, 1) NOT NULL,
    part_number  VARCHAR(20)    NOT NULL,
    part_name    NVARCHAR(100)  NOT NULL,
    category_id  INT            NOT NULL,
    brand_id     INT            NULL,
    price        DECIMAL(10, 2) NOT NULL,
    stock_qty    INT            NOT NULL CONSTRAINT DF_part_stock DEFAULT (0),
    CONSTRAINT PK_part PRIMARY KEY (part_id),
    CONSTRAINT UQ_part_number UNIQUE (part_number),
    CONSTRAINT FK_part_category FOREIGN KEY (category_id)
        REFERENCES dbo.part_category (category_id),
    CONSTRAINT FK_part_brand FOREIGN KEY (brand_id) REFERENCES dbo.brand (brand_id)
);

CREATE TABLE dbo.sale (
    sale_id       INT IDENTITY(1, 1) NOT NULL,
    contract_no   VARCHAR(20)    NOT NULL,
    car_id        INT            NOT NULL,
    customer_id   INT            NOT NULL,
    employee_id   INT            NOT NULL,
    sale_date     DATE           NOT NULL,
    sale_price    DECIMAL(12, 2) NOT NULL,
    discount_pct  DECIMAL(4, 1)  NOT NULL CONSTRAINT DF_sale_discount DEFAULT (0),
    CONSTRAINT PK_sale PRIMARY KEY (sale_id),
    CONSTRAINT UQ_sale_contract UNIQUE (contract_no),
    CONSTRAINT UQ_sale_car UNIQUE (car_id),
    CONSTRAINT FK_sale_car FOREIGN KEY (car_id) REFERENCES dbo.car (car_id),
    CONSTRAINT FK_sale_customer FOREIGN KEY (customer_id)
        REFERENCES dbo.customer (customer_id),
    CONSTRAINT FK_sale_employee FOREIGN KEY (employee_id)
        REFERENCES dbo.employee (employee_id)
);

CREATE TABLE dbo.test_drive (
    test_drive_id  INT IDENTITY(1, 1) NOT NULL,
    car_id         INT            NOT NULL,
    customer_id    INT            NOT NULL,
    employee_id    INT            NOT NULL,
    start_at       DATETIME2(0)   NOT NULL,
    duration_min   INT            NOT NULL CONSTRAINT DF_test_drive_duration DEFAULT (30),
    rating         INT            NULL,
    feedback       NVARCHAR(300)  NULL,
    CONSTRAINT PK_test_drive PRIMARY KEY (test_drive_id),
    CONSTRAINT FK_test_drive_car FOREIGN KEY (car_id) REFERENCES dbo.car (car_id),
    CONSTRAINT FK_test_drive_customer FOREIGN KEY (customer_id)
        REFERENCES dbo.customer (customer_id),
    CONSTRAINT FK_test_drive_employee FOREIGN KEY (employee_id)
        REFERENCES dbo.employee (employee_id)
);

CREATE TABLE dbo.repair (
    repair_id     INT IDENTITY(1, 1) NOT NULL,
    car_id        INT            NOT NULL,
    customer_id   INT            NOT NULL,
    employee_id   INT            NOT NULL,
    accepted_at   DATETIME2(0)   NOT NULL,
    completed_at  DATETIME2(0)   NULL,
    mileage_km    INT            NOT NULL,
    complaint     NVARCHAR(300)  NOT NULL,
    status        NVARCHAR(20)   NOT NULL
                  CONSTRAINT DF_repair_status DEFAULT (N'Прийнято'),
    CONSTRAINT PK_repair PRIMARY KEY (repair_id),
    CONSTRAINT FK_repair_car FOREIGN KEY (car_id) REFERENCES dbo.car (car_id),
    CONSTRAINT FK_repair_customer FOREIGN KEY (customer_id)
        REFERENCES dbo.customer (customer_id),
    CONSTRAINT FK_repair_employee FOREIGN KEY (employee_id)
        REFERENCES dbo.employee (employee_id)
);

CREATE TABLE dbo.repair_work (
    repair_work_id  INT IDENTITY(1, 1) NOT NULL,
    repair_id       INT            NOT NULL,
    work_type_id    INT            NOT NULL,
    mechanic_id     INT            NOT NULL,
    hours           DECIMAL(4, 1)  NOT NULL,
    price           DECIMAL(10, 2) NOT NULL,
    CONSTRAINT PK_repair_work PRIMARY KEY (repair_work_id),
    CONSTRAINT UQ_repair_work UNIQUE (repair_id, work_type_id),
    CONSTRAINT FK_repair_work_repair FOREIGN KEY (repair_id)
        REFERENCES dbo.repair (repair_id) ON DELETE CASCADE,
    CONSTRAINT FK_repair_work_type FOREIGN KEY (work_type_id)
        REFERENCES dbo.work_type (work_type_id),
    CONSTRAINT FK_repair_work_mechanic FOREIGN KEY (mechanic_id)
        REFERENCES dbo.employee (employee_id)
);

CREATE TABLE dbo.repair_part (
    repair_id   INT            NOT NULL,
    part_id     INT            NOT NULL,
    quantity    INT            NOT NULL CONSTRAINT DF_repair_part_qty DEFAULT (1),
    unit_price  DECIMAL(10, 2) NOT NULL,
    CONSTRAINT PK_repair_part PRIMARY KEY (repair_id, part_id),
    CONSTRAINT FK_repair_part_repair FOREIGN KEY (repair_id)
        REFERENCES dbo.repair (repair_id) ON DELETE CASCADE,
    CONSTRAINT FK_repair_part_part FOREIGN KEY (part_id) REFERENCES dbo.part (part_id)
);

CREATE TABLE dbo.preorder (
    preorder_id    INT IDENTITY(1, 1) NOT NULL,
    customer_id    INT            NOT NULL,
    model_id       INT            NOT NULL,
    color_id       INT            NULL,
    employee_id    INT            NOT NULL,
    order_date     DATE           NOT NULL,
    expected_date  DATE           NOT NULL,
    total_price    DECIMAL(12, 2) NOT NULL,
    prepayment     DECIMAL(12, 2) NOT NULL,
    status_id      INT            NOT NULL CONSTRAINT DF_preorder_status DEFAULT (1),
    car_id         INT            NULL,
    CONSTRAINT PK_preorder PRIMARY KEY (preorder_id),
    CONSTRAINT FK_preorder_customer FOREIGN KEY (customer_id)
        REFERENCES dbo.customer (customer_id),
    CONSTRAINT FK_preorder_model FOREIGN KEY (model_id) REFERENCES dbo.model (model_id),
    CONSTRAINT FK_preorder_color FOREIGN KEY (color_id) REFERENCES dbo.color (color_id),
    CONSTRAINT FK_preorder_employee FOREIGN KEY (employee_id)
        REFERENCES dbo.employee (employee_id),
    CONSTRAINT FK_preorder_status FOREIGN KEY (status_id)
        REFERENCES dbo.preorder_status (status_id),
    CONSTRAINT FK_preorder_car FOREIGN KEY (car_id) REFERENCES dbo.car (car_id)
);

CREATE TABLE dbo.payment (
    payment_id   INT IDENTITY(1, 1) NOT NULL,
    sale_id      INT            NULL,
    preorder_id  INT            NULL,
    repair_id    INT            NULL,
    method_id    INT            NOT NULL,
    amount       DECIMAL(12, 2) NOT NULL,
    paid_at      DATETIME2(0)   NOT NULL
                 CONSTRAINT DF_payment_paid_at DEFAULT (SYSDATETIME()),
    receipt_no   VARCHAR(20)    NOT NULL,
    CONSTRAINT PK_payment PRIMARY KEY (payment_id),
    CONSTRAINT UQ_payment_receipt UNIQUE (receipt_no),
    CONSTRAINT FK_payment_sale FOREIGN KEY (sale_id) REFERENCES dbo.sale (sale_id),
    CONSTRAINT FK_payment_preorder FOREIGN KEY (preorder_id)
        REFERENCES dbo.preorder (preorder_id),
    CONSTRAINT FK_payment_repair FOREIGN KEY (repair_id)
        REFERENCES dbo.repair (repair_id),
    CONSTRAINT FK_payment_method FOREIGN KEY (method_id)
        REFERENCES dbo.payment_method (method_id)
);
GO
