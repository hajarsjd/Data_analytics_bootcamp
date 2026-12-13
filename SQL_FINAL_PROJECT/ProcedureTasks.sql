
---------------------------------------------------PROCEDURE tapşırıqları--------------------------------------------------------

/*Procedure Task 1 — Yeni müştəri əlavə etmə proseduru
• Elə bir stored procedure yarat ki:
• yeni müştəri məlumatlarını parametr kimi qəbul etsin
• ad, soyad, cins, doğum tarixi, email, telefon, şəhər və ünvan alsın
• qeydiyyat tarixini avtomatik əlavə etsin
• müştərini aktiv status ilə sistemə daxil etsin
• Parametrlər:
• FirstName
• LastName
• Gender
• BirthDate
• Email
• Phone
• City
• Address
• İstifadə olunacaq mövzular:
PROCEDURE, PARAMETERS, INSERT LOGIC
--Email təkrarını yoxla. CustomerStatus = Active və RegistrationDate avtomatik verilsin.*/

select * from Sales.Customers

create procedure p_AddCustomer
    @FirstName varchar(50),
    @LastName varchar(50),
    @Gender varchar(10),
    @BirthDate date,
    @Email varchar(100),
    @Phone varchar(20),
    @City varchar(100),
    @Address varchar(250)
as
begin
    set nocount on

    -- email tekrari yoxlanilir
    if exists (
        select 1
        from Sales.Customers
        where Email = @Email
    )
    begin
        throw 50001, 'Bu email artiq sistemde movcuddur!', 1
    end

    -- yeni musterinin elave edilmesi
insert into Sales.Customers
    (
        FirstName,
        LastName,
        Gender,
        BirthDate,
        Email,
        Phone,
        City,
        [Address],
        RegistrationDate,
        CustomerStatus
    )
values
    (
        @FirstName,
        @LastName,
        @Gender,
        @BirthDate,
        @Email,
        @Phone,
        @City,
        @Address,
        getdate(),
        'Active'
    )
end

exec p_AddCustomer
    @FirstName = 'Aysel',
    @LastName = 'Memmedova',
    @Gender = 'Female',
    @BirthDate = '2000-05-15',
    @Email = 'aysel@gmail.com',
    @Phone = '0501234567',
    @City = 'Baku',
    @Address = 'Nizami rayonu'

exec p_AddCustomer
    @FirstName = 'Nigar',
    @LastName = 'Aliyeva',
    @Gender = 'Female',
    @BirthDate = '1998-11-23',
    @Email = 'nigar.aliyeva2026@gmail.com',
    @Phone = '0559876543',
    @City = 'Ganja',
    @Address = 'Ataturk prospekti'

select * from Sales.Customers
where Email = 'nigar.aliyeva2026@gmail.com'

/*Procedure Task 2 — Yeni məhsul əlavə etmə proseduru
• Elə bir stored procedure yarat ki:
• yeni məhsul məlumatlarını parametr kimi qəbul etsin
• məhsul kodu, adı, kateqoriya, təchizatçı, qiymət, maya dəyəri və stok məlumatlarını alsın
• yaradılma tarixini avtomatik versin
• məhsulu aktiv statusla sistemə əlavə etsin
• Parametrlər:
• ProductCode
• ProductName
• CategoryID
• SupplierID
• UnitPrice
• CostPrice
• UnitsInStock
• ReorderLevel
• Weight
• Color
• Size
• İstifadə olunacaq mövzular:
PROCEDURE, PARAMETERS, INSERT
--ProductCode unikallığı, CategoryID/SupplierID mövcudluğu, qiymət və stok məhdudiyyətləri yoxlanılsın.*/

select * from Inventory.Products

create procedure p_AddProduct
    @ProductCode varchar(30),
    @ProductName varchar(100),
    @CategoryID int,
    @SupplierID int,
    @UnitPrice decimal(18,2),
    @CostPrice decimal(18,2),
    @UnitsInStock int,
    @ReorderLevel int,
    @Weight decimal(10,2),
    @Color varchar(30),
    @Size varchar(30)
as
begin
  -- mehsul kodunun tekrari yoxlanilir
    if exists (
        select 1
        from Inventory.Products
        where ProductCode = @ProductCode
    )
    begin
        throw 50001, 'Bu mehsul kodu artiq movcuddur!', 1
    end
    -- kateqoriyanin movcudlugu yoxlanilir
    if not exists (
        select 1
        from Inventory.Categories
        where CategoryID = @CategoryID
    )
    begin
        throw 50002, 'Bele bir kateqoriya movcud deyil!', 1
    end
    -- techizatcinin movcudlugu yoxlanilir
    if not exists (
        select 1
        from Management.Suppliers
        where SupplierID = @SupplierID
    )
    begin
        throw 50003, 'Bele bir techizatci movcud deyil!', 1
    end
    -- qiymet mehdudiyyetleri
    if @UnitPrice <= 0 or @CostPrice < 0
    begin
        throw 50004, 'Mehsulun qiymet melumatlari duzgun deyil!', 1
    end
    -- stok mehdudiyyetleri
    if @UnitsInStock < 0 or @ReorderLevel < 0
    begin
        throw 50005, 'Stok ve yeniden sifaris seviyesi menfi ola bilmez!', 1
    end
    -- cekinin yoxlanilmasi
    if @Weight <= 0
    begin
        throw 50006, 'Mehsulun cekisi sifirdan boyuk olmalidir!', 1
    end
    -- mehsulun elave edilmesi
    insert into Inventory.Products
    (
        ProductCode,
        ProductName,
        CategoryID,
        SupplierID,
        UnitPrice,
        CostPrice,
        UnitsInStock,
        ReorderLevel,
        Weight,
        Color,
        Size,
        CreatedDate,
        ProductStatus
    )
    values
    (
        @ProductCode,
        @ProductName,
        @CategoryID,
        @SupplierID,
        @UnitPrice,
        @CostPrice,
        @UnitsInStock,
        @ReorderLevel,
        @Weight,
        @Color,
        @Size,
        getdate(),
        'Active'
    )
end

exec p_AddProduct
    @ProductCode = 'PRD-2026-105',
    @ProductName = 'Wireless Keyboard',
    @CategoryID = 1,
    @SupplierID = 2,
    @UnitPrice = 85.50,
    @CostPrice = 55.00,
    @UnitsInStock = 40,
    @ReorderLevel = 10,
    @Weight = 0.75,
    @Color = 'Black',
    @Size = 'Standard'

select * from Inventory.Products
where ProductCode = 'PRD-2026-105'

/*Procedure Task 3 — Məhsul qiymətini yeniləmə proseduru
• Elə bir stored procedure yarat ki:
• seçilmiş məhsulun qiymət məlumatlarını yeniləsin
• məhsul ID-sini və yeni satış/maya qiymətlərini parametr kimi qəbul etsin
• yalnız uyğun məhsul sətrini update etsin
• Parametrlər:
• ProductID
• NewUnitPrice
• NewCostPrice
• İstifadə olunacaq mövzular:
PROCEDURE, PARAMETERS, UPDATE
--ProductID mövcudluğu və yeni qiymətlərin mənfi olmaması yoxlanılsın.*/

select * from Inventory.Products

create procedure p_UpdatePrice
    @ProductID int,
    @NewUnitPrice decimal(18,2),
    @NewCostPrice decimal(18,2)
as
begin

--mehsul id yoxlanir
if not exists (
    select 1
    from Inventory.Products
    where ProductID = @ProductID
    )
    begin
        throw 50001, 'Bu mehsul movcud deyil!',1
    end

-- yeni qiymetlerin duzgunluyu yoxlanilir
if @NewUnitPrice < 0 or @NewCostPrice < 0
    begin
        throw 50002, 'Qiymetler menfi ola bilmez!', 1
    end

-- mehsulun qiymetleri yenilenir
update Inventory.Products
    set
        UnitPrice = @NewUnitPrice,
        CostPrice = @NewCostPrice
    where ProductID = @ProductID
end

exec p_UpdatePrice
    @ProductID = 5,
    @NewUnitPrice = 120.50,
    @NewCostPrice = 80.00

select
    ProductID,
    ProductName,
    UnitPrice,
    CostPrice
from Inventory.Products
where ProductID = 5

/*Procedure Task 4 — Yeni sifariş yaratma proseduru
• Elə bir stored procedure yarat ki:
• sifarişin header məlumatlarını parametr kimi qəbul etsin
• sifariş nömrəsi, müştəri, işçi, filial, tarix və kampaniya məlumatlarını alsın
• sifarişi ilkin status ilə sistemə daxil etsin
• çatdırılma və qeyd sahələrini də nəzərə alsın

• Parametrlər:
• OrderNumber
• CustomerID
• EmployeeID
• BranchID
• OrderDate
• RequiredDate
• CampaignID
• Notes
• İstifadə olunacaq mövzular:
PROCEDURE, PARAMETERS, INSERT, BUSINESS WORKFLOW
--Customer, Employee və Branch mövcud və Active olmalıdır. CampaignID verilirsə kampaniya tarix/status
qaydası yoxlanmalıdır. Yeni sifariş Pending yaradılır.*/

select * from Sales.Orders
select * from Sales.Customers

create procedure p_NewOrder
    @OrderNumber varchar(30),
    @CustomerID int,
    @EmployeeID int,
    @BranchID int,
    @OrderDate datetime,
    @RequiredDate datetime,
    @CampaignID int = null,
    @Notes varchar(500) = null
as
begin
--musterinin yoxlanilmasi
if not exists
(
select 1
from Sales.Customers
where CustomerId = @CustomerID
  and CustomerStatus = 'Active'
)
    begin
        throw 50001, 'Musteri movcud deyil ve ya aktiv deyil!', 1
    end
--ishcinin yoxlanilmasi
if not exists
(
select 1
from Hr.Employees
where EmployeeID = @EmployeeID
  and EmployeeStatus = 'Active'
)
    begin
        throw 50002, 'Isci movcud deyil ve ya aktiv deyil!', 1
    end
-- filial yoxlanilir
if not exists (
        select 1
        from Management.Branches
        where BranchID = @BranchID
          and BranchStatus = 'Active'
    )
    begin
        throw 50003, 'Filial movcud deyil ve ya aktiv deyil!', 1
    end
-- sifaris nomresinin tekrari yoxlanilir
if exists (
        select 1
        from Sales.Orders
        where OrderNumber = @OrderNumber
    )
    begin
        throw 50004, 'Bu sifaris nomresi artiq movcuddur!', 1
    end
-- tarix yoxlanilir
if @RequiredDate < @OrderDate
    begin
        throw 50005, 'Catdirilma tarixi sifaris tarixinden evvel ola bilmez!', 1
    end
-- kampaniya yoxlanilir
if @CampaignID is not null
    begin
        if not exists (
            select 1
            from Marketing.Campaigns
            where CampaignID = @CampaignID
              and CampaignStatus = 'Active'
              and @OrderDate >= StartDate
              and @OrderDate <= EndDate
        )
        begin
            throw 50006, 'Kampaniya movcud deyil, aktiv deyil ve ya tarix araligina uygun deyil!', 1
        end
    end
-- yeni sifaris yaradilir
insert into Sales.Orders
    (
        OrderNumber,
        CustomerID,
        EmployeeID,
        BranchID,
        OrderDate,
        RequiredDate,
        CampaignID,
        Notes,
        OrderStatus
    )
values
    (
        @OrderNumber,
        @CustomerID,
        @EmployeeID,
        @BranchID,
        @OrderDate,
        @RequiredDate,
        @CampaignID,
        @Notes,
        'Pending'
    )

end

exec p_NewOrder
    @OrderNumber = 'ORD016',
    @CustomerID = 1,
    @EmployeeID = 2,
    @BranchID = 1,
    @OrderDate = '2026-12-13',
    @RequiredDate = '2026-12-18',
    @CampaignID = null,
    @Notes = 'Musteri sifarisi. Catdirilma teleb olunur.'

select * from Sales.Orders
where OrderNumber = 'ORD016'

/*Procedure Task 5 — Sifariş detalı əlavə etmə proseduru
• Elə bir stored procedure yarat ki:
• sifarişə məhsul əlavə etsin
• sifariş ID-si, məhsul ID-si, miqdar, qiymət və endirimi parametr kimi qəbul etsin
• yekun sətr məbləğini hesablamaq üçün məntiq nəzərə alınsın
• sifariş detal sətrini sistemə daxil etsin
• Parametrlər:
• OrderID
• ProductID
• Quantity
• UnitPrice
• DiscountPercent
• İstifadə olunacaq mövzular:
PROCEDURE, PARAMETERS, INSERT, CALCULATION LOGIC
--Order Pending olmalıdır, Product Active olmalıdır, Quantity stokdan çox olmamalıdır, LineTotal biznes
düsturu ilə hesablanmalıdır.*/

select * from Sales.OrderDetails
select * from Inventory.Products
select * from Sales.Orders

create procedure p_NewOrderDetail
    @OrderID int,
    @ProductID int,
    @Quantity int,
    @UnitPrice decimal(18,2),
    @DiscountPercent decimal(5,2)
as
begin
--sifarish yoxlanilir
if not exists 
(
select 1
from Sales.Orders
where OrderID = @OrderID
    and OrderStatus = 'Pending'
)
begin
    throw 50001, 'Sifarish movcud deyil/Pending statusunda deyil',1
end
--mehsul yoxlanilir
if not exists 
(
select 1
from Inventory.Products 
where ProductID = @ProductID
    and ProductStatus = 'Active'
)
begin
    throw 50002, 'Mehsul movcud deyil/Aktiv statusunda deyil',1
end
-- miqdar yoxlanilir
if @Quantity <= 0
begin
    throw 50003, 'Mehsulun miqdari sifirdan boyuk olmalidir!', 1
end
-- stok yoxlanilir
if @Quantity > (
     select UnitsInStock
     from Inventory.Products
     where ProductID = @ProductID
    )
begin
    throw 50004, 'Anbarda kifayet qeder mehsul yoxdur!', 1
end
-- qiymet yoxlanilir
if @UnitPrice <= 0
begin
    throw 50005, 'Mehsulun satis qiymeti sifirdan boyuk olmalidir!', 1
end
-- sifaris detalinin elave edilmesi
insert into Sales.OrderDetails
    (
        OrderID,
        ProductID,
        Quantity,
        UnitPrice,
        DiscountPercent
    )
values
    (
        @OrderID,
        @ProductID,
        @Quantity,
        @UnitPrice,
        @DiscountPercent
    )
end

exec p_NewOrderDetail
    @OrderID = 11,
    @ProductID = 11,
    @Quantity = 2,
    @UnitPrice = 120.00,
    @DiscountPercent = 10.00

select * from Sales.OrderDetails
where OrderID = 11

/*Procedure Task 6 — Ödəniş emalı proseduru
• Elə bir stored procedure yarat ki:
• sifariş üzrə ödəniş məlumatını qəbul etsin
• ödəniş tarixi, məbləği, üsulu, statusu və əməliyyat kodunu alsın
• ödənişi payments cədvəlinə daxil etsin
• Parametrlər:
• OrderID
• PaymentDate
• Amount
• PaymentMethod
• PaymentStatus
• TransactionReference
• İstifadə olunacaq mövzular:
PROCEDURE, PARAMETERS, INSERT
--Order mövcud olmalıdır, Amount > 0 olmalıdır, PaymentMethod və PaymentStatus yalnız icazə verilən
dəyərlərdən seçilməlidir. Paid ödənişlərin cəmi OrderTotal-dan artıq olmamalıdır.*/

--deyesen duz islemir alinmadi((((

select * from Sales.Payments

create procedure p_ProcessPayment
    @OrderID int,
    @PaymentDate datetime,
    @Amount decimal(18,2),
    @PaymentMethod varchar(30),
    @PaymentStatus varchar(20),
    @TransactionReference varchar(100)
as
begin
    -- sifarisin movcudlugu yoxlanilir
    if not exists (
        select 1
        from Sales.Orders
        where OrderID = @OrderID
    )
    begin
        throw 50001, 'Bu sifaris movcud deyil!', 1
    end
    -- mebleg yoxlanilir
    if @Amount <= 0
    begin
        throw 50002, 'Odenis meblegi sifirdan boyuk olmalidir!', 1
    end
    -- odenis usulu yoxlanilir
    if @PaymentMethod not in ('Cash', 'Card', 'Bank Transfer')
    begin
        throw 50003, 'Odenis usulu duzgun deyil!', 1
    end
    -- odenis statusu yoxlanilir
    if @PaymentStatus not in ('Paid', 'Pending', 'Failed')
    begin
        throw 50004, 'Odenis statusu duzgun deyil!', 1
    end
    -- yalniz Paid odenisler ucun mebleg yoxlanilir
    if @PaymentStatus = 'Paid'
    begin
        declare @OrderTotal decimal(18,2)
        declare @PaidTotal decimal(18,2)

        -- sifarisin umumi meblegi
        select @OrderTotal = sum(LineTotal)
        from Sales.OrderDetails
        where OrderID = @OrderID

        -- evvelki ugurlu odenislerin cemi
        select @PaidTotal = sum(Amount)
        from Sales.Payments
        where OrderID = @OrderID
          and PaymentStatus = 'Paid'

        set @OrderTotal = isnull(@OrderTotal, 0)
        set @PaidTotal = isnull(@PaidTotal, 0)

        if @PaidTotal + @Amount > @OrderTotal
        begin
            throw 50005, 'Odenislerin umumi meblegi sifaris mebleginden cox ola bilmez!', 1
        end
    end

    -- odenisin elave edilmesi
    insert into Sales.Payments
    (
        OrderID,
        PaymentDate,
        Amount,
        PaymentMethod,
        PaymentStatus,
        TransactionReference
    )
    values
    (
        @OrderID,
        @PaymentDate,
        @Amount,
        @PaymentMethod,
        @PaymentStatus,
        @TransactionReference
    )
end

exec p_ProcessPayment
    @OrderID = 1,
    @PaymentDate = '2026-12-13',
    @Amount = 50.00,
    @PaymentMethod = 'Card',
    @PaymentStatus = 'Paid',
    @TransactionReference = 'TRX-2026-150'

select * from Sales.Payments
where OrderID = 1

/*Procedure Task 7 — Aylıq satış hesabatı proseduru
• Elə bir stored procedure yarat ki:
• il və ay parametrini qəbul etsin
• verilmiş ay üzrə sifariş sayı, satılan məhsul sayı və ümumi gəliri çıxartsın
• orta sifariş dəyərini də hesablasın
• aylıq report qaytarsın
• Parametrlər:
• ReportYear
• ReportMonth
• Çıxarılmalıdır:
• TotalOrders
• TotalUnitsSold
• TotalRevenue
• AverageOrderValue
• İstifadə olunacaq mövzular:
PROCEDURE, PARAMETERS, AGGREGATE, FILTERING
--Yalnız Completed sifarişlər üzrə TotalOrders, TotalUnitsSold, TotalRevenue və AverageOrderValue
hesablanmalıdır.*/

select * from Sales.OrderDetails
select * from Sales.Orders

create procedure p_MonthlySalesReport
    @ReportYear int,
    @ReportMonth int
as
begin
    --il yoxlanilir
    if @ReportYear <= 0
    begin
        throw 50001, 'Daxil olunan il duzgun deyil!',1
    end
    --ay yoxlanilir
    if @ReportMonth < 1 and @ReportMonth > 12
    begin
        throw 50002, '1-12 arasinda ay daxil edin!',1
    end
    --Report
    select
        count(distinct o.OrderID) as TotalOrders,
        sum(od.Quantity) as TotalUnitSold,
        sum(od.LineTotal) as TotalRevenue,
        sum(od.LineTotal) * 1.0 /
            count(distinct o.OrderID) as AverageOrderValue
    from Sales.Orders o
        inner join Sales.OrderDetails od
        on o.OrderID = od.OrderID
        where o.OrderStatus = 'Completed'
              and year(o.OrderDate) = @ReportYear
              and month(o.OrderDate) = @ReportMonth
end

exec p_MonthlySalesReport
    @ReportYear = 2026,
    @ReportMonth = 6

/*Procedure Task 8 — Tarix aralığı üzrə satış hesabatı proseduru
• Elə bir stored procedure yarat ki:
• başlanğıc və son tarix parametrini qəbul etsin
• həmin tarix aralığında verilmiş sifarişləri çıxartsın
• sifariş nömrəsi, tarixi, müştəri adı və yekun məbləği göstərsin
• nəticəni tarixə görə sıralasın
• Parametrlər:
• StartDate
• EndDate
• Çıxarılmalıdır:
• OrderNumber
• OrderDate
• CustomerFullName
• OrderTotal
• İstifadə olunacaq mövzular:
PROCEDURE, PARAMETERS, DATE FILTERING, GROUP BY, ORDER BY
--StartDate <= EndDate yoxlanmalı və nəticə OrderDate üzrə sıralanmalıdır.*/

select * from Sales.OrderDetails
select * from Sales.Orders
select * from Sales.Customers

create procedure p_SalesReportByDate
    @StartDate date,
    @EndDate date
as
begin 
--tarix yoxlanisi
if @StartDate > @EndDate
begin
    throw 50001, 'Baslangic tarix son tarixden boyuk ola bilmez!',1
end
--tarixe gore hesabat
select
    o.OrderNumber,
    o.OrderDate,
    concat(c.FirstName, ' ' ,c.LastName) as CustomerFullName,
    sum(od.LineTotal) as OrderTotal
from Sales.Orders o
inner join Sales.OrderDetails od
on o.OrderID = od.OrderID
inner join Sales.Customers c
on o.CustomerID = c.CustomerID
    where o.OrderDate >= @StartDate
      and o.OrderDate < dateadd(day, 1, @EndDate)
    group by
        o.OrderNumber,
        o.OrderDate,
        c.FirstName,
        c.LastName
    order by
        o.OrderDate
end

exec p_SalesReportByDate
    @StartDate = '2026-01-01',
    @EndDate = '2026-06-30'

/*Procedure Task 9 — Top N müştəri proseduru
• Elə bir stored procedure yarat ki:
• neçə müştərinin çıxarılacağını parametr kimi qəbul etsin
• müştəriləri ümumi xərcləməyə görə sıralasın
• ilk N müştərini qaytarsın
• Parametrlər:
• TopCount
• Çıxarılmalıdır:
• CustomerID
• CustomerFullName
• TotalOrders
• TotalSpent
• İstifadə olunacaq mövzular:
PROCEDURE, PARAMETERS, TOP, ORDER BY, AGGREGATE
--TopCount > 0 olmalıdır. Completed sifarişlər üzrə TotalSpent hesablanmalıdır.*/

select * from Sales.OrderDetails
select * from Sales.Orders
select * from Sales.Customers

create procedure p_TopCustomers
    @TopCount int
as
begin
--Top count yoxlanis
if @TopCount <= 0
begin
    throw 50001, 'Say 0-dan boyuk olmalidir!',1
end
--top N customers
select top (@TopCount)
    c.CustomerID,
    concat(c.FirstName, ' ' ,c.LastName) as CustomerFullName,
    sum(od.LineTotal) as TotalSpent,
    count(distinct o.OrderID) as TotalOrders
from Sales.Orders o
inner join Sales.OrderDetails od
on o.OrderID = od.OrderID
inner join Sales.Customers c
on o.CustomerID = c.CustomerID
  where o.OrderStatus = 'Completed'
    group by
        c.CustomerID,
        c.FirstName,
        c.LastName
    order by
        TotalSpent desc

end

exec p_TopCustomers
    @TopCount = 5

/*Procedure Task 10 — Kritik stok xəbərdarlığı proseduru
• Elə bir stored procedure yarat ki:
• kritik stok səviyyəsində olan məhsulları tapsın
• stok fərqini hesablansın
• nəticəni ən kritik məhsullardan başlayaraq sıralasın
• Çıxarılmalıdır:
• ProductID
• ProductCode
• ProductName
• UnitsInStock
• ReorderLevel
• StockGap
• İstifadə olunacaq mövzular:
PROCEDURE, WHERE, CALCULATED COLUMN, ORDER BY
--UnitsInStock <= ReorderLevel məhsullar tapılmalı və StockGap azalan/ən kritik məhsullardan başlayaraq
sıralanmalıdır.*/

select * from Inventory.Products

create procedure p_CriticalStockAlert
as 
begin

select
    ProductID,
    ProductCode,
    ProductName,
    UnitsInStock,
    ReorderLevel,
    (ReorderLevel - UnitsInStock) as StockGap
from Inventory.Products
    where UnitsInStock <= ReorderLevel
end

--order by unutmusam

alter procedure p_CriticalStockAlert
as 
begin

select
    ProductID,
    ProductCode,
    ProductName,
    UnitsInStock,
    ReorderLevel,
    (ReorderLevel - UnitsInStock) as StockGap
from Inventory.Products
    where UnitsInStock <= ReorderLevel
    order by StockGap desc
end

exec p_CriticalStockAlert

/*Procedure Task 11 — Filial performansı proseduru
• Elə bir stored procedure yarat ki:
• filial ID-sini parametr kimi qəbul etsin
• seçilmiş filial üzrə sifariş sayı, ümumi gəlir və orta sifariş dəyərini hesablansın
• neçə fərqli müştəriyə xidmət edildiyini də çıxartsın
• Parametrlər:
• BranchID
• Çıxarılmalıdır:
• BranchName
• TotalOrders
• TotalRevenue
• AverageOrderValue
• TotalCustomersServed
• İstifadə olunacaq mövzular:
PROCEDURE, PARAMETERS, AGGREGATE, GROUP BY
--BranchID mövcudluğu yoxlanmalı. Completed sifarişlər üzrə TotalOrders, TotalRevenue, AverageOrderValue
və fərqli müştəri sayı hesablanmalıdır.*/

select * from Management.Branches
select * from Sales.OrderDetails
select * from Sales.Orders
select * from Sales.Customers

create procedure p_BranchPerformance
    @BranchID int
as 
begin
--branch yoxlanilir
if not exists (
    select 1
    from Management.Branches
    where BranchID = @BranchID
)
begin
    throw 50001, 'Bele bir filial movcud deyil!', 1
end
--hesablama
select
    b.BranchName,
    count(distinct o.CustomerID) as TotalCustomersServed,
    sum(od.LineTotal) as TotalRevenue,
    count(distinct o.OrderID) as TotalOrders,
    sum(od.LineTotal) * 1.0 / count(distinct o.OrderID) as AverageOrderValue

from Sales.OrderDetails od
inner join Sales.Orders o
on od.OrderID = o.OrderID
inner join Management.Branches b
on o.BranchID = b.BranchID
where o.OrderStatus = 'Completed'
and b.BranchID = @BranchID
group by b.BranchName
end

exec p_BranchPerformance
    @BranchID = 1

exec p_BranchPerformance
    @BranchID = 9999

/*Procedure Task 12 — Müştərinin alış tarixçəsi proseduru
• Elə bir stored procedure yarat ki:
• müştəri ID-sini parametr kimi qəbul etsin
• həmin müştərinin bütün sifariş tarixçəsini çıxartsın
• sifariş nömrəsi, tarixi, məbləği, ödəniş statusu və sifariş statusunu göstərsin
• nəticəni ən yeni sifarişdən başlayaraq sıralasın
• Parametrlər:
• CustomerID
• Çıxarılmalıdır:
• OrderNumber
• OrderDate
• OrderTotal
• PaymentStatus
• OrderStatus
• İstifadə olunacaq mövzular:
PROCEDURE, PARAMETERS, JOIN, AGGREGATE, ORDER BY
--Müştərinin bütün sifarişləri göstərilməli; OrderTotal düzgün aggregate edilməli, payment status ayrıca
aggregate edilməli və double-counting yaranmamalıdır.*/

select * from Sales.OrderDetails
select * from Sales.Orders
select * from Sales.Customers
select * from Sales.Payments

create procedure p_CustomerSalesHistory
    @CustomerID int
as
begin
-- her sifarisin umumi meblegi
;with cte_OrderTotal as
(
    select
        OrderID,
        sum(LineTotal) as OrderTotal
    from Sales.OrderDetails
    group by OrderID
),
-- her sifarisin odenis statusu
cte_PaymentStatus as
(
    select
        OrderID,
        case
            when count(*) = sum(case when PaymentStatus = 'Paid' then 1 else 0 end)
                then 'Paid'
            when count(*) = sum(case when PaymentStatus = 'Failed' then 1 else 0 end)
                then 'Failed'
            else 'Pending'
        end as PaymentStatus
    from Sales.Payments
    group by OrderID
)
select
    o.OrderNumber,
    o.OrderDate,
    ot.OrderTotal,
    ps.PaymentStatus,
    o.OrderStatus
from Sales.Orders o
inner join cte_OrderTotal ot
    on o.OrderID = ot.OrderID
left join cte_PaymentStatus ps
    on o.OrderID = ps.OrderID
where o.CustomerID = @CustomerID
order by o.OrderDate desc
end

exec p_CustomerSalesHistory
    @CustomerID = 5