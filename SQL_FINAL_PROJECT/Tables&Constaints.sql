create database StoreControlDB --Database creating

--schemas creating

create schema Sales
create schema Inventory
create schema Hr
create schema Management
create schema Marketing

--tables creating

create table Sales.Customers
(
    CustomerID int identity(1,1) primary key,
    FirstName nvarchar(50) NOT NULL,
    LastName nvarchar((50) NOT NULL,
    Gender nvarchar((10),
    BirthDate date,
    Email nvarchar((100),
    Phone nvarchar((20),
    City nvarchar((50),
    Address nvarchar((200),
    RegistrationDate datetime NOT NULL default getdate(),
    CustomerStatus nvarchar((20) NOT NULL default 'Active'
);

--email can be unique
create unique index UQ_Customers_Email
on Sales.Customers(Email)
where Email IS NOT NULL; 

create table Management.Branches
(
    BranchID int identity(1,1) primary key,
    BranchName nvarchar(100) not null,
    City nvarchar(50) not null,
    Address nvarchar(200),
    OpenDate date,
    BranchStatus nvarchar(20) not null default 'Active'
);

create table HR.Employees
(
    EmployeeID int identity(1,1) primary key,
    FirstName nvarchar(50) not null,
    LastName nvarchar(50) not null,
    PositionTitle nvarchar(50), --vezife
    BranchID int not null,
    HireDate date,
    Salary decimal(10,2) not null,
    Email nvarchar(100),
    Phone nvarchar(20),
    EmployeeStatus nvarchar(20) not null default 'Active',

    constraint FK_Employees_Branches
        foreign key (BranchID)
        references Management.Branches(BranchID),  --ishcileri filiallara baglayiriq

    constraint CK_Employees_Salary
        check (Salary >= 0) --maash menfi olmasin
);

create table Inventory.Categories
(
    CategoryID int identity(1,1) primary key,
    CategoryName nvarchar(100) not null,
    CategoryDescription nvarchar(255),
    ParentCategoryID int null,

    constraint FK_Categories_ParentCategory
        foreign key (ParentCategoryID)
        references Inventory.Categories(CategoryID)   --alt kategoriyalar ucun
);

create table Management.Suppliers
(
    SupplierID int identity(1,1) primary key,
    SupplierName nvarchar(100) not null,
    ContactPerson nvarchar(100),
    Phone nvarchar(20),
    Email nvarchar(100),
    City nvarchar(50),
    Address nvarchar(200),
    SupplierStatus nvarchar(20) not null default 'Active'
);

create table Inventory.Products
(
    ProductID int identity(1,1) primary key,
    ProductCode nvarchar(30) not null unique,
    ProductName nvarchar(100) not null,
    CategoryID int not null,
    SupplierID int not null,
    UnitPrice decimal(10,2) not null,
    CostPrice decimal(10,2) not null,
    UnitsInStock int not null default 0, --ilkin stok 0 yazilsin elave edilende artsin
    ReorderLevel int not null,
    Weight decimal(10,2),
    Color nvarchar(30),
    Size nvarchar(20),
    CreatedDate datetime not null default getdate(),
    ProductStatus nvarchar(20) not null default 'Active',

    constraint FK_Products_Categories
        foreign key (CategoryID)
        references Inventory.Categories(CategoryID),

    constraint FK_Products_Suppliers
        foreign key (SupplierID)
        references Management.Suppliers(SupplierID),

    constraint CK_Products_UnitPrice
        check (UnitPrice > 0),

    constraint CK_Products_CostPrice
        check (CostPrice > 0),

    constraint CK_Products_UnitsInStock
        check (UnitsInStock >= 0),

    constraint CK_Products_ReorderLevel
        check (ReorderLevel >= 0) --mehsulun menfiye dusmesine icaze vermir
);

create table Marketing.Campaigns
(
    CampaignID int identity(1,1) primary key,
    CampaignName nvarchar(100) not null,
    DiscountPercent decimal(5,2) not null,
    StartDate date not null,
    EndDate date not null,
    CampaignStatus nvarchar(20) not null default 'Active',

    constraint CK_Campaigns_DiscountPercent
        check (DiscountPercent between 0 and 100), --endirim 0 - 100 arasinda olmalidir 

    constraint CK_Campaigns_Dates
        check (StartDate <= EndDate) --kampaniya tarix araligi
);

create table Sales.Orders
(
    OrderID int identity(1,1) primary key,
    OrderNumber nvarchar(30) not null unique,
    CustomerID int not null,
    EmployeeID int not null,
    BranchID int not null,
    OrderDate datetime not null default getdate(),
    RequiredDate date not null,
    ShippedDate date,
    OrderStatus nvarchar(20) not null default 'Pending',
    CampaignID int,
    Notes nvarchar(255),

    constraint FK_Orders_Customers
        foreign key (CustomerID)
        references Sales.Customers(CustomerID),

    constraint FK_Orders_Employees
        foreign key (EmployeeID)
        references HR.Employees(EmployeeID),

    constraint FK_Orders_Branches
        foreign key (BranchID)
        references Management.Branches(BranchID),

    constraint FK_Orders_Campaigns
        foreign key (CampaignID)
        references Marketing.Campaigns(CampaignID),

    constraint CK_Orders_OrderStatus
        check (OrderStatus in ('Pending', 'Completed', 'Cancelled')),

    constraint CK_Orders_RequiredDate
        check (RequiredDate >= OrderDate),

    constraint CK_Orders_ShippedDate
        check (ShippedDate is null or ShippedDate >= OrderDate)
);

create table Sales.OrderDetails
(
    OrderDetailID int identity(1,1) primary key,
    OrderID int not null,
    ProductID int not null,
    Quantity int not null,
    UnitPrice decimal(10,2) not null,
    DiscountPercent decimal(5,2) not null,
    LineTotal as
    (
        cast(
            Quantity * UnitPrice *
            (1 - DiscountPercent / 100.0)
            as decimal(12,2)
        )
    ),

    constraint FK_OrderDetails_Orders
        foreign key (OrderID)
        references Sales.Orders(OrderID),

    constraint FK_OrderDetails_Products
        foreign key (ProductID)
        references Inventory.Products(ProductID),

    constraint CK_OrderDetails_Quantity
        check (Quantity > 0),

    constraint CK_OrderDetails_UnitPrice
        check (UnitPrice > 0),

    constraint CK_OrderDetails_DiscountPercent
        check (DiscountPercent between 0 and 100),

    constraint UQ_OrderDetails_Order_Product
        unique (OrderID, ProductID)
);

create table Sales.Payments
(
    PaymentID int identity(1,1) primary key,
    OrderID int not null,
    PaymentDate datetime not null,
    Amount decimal(12,2) not null,
    PaymentMethod nvarchar(20) not null,
    PaymentStatus nvarchar(20) not null,
    TransactionReference nvarchar(100),

    constraint FK_Payments_Orders
        foreign key (OrderID)
        references Sales.Orders(OrderID),

    constraint CK_Payments_Amount
        check (Amount > 0),

    constraint CK_Payments_PaymentMethod
        check (PaymentMethod in ('Cash', 'Card', 'Transfer')),

    constraint CK_Payments_PaymentStatus
        check (PaymentStatus in ('Paid', 'Pending', 'Failed'))
);

create table Inventory.StockMovements
(
    MovementID int identity(1,1) primary key,
    ProductID int not null,
    BranchID int not null,
    MovementType nvarchar(20) not null,
    Quantity int not null,
    MovementDate datetime not null,
    ReferenceType nvarchar(30),
    ReferenceID int,
    Note nvarchar(255),

    constraint FK_StockMovements_Products
        foreign key (ProductID)
        references Inventory.Products(ProductID),

    constraint FK_StockMovements_Branches
        foreign key (BranchID)
        references Management.Branches(BranchID),

    constraint CK_StockMovements_MovementType
        check (MovementType in ('IN', 'OUT', 'RETURN', 'ADJUSTMENT')),

    constraint CK_StockMovements_Quantity
        check (Quantity > 0)
);

create table Sales.Returns
(
    ReturnID int identity(1,1) primary key,
    OrderID int not null,
    ProductID int not null,
    ReturnDate datetime not null,
    ReturnQuantity int not null,
    ReturnReason nvarchar(255),
    RefundAmount decimal(12,2) not null,
    ReturnStatus nvarchar(20) not null,

    constraint FK_Returns_Orders
        foreign key (OrderID)
        references Sales.Orders(OrderID),

    constraint FK_Returns_Products
        foreign key (ProductID)
        references Inventory.Products(ProductID),

    constraint CK_Returns_ReturnQuantity
        check (ReturnQuantity > 0),

    constraint CK_Returns_RefundAmount
        check (RefundAmount >= 0),

    constraint CK_Returns_ReturnStatus
        check (ReturnStatus in ('Approved', 'Rejected', 'Pending'))
);


