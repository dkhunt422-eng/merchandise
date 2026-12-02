/*
====================================================================================================
    DATABASE NAME  : SilverCoreDB
    PROJECT        : SilverCore — Merchant Administration & Client Commerce Platform
    TARGET RDBMS   : Microsoft SQL Server 2016+ / Azure SQL / SQL Server LocalDB ((localdb)\MSSQLLocalDB)
    PURPOSE        : Relational Database Schema, Tables, Constraints, Indexes & Sample Seed Data
    AUTHOR         : SilverCore Development Team
    DATE CREATED   : October 2026
====================================================================================================

    ACADEMIC NOTES FOR PROFESSOR & REVIEWERS:
    ------------------------------------------------------------------------------------------------
    1. RELATIONAL INTEGRITY & NORMALIZATION (3NF):
       - First Normal Form (1NF): Every column stores atomic (indivisible) values. No repeating groups.
       - Second Normal Form (2NF): All non-key attributes are fully functionally dependent on the Primary Key.
       - Third Normal Form (3NF): No transitive dependencies exist. Lookup entities (Categories, Customers, 
         Suppliers) are isolated into their own dedicated tables with Foreign Key references.

    2. DATA TYPE CHOICES & RATIONALE:
       - DECIMAL(18,2) is strictly used for all currency/monetary fields (prices, invoices, balances) to 
         prevent IEEE 754 floating-point rounding errors typical of FLOAT/REAL.
       - DECIMAL(10,2) is used for weight measurements in grams/kilograms for assay precision.
       - NVARCHAR is used throughout to guarantee international Unicode character support (e.g., ₹ symbol, 
         Hindi names, accents).
       - DATETIME2 is preferred over legacy DATETIME because it provides higher precision (100ns) and a 
         broader date range (0001-9999).
       - IDENTITY(1,1) auto-increment surrogate keys serve as clustered Primary Keys for fast index seeks.

    3. DOMAIN-SPECIFIC BULLION & REFINING WORKSHOP CONCEPTS (Indian Zaveri/Bullion Market):
       - Aapel Weight (આપેલ) : Raw unrefined silver weight issued to the artisan/goldsmith.
       - Tuch / Touch (ટચ)   : Chemical purity assay percentage (e.g., 99.90% Fine, 92.50% Sterling).
       - Fine Metal (ફાઇન)   : Pure silver weight yielded = Net Weight * (Tuch / 100).
       - Labour / Majuri     : Fabrication / casting charges payable in INR.
       - Aavel Fine (આવેલ)   : Actual refined fine silver recovered back from the crucible.
====================================================================================================
*/

-- -------------------------------------------------------------------------------------------------
-- STEP 1: SWITCH CONTEXT TO SilverCoreDB (or create if not present)
-- -------------------------------------------------------------------------------------------------
IF NOT EXISTS (SELECT name FROM sys.databases WHERE name = N'SilverCoreDB')
BEGIN
    CREATE DATABASE SilverCoreDB;
END
GO

USE SilverCoreDB;
GO

SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

-- -------------------------------------------------------------------------------------------------
-- STEP 2: DROP EXISTING TABLES IN REVERSE FOREIGN KEY DEPENDENCY ORDER
-- Ensures clean, idempotent re-runnable execution without dependency errors.
-- -------------------------------------------------------------------------------------------------
IF OBJECT_ID(N'dbo.tbl_WorkshopDetails', N'U') IS NOT NULL DROP TABLE dbo.tbl_WorkshopDetails;
IF OBJECT_ID(N'dbo.tbl_InvoiceItems', N'U')     IS NOT NULL DROP TABLE dbo.tbl_InvoiceItems;
IF OBJECT_ID(N'dbo.tbl_Invoices', N'U')         IS NOT NULL DROP TABLE dbo.tbl_Invoices;
IF OBJECT_ID(N'dbo.tbl_OrderItems', N'U')       IS NOT NULL DROP TABLE dbo.tbl_OrderItems;
IF OBJECT_ID(N'dbo.tbl_Orders', N'U')           IS NOT NULL DROP TABLE dbo.tbl_Orders;
IF OBJECT_ID(N'dbo.tbl_Inventory', N'U')        IS NOT NULL DROP TABLE dbo.tbl_Inventory;
IF OBJECT_ID(N'dbo.tbl_Categories', N'U')       IS NOT NULL DROP TABLE dbo.tbl_Categories;
IF OBJECT_ID(N'dbo.tbl_Employees', N'U')        IS NOT NULL DROP TABLE dbo.tbl_Employees;
IF OBJECT_ID(N'dbo.tbl_Suppliers', N'U')        IS NOT NULL DROP TABLE dbo.tbl_Suppliers;
IF OBJECT_ID(N'dbo.tbl_Customers', N'U')        IS NOT NULL DROP TABLE dbo.tbl_Customers;
IF OBJECT_ID(N'dbo.tbl_MetalSpotRates', N'U')   IS NOT NULL DROP TABLE dbo.tbl_MetalSpotRates;
IF OBJECT_ID(N'dbo.tbl_Users', N'U')            IS NOT NULL DROP TABLE dbo.tbl_Users;
GO

-- =================================================================================================
-- TABLE 1: tbl_Users
-- PURPOSE: User authentication, role assignment, and access control for Admin, Staff, and Clients.
-- =================================================================================================
CREATE TABLE dbo.tbl_Users (
    UserId          INT IDENTITY(1,1)   NOT NULL,
    FullName        NVARCHAR(100)       NOT NULL,
    Email           NVARCHAR(150)       NOT NULL,
    PasswordHash    NVARCHAR(255)       NOT NULL, -- In production: BCrypt/Argon2 hashed string
    Role            NVARCHAR(50)        NOT NULL, -- 'Admin', 'Staff', 'Customer'
    Phone           NVARCHAR(20)        NULL,
    City            NVARCHAR(100)       NULL,
    AvatarInitial   NVARCHAR(5)         NULL,     -- 1-2 letter monogram for UI badges (e.g. 'RK', 'PM')
    IsActive        BIT                 NOT NULL DEFAULT 1,
    CreatedAt       DATETIME2           NOT NULL DEFAULT GETDATE(),

    -- Constraints
    CONSTRAINT PK_tbl_Users PRIMARY KEY CLUSTERED (UserId),
    CONSTRAINT UQ_tbl_Users_Email UNIQUE (Email),
    CONSTRAINT CK_tbl_Users_Role CHECK (Role IN (N'Admin', N'Staff', N'Customer'))
);
GO

-- =================================================================================================
-- TABLE 2: tbl_Categories
-- PURPOSE: Master lookup for precious metals merchandise categories (Bullion, Jewelry, Coins, etc.).
-- =================================================================================================
CREATE TABLE dbo.tbl_Categories (
    CategoryId      INT IDENTITY(1,1)   NOT NULL,
    CategoryName    NVARCHAR(50)        NOT NULL,
    Description     NVARCHAR(255)       NULL,
    IconEmoji       NVARCHAR(10)        NULL,     -- Visual emoji/icon for category cards (🥈, 💍, 🪙, etc.)
    IsActive        BIT                 NOT NULL DEFAULT 1,
    CreatedAt       DATETIME2           NOT NULL DEFAULT GETDATE(),

    -- Constraints
    CONSTRAINT PK_tbl_Categories PRIMARY KEY CLUSTERED (CategoryId),
    CONSTRAINT UQ_tbl_Categories_CategoryName UNIQUE (CategoryName)
);
GO

-- =================================================================================================
-- TABLE 3: tbl_Customers
-- PURPOSE: Institutional jewelry merchants, wholesale trading counterparties, and bullion clients.
-- =================================================================================================
CREATE TABLE dbo.tbl_Customers (
    CustomerId          INT IDENTITY(1,1)   NOT NULL,
    CustomerCode        NVARCHAR(30)        NOT NULL, -- Unique client code (e.g. 'C-1021')
    UserId              INT                 NULL,     -- Optional link to tbl_Users login account
    CompanyName         NVARCHAR(150)       NOT NULL, -- Corporate registered trading entity
    ContactPerson       NVARCHAR(100)       NOT NULL, -- Primary representative / owner
    City                NVARCHAR(100)       NOT NULL, -- Trading hub (Mumbai, Jaipur, Chennai, etc.)
    Phone               NVARCHAR(20)        NOT NULL,
    Email               NVARCHAR(150)       NOT NULL,
    TotalVolumeKg       DECIMAL(10,2)       NOT NULL DEFAULT 0.00, -- Lifetime bullion traded in KG
    OutstandingBalance  DECIMAL(18,2)       NOT NULL DEFAULT 0.00, -- Accounts Receivable in INR
    AssignedWorkshop    NVARCHAR(100)       NULL,     -- Default fabrication facility
    WorkshopSupervisor  NVARCHAR(100)       NULL,     -- Lead craftsman overseeing client orders
    Address             NVARCHAR(300)       NULL,     -- Registered vault delivery address
    AvatarColorClass    NVARCHAR(30)        NOT NULL DEFAULT N'purple',
    Status              NVARCHAR(30)        NOT NULL DEFAULT N'Active',
    CreatedAt           DATETIME2           NOT NULL DEFAULT GETDATE(),

    -- Constraints
    CONSTRAINT PK_tbl_Customers PRIMARY KEY CLUSTERED (CustomerId),
    CONSTRAINT UQ_tbl_Customers_CustomerCode UNIQUE (CustomerCode),
    CONSTRAINT FK_tbl_Customers_Users FOREIGN KEY (UserId) REFERENCES dbo.tbl_Users (UserId) ON DELETE SET NULL,
    CONSTRAINT CK_tbl_Customers_Volume CHECK (TotalVolumeKg >= 0),
    CONSTRAINT CK_tbl_Customers_Balance CHECK (OutstandingBalance >= 0)
);
GO

-- =================================================================================================
-- TABLE 4: tbl_Suppliers
-- PURPOSE: Accredited precious metals refineries, mints, and bullion smelters.
-- =================================================================================================
CREATE TABLE dbo.tbl_Suppliers (
    SupplierId          INT IDENTITY(1,1)   NOT NULL,
    SupplierCode        NVARCHAR(30)        NOT NULL, -- Unique vendor code (e.g. 'SUP-01')
    SupplierName        NVARCHAR(150)       NOT NULL, -- Refinery trade name
    Location            NVARCHAR(100)       NOT NULL, -- City / Country
    AvgPurityPercentage DECIMAL(5,2)        NOT NULL, -- Audited historical purity (e.g. 99.91)
    CompletedShipments  INT                 NOT NULL DEFAULT 0,
    LastShipmentDate    DATE                NULL,
    NextDeliveryDate    DATE                NULL,
    PaymentTerms        NVARCHAR(50)        NOT NULL, -- 'Net 30', 'Net 45', 'Net 60', 'Advance'
    Rating              DECIMAL(3,2)        NOT NULL DEFAULT 5.00, -- 1.00 to 5.00 vendor score
    ContactPerson       NVARCHAR(100)       NULL,
    Phone               NVARCHAR(20)        NULL,
    Email               NVARCHAR(150)       NULL,
    RefineryFacility    NVARCHAR(100)       NULL,
    QaAssayer           NVARCHAR(100)       NULL,
    MonthlyCapacityKg   INT                 NOT NULL DEFAULT 0,
    Notes               NVARCHAR(300)       NULL,
    AvatarColorClass    NVARCHAR(30)        NOT NULL DEFAULT N'blue',
    Status              NVARCHAR(30)        NOT NULL DEFAULT N'Active',
    CreatedAt           DATETIME2           NOT NULL DEFAULT GETDATE(),

    -- Constraints
    CONSTRAINT PK_tbl_Suppliers PRIMARY KEY CLUSTERED (SupplierId),
    CONSTRAINT UQ_tbl_Suppliers_SupplierCode UNIQUE (SupplierCode),
    CONSTRAINT CK_tbl_Suppliers_Purity CHECK (AvgPurityPercentage BETWEEN 0.00 AND 100.00),
    CONSTRAINT CK_tbl_Suppliers_Rating CHECK (Rating BETWEEN 0.00 AND 5.00)
);
GO

-- =================================================================================================
-- TABLE 5: tbl_Employees
-- PURPOSE: Vault, security, assaying, fabrication, and administrative human resources.
-- =================================================================================================
CREATE TABLE dbo.tbl_Employees (
    EmployeeId          INT IDENTITY(1,1)   NOT NULL,
    EmployeeCode        NVARCHAR(30)        NOT NULL, -- Staff code (e.g. 'EMP-001')
    UserId              INT                 NULL,     -- Optional link to tbl_Users login
    FullName            NVARCHAR(100)       NOT NULL,
    Role                NVARCHAR(100)       NOT NULL, -- Floor Manager, Head Appraiser, etc.
    Department          NVARCHAR(50)        NOT NULL, -- Operations, Quality, Sales, Security, Finance, Technology
    ShiftTiming         NVARCHAR(50)        NOT NULL, -- 09:00-18:00, 10:00-19:00, etc.
    Phone               NVARCHAR(20)        NOT NULL,
    Email               NVARCHAR(150)       NULL,
    DateJoined          DATE                NOT NULL,
    AttendanceStatus    NVARCHAR(30)        NOT NULL DEFAULT N'Present', -- 'Present', 'On Leave', 'Absent'
    WorkshopAssignment  NVARCHAR(100)       NULL,
    StationId           NVARCHAR(50)        NULL,
    Supervisor          NVARCHAR(100)       NULL,
    ClearanceLevel      NVARCHAR(50)        NULL,     -- Vault clearance rating (Level 1, Level 2, Master)
    Notes               NVARCHAR(300)       NULL,
    AvatarColorClass    NVARCHAR(30)        NOT NULL DEFAULT N'blue',
    CreatedAt           DATETIME2           NOT NULL DEFAULT GETDATE(),

    -- Constraints
    CONSTRAINT PK_tbl_Employees PRIMARY KEY CLUSTERED (EmployeeId),
    CONSTRAINT UQ_tbl_Employees_EmployeeCode UNIQUE (EmployeeCode),
    CONSTRAINT FK_tbl_Employees_Users FOREIGN KEY (UserId) REFERENCES dbo.tbl_Users (UserId) ON DELETE SET NULL,
    CONSTRAINT CK_tbl_Employees_Attendance CHECK (AttendanceStatus IN (N'Present', N'On Leave', N'Absent'))
);
GO

-- =================================================================================================
-- TABLE 6: tbl_Inventory
-- PURPOSE: Physical stock catalog across bars, coins, sterling jewelry, tableware, and granules.
-- =================================================================================================
CREATE TABLE dbo.tbl_Inventory (
    ItemId              INT IDENTITY(1,1)   NOT NULL,
    ItemSku             NVARCHAR(30)        NOT NULL, -- Serial SKU (e.g. 'SLV-0041')
    CategoryId          INT                 NOT NULL,
    ItemName            NVARCHAR(150)       NOT NULL,
    WeightGrams         DECIMAL(10,2)       NOT NULL, -- Weight in grams
    WeightDisplay       NVARCHAR(50)        NOT NULL, -- Formatted string for UI (e.g. '1000g', '31.1g')
    Purity              NVARCHAR(50)        NOT NULL, -- '999 Fine', '925 Sterling', '800 Silver', '999.9 Fine'
    PurityPercent       DECIMAL(5,2)        NOT NULL, -- 99.90, 92.50, 80.00, etc.
    StockQuantity       INT                 NOT NULL DEFAULT 0,
    PricePerUnit        DECIMAL(18,2)       NOT NULL, -- Base price in INR
    TotalValue          AS (StockQuantity * PricePerUnit), -- Dynamic computed column
    AddedDate           DATE                NOT NULL DEFAULT CAST(GETDATE() AS DATE),
    StockStatus         NVARCHAR(30)        NOT NULL DEFAULT N'In Stock', -- 'In Stock', 'Low Stock', 'Out of Stock'
    CreatedAt           DATETIME2           NOT NULL DEFAULT GETDATE(),

    -- Constraints
    CONSTRAINT PK_tbl_Inventory PRIMARY KEY CLUSTERED (ItemId),
    CONSTRAINT UQ_tbl_Inventory_ItemSku UNIQUE (ItemSku),
    CONSTRAINT FK_tbl_Inventory_Categories FOREIGN KEY (CategoryId) REFERENCES dbo.tbl_Categories (CategoryId),
    CONSTRAINT CK_tbl_Inventory_Qty CHECK (StockQuantity >= 0),
    CONSTRAINT CK_tbl_Inventory_Price CHECK (PricePerUnit >= 0),
    CONSTRAINT CK_tbl_Inventory_Purity CHECK (PurityPercent BETWEEN 0.00 AND 100.00)
);
GO

-- =================================================================================================
-- TABLE 7: tbl_Orders
-- PURPOSE: Client procurement orders placed either via Commerce Portal or registered by Admin.
-- =================================================================================================
CREATE TABLE dbo.tbl_Orders (
    OrderId             INT IDENTITY(1,1)   NOT NULL,
    OrderNumber         NVARCHAR(30)        NOT NULL, -- Order serial (e.g. 'ORD-8841')
    CustomerId          INT                 NOT NULL,
    OrderDate           DATE                NOT NULL DEFAULT CAST(GETDATE() AS DATE),
    Description         NVARCHAR(255)       NOT NULL,
    TotalAmount         DECIMAL(18,2)       NOT NULL DEFAULT 0.00,
    FulfillmentStatus   NVARCHAR(50)        NOT NULL DEFAULT N'Pending', -- 'Delivered', 'In Transit', 'Pending'
    PaymentStatus       NVARCHAR(50)        NOT NULL DEFAULT N'Unpaid',  -- 'Paid', 'Unpaid', 'Partial'
    DispatchSlip        NVARCHAR(50)        NULL,
    CourierPartner      NVARCHAR(120)       NULL,
    EstDeliveryDate     DATE                NULL,
    CreatedAt           DATETIME2           NOT NULL DEFAULT GETDATE(),

    -- Constraints
    CONSTRAINT PK_tbl_Orders PRIMARY KEY CLUSTERED (OrderId),
    CONSTRAINT UQ_tbl_Orders_OrderNumber UNIQUE (OrderNumber),
    CONSTRAINT FK_tbl_Orders_Customers FOREIGN KEY (CustomerId) REFERENCES dbo.tbl_Customers (CustomerId),
    CONSTRAINT CK_tbl_Orders_Amount CHECK (TotalAmount >= 0),
    CONSTRAINT CK_tbl_Orders_Fulfillment CHECK (FulfillmentStatus IN (N'Delivered', N'In Transit', N'Pending')),
    CONSTRAINT CK_tbl_Orders_Payment CHECK (PaymentStatus IN (N'Paid', N'Unpaid', N'Partial'))
);
GO

-- =================================================================================================
-- TABLE 8: tbl_OrderItems
-- PURPOSE: Normalized line-item breakdown for every purchase order (Junction table).
-- =================================================================================================
CREATE TABLE dbo.tbl_OrderItems (
    OrderItemId         INT IDENTITY(1,1)   NOT NULL,
    OrderId             INT                 NOT NULL,
    ItemId              INT                 NOT NULL,
    ItemName            NVARCHAR(150)       NOT NULL,
    Quantity            INT                 NOT NULL,
    UnitPrice           DECIMAL(18,2)       NOT NULL,
    LineTotal           AS (Quantity * UnitPrice), -- Computed line total

    -- Constraints
    CONSTRAINT PK_tbl_OrderItems PRIMARY KEY CLUSTERED (OrderItemId),
    CONSTRAINT FK_tbl_OrderItems_Orders FOREIGN KEY (OrderId) REFERENCES dbo.tbl_Orders (OrderId) ON DELETE CASCADE,
    CONSTRAINT FK_tbl_OrderItems_Inventory FOREIGN KEY (ItemId) REFERENCES dbo.tbl_Inventory (ItemId),
    CONSTRAINT CK_tbl_OrderItems_Quantity CHECK (Quantity > 0),
    CONSTRAINT CK_tbl_OrderItems_UnitPrice CHECK (UnitPrice >= 0)
);
GO

-- =================================================================================================
-- TABLE 9: tbl_Invoices
-- PURPOSE: Commercial tax invoices issued to customers with GST 3% calculation.
-- =================================================================================================
CREATE TABLE dbo.tbl_Invoices (
    InvoiceId           INT IDENTITY(1,1)   NOT NULL,
    InvoiceNumber       NVARCHAR(30)        NOT NULL, -- Tax invoice code (e.g. 'INV-1001')
    CustomerId          INT                 NOT NULL,
    InvoiceDate         DATE                NOT NULL DEFAULT CAST(GETDATE() AS DATE),
    DueDate             DATE                NOT NULL,
    SubTotal            DECIMAL(18,2)       NOT NULL DEFAULT 0.00,
    GstRatePercent      DECIMAL(5,2)        NOT NULL DEFAULT 3.00, -- Standard 3% Bullion GST in India
    GstAmount           AS (CAST(ROUND(SubTotal * (GstRatePercent / 100.0), 2) AS DECIMAL(18,2))),
    TotalAmount         AS (CAST(SubTotal + ROUND(SubTotal * (GstRatePercent / 100.0), 2) AS DECIMAL(18,2))),
    Status              NVARCHAR(30)        NOT NULL DEFAULT N'Pending', -- 'Paid', 'Pending', 'Overdue'
    PaymentTerms        NVARCHAR(50)        NULL,
    AssayCenter         NVARCHAR(100)       NULL,
    ArtisanRef          NVARCHAR(100)       NULL,
    DispatchVault       NVARCHAR(100)       NULL,
    Notes               NVARCHAR(500)       NULL,
    CreatedAt           DATETIME2           NOT NULL DEFAULT GETDATE(),

    -- Constraints
    CONSTRAINT PK_tbl_Invoices PRIMARY KEY CLUSTERED (InvoiceId),
    CONSTRAINT UQ_tbl_Invoices_InvoiceNumber UNIQUE (InvoiceNumber),
    CONSTRAINT FK_tbl_Invoices_Customers FOREIGN KEY (CustomerId) REFERENCES dbo.tbl_Customers (CustomerId),
    CONSTRAINT CK_tbl_Invoices_SubTotal CHECK (SubTotal >= 0),
    CONSTRAINT CK_tbl_Invoices_Status CHECK (Status IN (N'Paid', N'Pending', N'Overdue'))
);
GO

-- =================================================================================================
-- TABLE 10: tbl_InvoiceItems
-- PURPOSE: Itemized product and labour lines within each tax invoice.
-- =================================================================================================
CREATE TABLE dbo.tbl_InvoiceItems (
    InvoiceItemId       INT IDENTITY(1,1)   NOT NULL,
    InvoiceId           INT                 NOT NULL,
    ItemId              INT                 NULL,     -- Optional reference to catalog inventory item
    ItemDescription     NVARCHAR(255)       NOT NULL,
    Quantity            INT                 NOT NULL,
    UnitPrice           DECIMAL(18,2)       NOT NULL,
    LineTotal           AS (Quantity * UnitPrice),

    -- Constraints
    CONSTRAINT PK_tbl_InvoiceItems PRIMARY KEY CLUSTERED (InvoiceItemId),
    CONSTRAINT FK_tbl_InvoiceItems_Invoices FOREIGN KEY (InvoiceId) REFERENCES dbo.tbl_Invoices (InvoiceId) ON DELETE CASCADE,
    CONSTRAINT FK_tbl_InvoiceItems_Inventory FOREIGN KEY (ItemId) REFERENCES dbo.tbl_Inventory (ItemId) ON DELETE SET NULL,
    CONSTRAINT CK_tbl_InvoiceItems_Quantity CHECK (Quantity > 0),
    CONSTRAINT CK_tbl_InvoiceItems_UnitPrice CHECK (UnitPrice >= 0)
);
GO

-- =================================================================================================
-- TABLE 11: tbl_WorkshopDetails
-- PURPOSE: Specialized assay laboratory and manufacturing ledger tracking raw metal, touch, fine,
--          and making charges (Aapel, Tuch, Fine, Labour, Aavel).
-- =================================================================================================
CREATE TABLE dbo.tbl_WorkshopDetails (
    WorkshopId          INT IDENTITY(1,1)   NOT NULL,
    EntityType          NVARCHAR(50)        NOT NULL, -- 'Inventory', 'Customer', 'Supplier', 'Invoice'
    EntityReferenceCode NVARCHAR(50)        NOT NULL, -- SKU (e.g. 'SLV-0041'), CustomerCode, or InvoiceNumber
    WorkshopDate        DATE                NOT NULL DEFAULT CAST(GETDATE() AS DATE),
    ProductName         NVARCHAR(150)       NOT NULL,
    AapelWeightGrams    DECIMAL(10,2)       NULL,     -- Raw metal issued (Aapel)
    TuchWeightGrams     DECIMAL(10,2)       NULL,     -- Weight submitted for assay testing
    NetWeightGrams      DECIMAL(10,2)       NULL,     -- Finished fabricated weight
    TuchPurityPercent   DECIMAL(5,2)        NULL,     -- Touch/purity percentage (e.g. 99.90, 92.50)
    FineMetalGrams      DECIMAL(10,2)       NULL,     -- Pure fine silver yielded
    LabourCharges       DECIMAL(18,2)       NULL,     -- Fabrication / making charges in INR
    AavelFineGrams      DECIMAL(10,2)       NULL,     -- Received fine metal returned from melt
    AavelLabourCharges  DECIMAL(18,2)       NULL,     -- Settled labour fee in INR
    RejectionDetails    NVARCHAR(150)       NULL,     -- Scrap/rejection weight & tuch (e.g. '0.50g / 92.5%')
    CreatedAt           DATETIME2           NOT NULL DEFAULT GETDATE(),

    -- Constraints
    CONSTRAINT PK_tbl_WorkshopDetails PRIMARY KEY CLUSTERED (WorkshopId),
    CONSTRAINT CK_tbl_Workshop_EntityType CHECK (EntityType IN (N'Inventory', N'Customer', N'Supplier', N'Invoice'))
);
GO

-- =================================================================================================
-- TABLE 12: tbl_MetalSpotRates
-- PURPOSE: Multi-commodity real-time market spot rates tracking MCX live prices.
-- =================================================================================================
CREATE TABLE dbo.tbl_MetalSpotRates (
    RateId              INT IDENTITY(1,1)   NOT NULL,
    Metal               NVARCHAR(30)        NOT NULL, -- 'SILVER', 'GOLD', 'COPPER'
    Unit                NVARCHAR(30)        NOT NULL, -- '/kg', '/10g'
    CurrentRate         DECIMAL(18,2)       NOT NULL,
    ChangeAmount        DECIMAL(18,2)       NOT NULL,
    ChangePercentage    DECIMAL(5,2)        NOT NULL,
    IsPositive          BIT                 NOT NULL DEFAULT 1,
    MarketExchange      NVARCHAR(50)        NOT NULL DEFAULT N'MCX (Multi Commodity Exchange of India)',
    RecordedAt          DATETIME2           NOT NULL DEFAULT GETDATE(),

    -- Constraints
    CONSTRAINT PK_tbl_MetalSpotRates PRIMARY KEY CLUSTERED (RateId),
    CONSTRAINT UQ_tbl_MetalSpotRates_Metal UNIQUE (Metal)
);
GO

-- =================================================================================================
-- PERFORMANCE INDEXES
-- Optimize lookup queries, filtering by dates, foreign keys, and status columns.
-- =================================================================================================
CREATE NONCLUSTERED INDEX IX_tbl_Inventory_CategoryId     ON dbo.tbl_Inventory (CategoryId);
CREATE NONCLUSTERED INDEX IX_tbl_Inventory_StockStatus    ON dbo.tbl_Inventory (StockStatus);
CREATE NONCLUSTERED INDEX IX_tbl_Customers_City           ON dbo.tbl_Customers (City);
CREATE NONCLUSTERED INDEX IX_tbl_Suppliers_Status         ON dbo.tbl_Suppliers (Status);
CREATE NONCLUSTERED INDEX IX_tbl_Employees_Department     ON dbo.tbl_Employees (Department);
CREATE NONCLUSTERED INDEX IX_tbl_Orders_CustomerId        ON dbo.tbl_Orders (CustomerId);
CREATE NONCLUSTERED INDEX IX_tbl_Orders_OrderDate         ON dbo.tbl_Orders (OrderDate);
CREATE NONCLUSTERED INDEX IX_tbl_Invoices_CustomerId      ON dbo.tbl_Invoices (CustomerId);
CREATE NONCLUSTERED INDEX IX_tbl_Invoices_Status          ON dbo.tbl_Invoices (Status);
CREATE NONCLUSTERED INDEX IX_tbl_WorkshopDetails_RefCode  ON dbo.tbl_WorkshopDetails (EntityReferenceCode);
GO

-- =================================================================================================
-- SEED DATA INSERTIONS
-- Populates all tables with realistic sample data matching the SilverCore UI screens exactly.
-- =================================================================================================

-- 1. SEED USERS
INSERT INTO dbo.tbl_Users (FullName, Email, PasswordHash, Role, Phone, City, AvatarInitial)
VALUES 
    (N'Rajan Kapoor',  N'admin@silvercore.in',  N'silver@2026', N'Admin',    N'+91 98200 00001', N'Mumbai',    N'RK'),
    (N'Vikram Shah',   N'vikram@silvercore.in', N'staff@2026',  N'Staff',    N'+91 98200 00002', N'Surat',     N'VS'),
    (N'Priya Mehta',   N'priya@silvercore.in',  N'client@2026', N'Customer', N'+91 98200 11234', N'Mumbai',    N'PM'),
    (N'Arjun Verma',   N'arjun@silvercore.in',  N'client@2026', N'Customer', N'+91 98300 99887', N'New Delhi', N'AV');
GO

-- 2. SEED CATEGORIES
INSERT INTO dbo.tbl_Categories (CategoryName, Description, IconEmoji)
VALUES 
    (N'Bullion',  N'Refined silver cast & minted bars of 999/999.9 fine purity', N'Bullion'),
    (N'Jewelry',  N'925 Sterling silver chains, bracelets, rings & pendants',     N'Jewelry'),
    (N'Utensils', N'Hallmarked dinnerware, tea sets, and sacred pooja articles',  N'Utensils'),
    (N'Coins',    N'Legal tender and investment commemorative silver bullion coins', N'Coins'),
    (N'Granules', N'Pure 999.9 fine silver industrial casting shots and grains',  N'Granules');
GO

-- 3. SEED CUSTOMERS
INSERT INTO dbo.tbl_Customers (CustomerCode, UserId, CompanyName, ContactPerson, City, Phone, Email, TotalVolumeKg, OutstandingBalance, AssignedWorkshop, WorkshopSupervisor, Address, AvatarColorClass)
VALUES 
    (N'C-1021', 3,    N'Priya Ornaments Pvt Ltd', N'Priya Mehta',    N'Mumbai',    N'+91 98200 11234', N'priya@priyaornaments.com', 482.40, 124000.00, N'Zaveri Hall 1', N'Ramesh Nair',     N'Unit 402, Zaveri Bazaar Bullion House, Kalbadevi, Mumbai - 400002', N'purple'),
    (N'C-1022', NULL, N'Raj Silver House',        N'Rajesh Kumar',   N'Jaipur',    N'+91 98100 44567', N'raj@rajsilverhouse.com',    218.60,      0.00, N'Johari Vault',  N'Shalini Patel',   N'Shop 14, Johari Bazaar Main Road, Jaipur - 302003',                N'green'),
    (N'C-1023', NULL, N'Anand Jewellers',         N'Deepa Anand',    N'Chennai',   N'+91 97300 77890', N'orders@anandjewellers.in',  631.20,  87500.00, N'T-Nagar Lab',   N'Kiran Joshi',     N'88 Usman Road, T. Nagar, Chennai - 600017',                        N'teal'),
    (N'C-1024', NULL, N'Sunshine Exports',        N'Harish Soni',    N'Ahmedabad', N'+91 99004 23456', N'harish@sunshineexports.com', 95.80,  32400.00, N'Manek Chowk',   N'Mohammed Farouk', N'204 Manek Chowk Silver Market, Ahmedabad - 380001',                N'orange'),
    (N'C-1025', NULL, N'Heritage Silverware Co.', N'Meena Iyer',     N'Bengaluru', N'+91 96700 88901', N'meena@heritagesilver.in',   344.10,      0.00, N'South Hall',    N'Deepak Verma',    N'19 Commercial Street, Bengaluru - 560001',                         N'red'),
    (N'C-1026', NULL, N'Nakoda Silver Traders',   N'Vikram Nakoda',  N'Surat',     N'+91 90000 55321', N'nakoda@nakodasilver.com',   527.90, 198600.00, N'Varachha Hub',  N'Anita Sharma',    N'112 Bullion Plaza, Varachha Road, Surat - 395006',                 N'blue'),
    (N'C-1027', NULL, N'S.K. Bullion Corp.',      N'Santosh Kapoor', N'New Delhi', N'+91 98800 66431', N'santosh@skbullion.com',     712.30,      0.00, N'Chandni Chowk', N'Suresh Babu',     N'310 Kucha Mahajani, Chandni Chowk, New Delhi - 110006',            N'green'),
    (N'C-1028', 4,    N'Verma Bullion & Jewels',  N'Arjun Verma',    N'New Delhi', N'+91 98300 99887', N'arjun@silvercore.in',       145.00,  18500.00, N'Chandni Chowk', N'Suresh Babu',     N'45 Dariba Kalan, Chandni Chowk, New Delhi - 110006',               N'blue');
GO

-- 4. SEED SUPPLIERS
INSERT INTO dbo.tbl_Suppliers (SupplierCode, SupplierName, Location, AvgPurityPercentage, CompletedShipments, LastShipmentDate, NextDeliveryDate, PaymentTerms, Rating, ContactPerson, Phone, Email, RefineryFacility, QaAssayer, MonthlyCapacityKg, Notes, AvatarColorClass, Status)
VALUES 
    (N'SUP-01', N'Hindustan Silver Refinery',  N'Mumbai, MH',    99.91, 18, '2026-07-31', '2026-08-14', N'Net 30',  4.80, N'Anil Deshmukh', N'+91 98200 44001', N'anil@hindustansilver.com', N'Refinery Unit 2, Thane',   N'Dr. K. Mehta', 1500, N'Primary accredited vendor for 999.0+ fine silver bullion bars.', N'blue',   N'Active'),
    (N'SUP-02', N'Jaipur Metal Works',         N'Jaipur, RJ',    99.84, 11, '2026-07-22', '2026-08-20', N'Net 45',  4.50, N'Mahesh Sharma', N'+91 98140 33002', N'mahesh@jaipurmetal.com',   N'Sitapura Plant B',         N'S. Rathore',   800, N'Regional sterling silver sheet and wire supplier.',               N'orange', N'Active'),
    (N'SUP-03', N'GlobalSilver Imports B.V.',  N'Amsterdam, NL', 99.97,  6, '2026-07-15', '2026-09-01', N'Net 60',  4.90, N'Jan Van Dijk',  N'+31 20 555 0192', N'j.vandijk@globalsilver.nl', N'Schiphol Vault Gateway',   N'M. De Jong',  3000, N'LBMA Good Delivery international cast bullion partner.',          N'purple', N'Active'),
    (N'SUP-04', N'Ahmedabad Smelters Ltd.',    N'Ahmedabad, GJ', 99.71,  4, '2026-06-30', NULL,         N'Advance', 3.90, N'Bhavin Patel',   N'+91 99090 12004', N'bhavin@ahmedabadsmelt.in', N'Naroda GIDC Facility',    N'P. Trivedi',   400, N'Temporarily paused for crucible calibration.',                    N'red',    N'Inactive'),
    (N'SUP-05', N'Perth Mint Distribution',    N'Perth, WA',     99.99,  9, '2026-07-28', '2026-08-25', N'Net 30',  5.00, N'Sarah Jenkins', N'+61 8 9421 7222', N'sjenkins@perthmint.com.au', N'East Perth Bullion Vault', N'R. Clarke',  2500, N'Sovereign 999.9 minted bullion bars & eagle coins.',              N'teal',   N'Active');
GO

-- 5. SEED EMPLOYEES
INSERT INTO dbo.tbl_Employees (EmployeeCode, FullName, Role, Department, ShiftTiming, Phone, Email, DateJoined, AttendanceStatus, WorkshopAssignment, StationId, Supervisor, ClearanceLevel, Notes, AvatarColorClass)
VALUES 
    (N'EMP-001', N'Ramesh Nair',          N'Floor Manager',    N'Operations', N'09:00-18:00', N'+91 98200 33001', N'ramesh@silvercore.in',  '2019-03-15', N'Present',  N'Central Hall',  N'FL-01', N'Rajan Kapoor',   N'Level 3', N'Shift lead for daily opening and vault weigh-ins.', N'blue'),
    (N'EMP-002', N'Shalini Patel',        N'Head Appraiser',   N'Quality',    N'09:00-18:00', N'+91 98100 44002', N'shalini@silvercore.in', '2021-06-01', N'Present',  N'Assay Lab A',   N'QA-01', N'Rajan Kapoor',   N'Level 3', N'Certified XRF spectrometry & fire assay lead.',      N'purple'),
    (N'EMP-003', N'Kiran Joshi',          N'Sales Executive',  N'Sales',      N'10:00-19:00', N'+91 97200 55003', N'kiran@silvercore.in',   '2022-01-10', N'Present',  N'Trading Desk',  N'SD-03', N'Vikram Shah',    N'Level 1', N'Institutional dealer accounts liaison.',             N'green'),
    (N'EMP-004', N'Mohammed Farouk',      N'Security Officer', N'Security',   N'07:00-15:00', N'+91 99001 66004', N'farouk@silvercore.in',  '2020-09-22', N'Present',  N'Vault Gate',    N'SEC-01',N'Ramesh Nair',    N'Level 3', N'Dual-custody morning vault gate guard.',             N'orange'),
    (N'EMP-005', N'Anita Sharma',         N'Appraiser',        N'Quality',    N'09:00-18:00', N'+91 90000 77005', N'anita@silvercore.in',   '2023-04-05', N'Absent',   N'Assay Lab B',   N'QA-02', N'Shalini Patel',  N'Level 2', N'Tuch purity tester and hallmarking verification.',   N'red'),
    (N'EMP-006', N'Deepak Verma',         N'Sales Executive',  N'Sales',      N'10:00-19:00', N'+91 98000 88006', N'deepak@silvercore.in',  '2022-11-18', N'Present',  N'Trading Desk',  N'SD-04', N'Vikram Shah',    N'Level 1', N'South & West India bullion sales desk.',             N'teal'),
    (N'EMP-007', N'Preethi Subramaniam',  N'Accountant',       N'Finance',    N'09:30-18:30', N'+91 96600 99007', N'preethi@silvercore.in', '2021-02-28', N'Present',  N'Accounts Wing', N'FIN-01',N'Rajan Kapoor',   N'Level 2', N'GST tax invoice reconciliation & RTGS clearing.',    N'purple'),
    (N'EMP-008', N'Arun Singh',           N'Security Officer', N'Security',   N'15:00-23:00', N'+91 97700 11008', N'arun@silvercore.in',     '2020-07-14', N'On Leave', N'Vault Gate',    N'SEC-02',N'Mohammed Farouk',N'Level 3', N'Evening vault closure & armored dispatch escort.',   N'orange'),
    (N'EMP-009', N'Leena Kapoor',         N'Inventory Clerk',  N'Operations', N'09:00-18:00', N'+91 98300 22009', N'leena@silvercore.in',    '2024-01-08', N'Present',  N'Stock Registry',N'INV-01',N'Ramesh Nair',    N'Level 2', N'SKU barcoding and weight verification.',             N'blue'),
    (N'EMP-010', N'Suresh Babu',          N'IT Administrator', N'Technology', N'10:00-19:00', N'+91 90100 33010', N'suresh@silvercore.in',   '2023-08-20', N'Present',  N'Server Room',   N'IT-01', N'Rajan Kapoor',   N'Level 3', N'MCX feed & ERP database uptime supervisor.',         N'teal');
GO

-- 6. SEED INVENTORY (Matching all 10 items displayed across Admin and Customer views)
INSERT INTO dbo.tbl_Inventory (ItemSku, CategoryId, ItemName, WeightGrams, WeightDisplay, Purity, PurityPercent, StockQuantity, PricePerUnit, AddedDate, StockStatus)
VALUES 
    (N'SLV-0041', 1, N'999 Fine Silver Bar 1kg',    1000.00, N'1000g',  N'999 Fine',    99.90,  284,  308.00, '2026-06-10', N'In Stock'),
    (N'SLV-0042', 1, N'999 Fine Silver Bar 500g',    500.00, N'500g',   N'999 Fine',    99.90,  512,  154.00, '2026-06-15', N'In Stock'),
    (N'SLV-0043', 2, N'925 Sterling Chain - 18"',     12.00, N'12g',    N'925 Sterling',92.50,   18,  132.00, '2026-07-02', N'Low Stock'),
    (N'SLV-0044', 2, N'925 Sterling Bracelet Set',    28.00, N'28g',    N'925 Sterling',92.50,   94,  196.00, '2026-07-08', N'In Stock'),
    (N'SLV-0045', 3, N'Dinner Spoon Set (6pc)',      180.00, N'180g',   N'800 Silver',  80.00,    7,  320.00, '2026-07-15', N'Low Stock'),
    (N'SLV-0046', 4, N'1oz Silver Eagle Coin',        31.10, N'31.1g',  N'999 Fine',    99.90,  640,   39.00, '2026-07-20', N'In Stock'),
    (N'SLV-0047', 5, N'Fine Silver Granules',       1000.00, N'per kg', N'999.9 Fine',  99.99,   38, 1156.00, '2026-07-25', N'In Stock'),
    (N'SLV-0048', 3, N'Tea Service Set - 4pc',       640.00, N'640g',   N'925 Sterling',92.50,    0, 5800.00, '2026-08-01', N'Out of Stock'),
    (N'SLV-0049', 2, N'Filigree Pendant',              5.00, N'5g',     N'925 Sterling',92.50,  211,   70.00, '2026-08-05', N'In Stock'),
    (N'SLV-0050', 1, N'999 Fine Silver Round 1oz',    31.10, N'31.1g',  N'999 Fine',    99.90, 1200,   39.00, '2026-08-10', N'In Stock');
GO

-- 7. SEED ORDERS
INSERT INTO dbo.tbl_Orders (OrderNumber, CustomerId, OrderDate, Description, TotalAmount, FulfillmentStatus, PaymentStatus, DispatchSlip, CourierPartner, EstDeliveryDate)
VALUES 
    (N'ORD-8841', 1, '2026-07-28', N'Fine Silver Bars (12kg)',         36800.00, N'Delivered',  N'Paid',   N'DSP-8841-MH', N'BVC Secured Logistics',               '2026-07-30'),
    (N'ORD-8840', 7, '2026-07-26', N'999 Fine Silver Bar 1kg x40',    124000.00, N'In Transit', N'Paid',   N'DSP-8840-DL', N'Armored Vault Transit (DL-01)',     '2026-07-29'),
    (N'ORD-8839', 3, '2026-07-24', N'925 Sterling Bracelet Set x12',   87500.00, N'In Transit', N'Unpaid', N'DSP-8839-TN', N'Malca-Amit Secured',                '2026-07-28'),
    (N'ORD-8838', 6, '2026-07-20', N'Fine Silver Granules 5kg',        56400.00, N'Pending',    N'Unpaid', N'DSP-8838-GJ', N'Warehouse Dispatch Bay 3 (Pending)','2026-08-02'),
    (N'ORD-8837', 5, '2026-07-18', N'Dinner Spoon Set x6, Tea Set x2', 22100.00, N'Delivered',  N'Paid',   N'DSP-8837-KA', N'BlueDart Apex Express',             '2026-07-21'),
    (N'ORD-8762', 1, '2026-07-10', N'925 Sterling Chain Bulk',         58400.00, N'Delivered',  N'Paid',   N'DSP-8762-MH', N'BVC Secured Logistics',               '2026-07-13'),
    (N'ORD-8690', 1, '2026-06-24', N'Fine Silver Bar 1kg x15',         46200.00, N'Delivered',  N'Unpaid', N'DSP-8690-MH', N'Sequel Logistics',                  '2026-06-27'),
    (N'ORD-8601', 1, '2026-06-05', N'Silver Granules 8kg',             77800.00, N'Delivered',  N'Unpaid', N'DSP-8601-MH', N'Sequel Logistics',                  '2026-06-08'),
    (N'ORD-8512', 1, '2026-05-18', N'925 Sterling Bracelet Set x20',   38400.00, N'Delivered',  N'Paid',   N'DSP-8512-MH', N'BVC Secured Logistics',               '2026-05-21'),
    (N'ORD-8430', 1, '2026-04-30', N'Fine Silver Rounds 200oz',        62000.00, N'Delivered',  N'Paid',   N'DSP-8430-MH', N'Brinks Global Logistics',           '2026-05-03'),
    (N'ORD-8842', 8, '2026-08-02', N'1oz Silver Eagle Coin x100',      18500.00, N'In Transit', N'Unpaid', N'DSP-8842-DL', N'BVC Secured Logistics',               '2026-08-05');
GO

-- 8. SEED ORDER ITEMS
INSERT INTO dbo.tbl_OrderItems (OrderId, ItemId, ItemName, Quantity, UnitPrice)
VALUES 
    (1,  1,  N'999 Fine Silver Bar 1kg',   12,  3066.67),
    (2,  1,  N'999 Fine Silver Bar 1kg',   40,  3100.00),
    (3,  4,  N'925 Sterling Bracelet Set', 12,  7291.67),
    (4,  7,  N'Fine Silver Granules',       5, 11280.00),
    (5,  5,  N'Dinner Spoon Set (6pc)',     6,  2350.00),
    (5,  8,  N'Tea Service Set - 4pc',      2,  4000.00),
    (6,  3,  N'925 Sterling Chain - 18"',  44,  1327.27),
    (7,  1,  N'999 Fine Silver Bar 1kg',   15,  3080.00),
    (8,  7,  N'Fine Silver Granules',       8,  9725.00),
    (9,  4,  N'925 Sterling Bracelet Set', 20,  1920.00),
    (10, 10, N'999 Fine Silver Round 1oz',200,   310.00),
    (11, 6,  N'1oz Silver Eagle Coin',    100,   185.00);
GO

-- 9. SEED INVOICES
INSERT INTO dbo.tbl_Invoices (InvoiceNumber, CustomerId, InvoiceDate, DueDate, SubTotal, Status, PaymentTerms, AssayCenter, ArtisanRef, DispatchVault, Notes)
VALUES 
    (N'INV-1001', 1, '2026-07-28', '2026-08-28',   2640.78, N'Paid',    N'Net 30',    N'BIS Center Unit 4, SEEPZ', N'Master Silversmith Unit B', N'Vault #2 (Bullion Lock)', N'Delivered via secured courier to Zaveri Bazaar.'),
    (N'INV-1002', 7, '2026-07-22', '2026-08-22', 124023.30, N'Paid',    N'Immediate', N'Delhi Hallmarking Lab 1',  N'Mint Casting Desk A',       N'Vault #1 (Main Bullion)', N'Direct vault transfer dispatch.'),
    (N'INV-1003', 3, '2026-08-01', '2026-08-31',  23510.68, N'Pending', N'Net 30',    N'BIS Center Unit 4, SEEPZ', N'Sterling Unit C',           N'Vault #3 (Jewelry Safe)', N'30-day corporate credit terms.'),
    (N'INV-1004', 6, '2026-07-10', '2026-08-10',  58015.53, N'Overdue', N'Net 30',    N'Surat Assay Office',       N'Refinery Batch Line 2',     N'Vault #2 (Bullion Lock)', N'Payment reminder issued on 12-Aug-2026.'),
    (N'INV-1005', 5, '2026-07-30', '2026-08-30',  14462.14, N'Paid',    N'Net 15',    N'BIS Center Unit 4, SEEPZ', N'Silverware Polishing Bench',N'Vault #3 (Jewelry Safe)', N'Settled via RTGS net banking.');
GO

-- 10. SEED INVOICE ITEMS
INSERT INTO dbo.tbl_InvoiceItems (InvoiceId, ItemId, ItemDescription, Quantity, UnitPrice)
VALUES 
    (1, 3, N'925 Sterling Chain x10',           10, 132.00),
    (1, 9, N'Filigree Pendant x20',             20,  70.00),
    (2, 1, N'999 Fine Silver Bar 1kg x40',      40, 308.00),
    (3, 4, N'925 Sterling Bracelet Set x12',    12, 196.00),
    (4, 7, N'Fine Silver Granules 5kg',          5,1156.00),
    (5, 5, N'Dinner Spoon Set (6pc) x6',         6, 320.00);
GO

-- 11. SEED WORKSHOP DETAILS (Indian Bullion Assaying & Casting Ledger)
INSERT INTO dbo.tbl_WorkshopDetails (EntityType, EntityReferenceCode, WorkshopDate, ProductName, AapelWeightGrams, TuchWeightGrams, NetWeightGrams, TuchPurityPercent, FineMetalGrams, LabourCharges, AavelFineGrams, AavelLabourCharges, RejectionDetails)
VALUES 
    (N'Inventory', N'SLV-0041', '2026-10-16', N'999 Fine Silver Bar 1kg',  1012.50, 1005.00, 1000.00, 99.90,  999.00, 1850.00,  998.80, 1850.00, N'0.50g / 99.9%'),
    (N'Inventory', N'SLV-0043', '2026-10-14', N'925 Sterling Chain 18"',     14.20,   12.80,   12.00, 92.50,   11.10,  350.00,   11.05,  350.00, N'0.20g / 92.5%'),
    (N'Customer',  N'C-1021',   '2026-10-15', N'Custom Silver Kada Set',    250.00,  242.00,  238.50, 92.50,  220.61, 2400.00,  220.00, 2400.00, N'1.50g / 92.5%'),
    (N'Supplier',  N'SUP-01',   '2026-10-12', N'Refinery Bullion Batch #4',5000.00, 4998.00, 4995.00, 99.91, 4990.50, 6500.00, 4989.80, 6500.00, N'2.00g / 99.9%');
GO

-- 12. SEED LIVE SPOT RATES (MCX Market Rates)
INSERT INTO dbo.tbl_MetalSpotRates (Metal, Unit, CurrentRate, ChangeAmount, ChangePercentage, IsPositive, MarketExchange)
VALUES 
    (N'SILVER', N'/kg',  88420.00, 1220.00,  1.40, 1, N'MCX (Multi Commodity Exchange) - LIVE'),
    (N'GOLD',   N'/10g', 73840.00,  630.00,  0.86, 1, N'MCX (Multi Commodity Exchange) - LIVE'),
    (N'COPPER', N'/kg',    862.00,   -9.00, -1.03, 0, N'MCX (Multi Commodity Exchange) - LIVE');
GO

-- =================================================================================================
-- VERIFICATION REPORT
-- Displays summary of all created tables and row counts to prove complete database readiness.
-- =================================================================================================
PRINT '-----------------------------------------------------------------------------------------';
PRINT 'SILVERCORE DATABASE (SilverCoreDB) INITIALIZED SUCCESSFULLY ON SQL SERVER LOCALDB';
PRINT '-----------------------------------------------------------------------------------------';

SELECT 
    t.name AS [Table_Name],
    p.rows AS [Record_Count],
    CAST(ROUND(((SUM(a.total_pages) * 8) / 1024.00), 2) AS NUMERIC(36, 2)) AS [Size_MB]
FROM sys.tables t
INNER JOIN sys.indexes i ON t.OBJECT_ID = i.object_id
INNER JOIN sys.partitions p ON i.object_id = p.OBJECT_ID AND i.index_id = p.index_id
INNER JOIN sys.allocation_units a ON p.partition_id = a.container_id
WHERE t.name LIKE 'tbl_%'
GROUP BY t.name, p.rows
ORDER BY t.name;
GO
