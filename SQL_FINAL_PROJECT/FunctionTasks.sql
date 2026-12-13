
----------------------------------------------------FUNCTION tapşırıqları-----------------------------------------------------------

/*Function Task 1 — Sifarişin ümumi məbləği funksiyası
• Elə bir scalar function yarat ki:
• sifariş ID-sini input kimi qəbul etsin
• həmin sifariş üzrə order details cədvəlindən ümumi məbləği hesablansın
• bir ədəd nəticə qaytarsın
• Input:
• OrderID
• Output:
• OrderTotal
• İstifadə olunacaq mövzular:
SCALAR FUNCTION, AGGREGATE
--
OrderDetails əsasında LineTotal cəmini qaytar. Sifarişdə detail yoxdursa 0 qaytar.*/

select * from Sales.Customers
select * from Sales.OrderDetails

create function f_TotalOrder
(
@OrderID int
)
returns decimal(18,2)
as
begin
	declare @OrderTotal decimal(18,2)

	select @OrderTotal = sum(LineTotal) from Sales.OrderDetails
	where OrderID = @OrderID

	return isnull(@OrderTotal,0)
end

select [dbo].[f_TotalOrder](1) as TotalOrder

/*Function Task 2 — Müştərinin ümumi xərcləməsi funksiyası
• Elə bir scalar function yarat ki:
• müştəri ID-sini qəbul etsin
• həmin müştərinin bütün sifarişləri üzrə ümumi xərcləməni hesablasın
• yekun məbləği qaytarsın
• Input:
• CustomerID
• Output:
• TotalSpent
• İstifadə olunacaq mövzular:
SCALAR FUNCTION, JOIN, AGGREGATE
--
Yalnız Completed sifarişlərin LineTotal cəmini qaytar.*/

select * from Sales.Orders
select * from Sales.OrderDetails

create function f_TotalSpent
(
    @CustomerID int
)
returns decimal(18,2)
as
begin
    declare @TotalSpent decimal(18,2)

    select @TotalSpent = sum(od.LineTotal)
    from Sales.Orders o
    inner join Sales.OrderDetails od
        on o.OrderID = od.OrderID
    where o.CustomerID = @CustomerID
      and o.OrderStatus = 'Completed'

    return isnull(@TotalSpent, 0)
end

select dbo.f_TotalSpent(1) as TotalSpent

/*Function Task 3 — Qeydiyyatdan keçən gün sayı funksiyası
• Elə bir scalar function yarat ki:
• müştəri ID-si və ya qeydiyyat tarixi əsasında işləsin
• qeydiyyatdan bu günə qədər neçə gün keçdiyini hesablasın
• nəticəni tam ədəd kimi qaytarsın
• Input:
• CustomerID və ya RegistrationDate
• Output:
• DaysInSystem
• İstifadə olunacaq mövzular:
SCALAR FUNCTION, DATEDIFF
--
DATEDIFF(DAY, RegistrationDate, GETDATE()) qaytar; gələcək tarix üçün mənfi nəticəyə yol verilməməlidir.*/

select * from Sales.Customers

create function f_RegistratedDays
(
    @CustomerID int
)
returns int
as
begin
    declare @DaysInSystem int

    select @DaysInSystem =
        case
            when RegistrationDate > getdate() then 0
            else datediff(day, RegistrationDate, getdate())
        end
    from Sales.Customers
    where CustomerID = @CustomerID

    return isnull(@DaysInSystem, 0)
end

select dbo.f_RegistratedDays(1) as DaysInSystem

/*Function Task 4 — Son sifarişdən keçən gün sayı funksiyası
• Elə bir scalar function yarat ki:
• müştəri ID-sini qəbul etsin
• həmin müştərinin son sifariş tarixini tapsın
• bu tarixdən bu günə qədər neçə gün keçdiyini hesablansın
• əgər sifariş yoxdursa uyğun nəticə qaytarsın
• Input:
• CustomerID
• Output:
• DaysSinceLastOrder
• İstifadə olunacaq mövzular:
SCALAR FUNCTION, MAX, DATEDIFF, NULL HANDLING
--
Completed sifarişlərdən MAX(OrderDate) tap. Sifariş yoxdursa NULL və ya tapşırıqda müəyyən edilmiş uyğun
xüsusi nəticə qaytar.*/

select * from Sales.Customers

create function f_DaysSinceLastOrder
(
    @CustomerID int
)
returns int
as
begin
    declare @LastOrderDate datetime
    declare @DaysSinceLastOrder int

    select @LastOrderDate = max(OrderDate)
    from Sales.Orders
    where CustomerID = @CustomerID
      and OrderStatus = 'Completed'

    if @LastOrderDate is null
        return null

    set @DaysSinceLastOrder =
        datediff(day, @LastOrderDate, getdate())

    return @DaysSinceLastOrder
end

select dbo.f_DaysSinceLastOrder(1) as DaysSinceLastOrder

/*Function Task 5 — Məhsulun vahid mənfəəti funksiyası
• Elə bir scalar function yarat ki:
• məhsul ID-sini qəbul etsin
• satış qiyməti ilə maya dəyəri arasındakı fərqi hesablansın
• vahid mənfəəti qaytarsın
• Input:
• ProductID
• Output:

• UnitProfit
• İstifadə olunacaq mövzular:
SCALAR FUNCTION, CALCULATED VALUE
--
UnitProfit = UnitPrice - CostPrice.*/

select * from Inventory.Products

create function fn_ProductUnitProfit
(
    @ProductID int
)
returns decimal(18,2)
as
begin
    declare @UnitProfit decimal(18,2)

    select @UnitProfit = UnitPrice - CostPrice
    from Inventory.Products
    where ProductID = @ProductID

    return isnull(@UnitProfit, 0)
end

select dbo.fn_ProductUnitProfit(1) as UnitProfit

/*Function Task 6 — Məhsulun mənfəət faizi funksiyası
• Elə bir scalar function yarat ki:
• məhsul ID-sini qəbul etsin
• mənfəət faizini hesablansın
• maya dəyəri sıfır olduqda uyğun məntiq tətbiq etsin
• nəticəni faiz kimi qaytarsın
• Input:
• ProductID
• Output:
• ProfitMarginPercent
• İstifadə olunacaq mövzular:
SCALAR FUNCTION, CASE, CALCULATION
--ProfitMarginPercent = UnitProfit / CostPrice × 100. CostPrice = 0 olduqda NULL və ya biznes qaydasında
müəyyən edilmiş təhlükəsiz nəticə qaytar.*/

select * from Inventory.Products

create function f_ProductProfitMargin
(
    @ProductID int
)
returns decimal(18,2)
as
begin
    declare @ProfitMarginPercent decimal(18,2)

    select @ProfitMarginPercent =
        case
            when CostPrice = 0 then null
            else ((UnitPrice - CostPrice) * 100.0 / CostPrice)
        end
    from Inventory.Products
    where ProductID = @ProductID

    return @ProfitMarginPercent
end

select dbo.f_ProductProfitMargin(1) as ProfitMarginPercent

/*Function Task 7 — Kritik stoklu məhsullar üçün table-valued function
• Elə bir table-valued function yarat ki:
• kritik stokda olan məhsulları qaytarsın
• məhsul ID, kod, ad, mövcud stok və reorder level sahələrini çıxartsın
• stok fərqini də ayrıca göstərsin
• Output:
• ProductID
• ProductCode
• ProductName
• UnitsInStock
• ReorderLevel
• StockGap
• İstifadə olunacaq mövzular:
TABLE-VALUED FUNCTION, WHERE, CALCULATED COLUMN
--
UnitsInStock <= ReorderLevel məhsulları və StockGap qaytar.*/

select * from Inventory.Products

create function fn_CriticalStockProducts()
returns table
as
return
(
    select
        ProductID,
        ProductCode,
        ProductName,
        UnitsInStock,
        ReorderLevel,
        (ReorderLevel - UnitsInStock) as StockGap
    from Inventory.Products
    where UnitsInStock <= ReorderLevel
)

select * from dbo.fn_CriticalStockProducts()

/*Function Task 8 — Müştəri seqmenti funksiyası
• Elə bir scalar function yarat ki:
• müştərinin ümumi xərcləməsini əsas götürsün
• onu low, medium, high value kimi seqmentləşdirsin
• seçilmiş müştərinin seqmentini qaytarsın
• Input:
• CustomerID
• Output:
• CustomerSegment
• İstifadə olunacaq mövzular:
SCALAR FUNCTION, CASE, BUSINESS RULE
--TotalSpent əsasında: Low < 500, Medium = 500–1999.99, High >= 2000. Bu threshold-lar layihənin biznes
qaydası kimi sabit qəbul edilir.*/

create function f_CustomerSegment
(
    @CustomerID int
)
returns varchar(10)
as
begin
    declare @TotalSpent decimal(18,2)
    declare @CustomerSegment varchar(10)

    select @TotalSpent = sum(od.LineTotal)
    from Sales.Orders o
    inner join Sales.OrderDetails od
        on o.OrderID = od.OrderID
    where o.CustomerID = @CustomerID
      and o.OrderStatus = 'Completed'

    set @CustomerSegment =
        case
            when isnull(@TotalSpent, 0) < 500 then 'Low'
            when @TotalSpent < 2000 then 'Medium'
            else 'High'
        end

    return @CustomerSegment
end

select dbo.f_CustomerSegment(2) as CustomerSegment

/*Function Task 9 — Sifariş gecikmə günləri funksiyası
• Elə bir scalar function yarat ki:
• sifariş ID-sini qəbul etsin
• required date və shipped date sahələrini müqayisə etsin
• gecikmə varsa neçə gün olduğunu qaytarsın
• gecikmə yoxdursa uyğun nəticə versin
• Input:
• OrderID
• Output:
• DelayDays
• İstifadə olunacaq mövzular:
SCALAR FUNCTION, DATEDIFF, CASE
--RequiredDate və ShippedDate müqayisə edilir. ShippedDate NULL-dursa, Completed sifarişlər üçün
GETDATE() ilə gecikmə hesablana bilər; Pending sifarişlər üçün NULL qaytarılması daha uyğundur.*/

select * from Sales.Orders

create function f_OrderDelayDays
(
    @OrderID int
)
returns int
as
begin
    declare @DelayDays int
    declare @RequiredDate date
    declare @ShippedDate date
    declare @OrderStatus varchar(20)

    select
        @RequiredDate = RequiredDate,
        @ShippedDate = ShippedDate,
        @OrderStatus = OrderStatus
    from Sales.Orders
    where OrderID = @OrderID

    set @DelayDays =
        case
            when @RequiredDate is null then null
            when @ShippedDate is not null and @ShippedDate > @RequiredDate
                then datediff(day, @RequiredDate, @ShippedDate)
            when @ShippedDate is not null then 0
            when @OrderStatus = 'Completed'
                then
                    case
                        when getdate() > @RequiredDate
                            then datediff(day, @RequiredDate, getdate())
                        else 0
                    end
            else null
        end

    return @DelayDays
end

select dbo.f_OrderDelayDays(3) as DelayDays

/*Function Task 10 — Tarix aralığı üzrə gəlir table-valued function

• Elə bir table-valued function yarat ki:
• başlanğıc və son tarix parametrini qəbul etsin
• həmin aralıqdakı sifarişləri və məbləğlərini qaytarsın
• müştəri adı ilə birlikdə order total çıxartsın
• tarix əsaslı reusable analitik funksiya olsun
• Input:
• StartDate
• EndDate
• Output:
• OrderID
• OrderNumber
• OrderDate
• CustomerFullName
• OrderTotal
• İstifadə olunacaq mövzular:
TABLE-VALUED FUNCTION, PARAMETERS, JOIN, DATE FILTERING, AGGREGATE
--Completed sifarişləri StartDate–EndDate aralığında qaytarmalı, OrderTotal və CustomerFullName
göstərməlidir.*/

select * from Sales.Orders
select * from Sales.OrderDetails
select * from Sales.Customers

create function f_RevenueByDateRange
(
    @StartDate date,
    @EndDate date
)
returns table
as
return
(
    select
        o.OrderID,
        o.OrderNumber,
        o.OrderDate,
        concat(c.FirstName, ' ', c.LastName) as CustomerFullName,
        sum(od.LineTotal) as OrderTotal
    from Sales.Orders o
    inner join Sales.Customers c
        on o.CustomerID = c.CustomerID
    inner join Sales.OrderDetails od
        on o.OrderID = od.OrderID
    where o.OrderStatus = 'Completed'
      and o.OrderDate >= @StartDate
      and o.OrderDate < dateadd(day, 1, @EndDate)
    group by
        o.OrderID,
        o.OrderNumber,
        o.OrderDate,
        c.FirstName,
        c.LastName
)

select * from dbo.f_RevenueByDateRange('2026-01-01', '2026-12-31')
order by OrderDate