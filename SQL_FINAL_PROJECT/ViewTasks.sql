------------------------------------------------VIEW tapşırıqları--------------------------------------------------------

/*View Task 1 — Məhsul detalları görünüşü
• Elə bir view yarat ki:
• Products, Categories, Suppliers cədvəllərini join etsin
• məhsul kodunu, məhsul adını, kateqoriya adını və təchizatçı adını göstərsin
• satış qiyməti, maya dəyəri və stok məlumatlarını çıxartsın
• məhsulun vahid mənfəətini hesablanmış sütun kimi göstərsin
• yalnız report və analitika üçün hazır struktur yaratsın
• Göstərilməlidir:
• ProductID
• ProductCode
• ProductName
• CategoryName
• SupplierName
• UnitPrice
• CostPrice
• UnitProfit
• UnitsInStock
• ReorderLevel
• ProductStatus
• İstifadə olunacaq mövzular:
VIEW, JOIN, CALCULATED COLUMN
--
Products, Categories, Suppliers join. UnitProfit = UnitPrice - CostPrice. ProductID, ProductCode,
ProductName, CategoryName, SupplierName, UnitPrice, CostPrice, UnitProfit, UnitsInStock, ReorderLevel,
ProductStatus.*/

select * from Inventory.Products
select * from Inventory.Categories
select * from Management.Suppliers

create view vw_ProductDetails
as
select
    p.ProductID,
    p.ProductCode,
    p.ProductName,
    c.CategoryName,
    s.SupplierName,
    p.UnitPrice,
    p.CostPrice,
    (p.UnitPrice - p.CostPrice) as UnitProfit,
    p.UnitsInStock,
    p.ReorderLevel,
    p.ProductStatus
from Inventory.Products p
inner join Inventory.Categories c
    on p.CategoryID = c.CategoryID
inner join Management.Suppliers s
    on p.SupplierID = s.SupplierID

select * from vw_ProductDetails

/*View Task 2 — Sifariş xülasəsi görünüşü
• Elə bir view yarat ki:
• Orders, Customers, Employees, Branches, Campaigns cədvəllərini join etsin
• müştəri və işçi adını tam formada birləşdirsin
• sifariş nömrəsini, sifariş tarixini, filialı və statusu göstərsin
• kampaniya varsa onu da çıxartsın
• sifarişlərin header səviyyəsində ümumi görünüşünü yaratsın
• Göstərilməlidir:
• OrderID
• OrderNumber
• OrderDate
• CustomerFullName
• EmployeeFullName
• BranchName
• OrderStatus
• CampaignName
• RequiredDate
• ShippedDate
• İstifadə olunacaq mövzular:
VIEW, JOIN, STRING FUNCTIONS
--
Orders, Customers, Employees, Branches, Campaigns join. Tam müştəri və işçi adları, sifariş məlumatları və
kampaniya göstərilməlidir.*/

create view vw_OrderSummary
as
select
    o.OrderID,
    o.OrderNumber,
    o.OrderDate,
    concat(c.FirstName, ' ', c.LastName) as CustomerFullName,
    concat(e.FirstName, ' ', e.LastName) as EmployeeFullName,
    b.BranchName,
    o.OrderStatus,
    ca.CampaignName,
    o.RequiredDate,
    o.ShippedDate
from Sales.Orders o
inner join Sales.Customers c
    on o.CustomerID = c.CustomerID
inner join Hr.Employees e
    on o.EmployeeID = e.EmployeeID
inner join Management.Branches b
    on o.BranchID = b.BranchID
left join Marketing.Campaigns ca
    on o.CampaignID = ca.CampaignID

select * from vw_OrderSummary

/*View Task 3 — Sifariş detal analitik görünüşü
• Elə bir view yarat ki:
• Orders, OrderDetails, Products, Categories cədvəllərini join etsin
• sifariş və məhsul səviyyəsində satış detallarını çıxartsın
• məhsul adı, kateqoriya, miqdar, qiymət və endirimi göstərsin
• line total sütununu da çıxartsın
• satış analizi üçün istifadə oluna biləcək struktur yaratsın
• Göstərilməlidir:
• OrderID
• OrderNumber
• OrderDate
• ProductID
• ProductName
• CategoryName

• Quantity
• UnitPrice
• DiscountPercent
• LineTotal
• İstifadə olunacaq mövzular:
VIEW, MULTIPLE JOIN
--
Completed və ya bütün sifarişlər üçün status ayrıca saxlanılmaqla Orders, OrderDetails, Products, Categories
join edilməli; Quantity, UnitPrice, DiscountPercent və LineTotal göstərilməlidir.*/

select * from Inventory.Categories
select * from Inventory.Products
select * from Sales.OrderDetails
select * from Sales.Orders

create view vw_OrderDetails
as
select 
    o.OrderID,
    o.OrderNumber,
    o.OrderDate,
    o.OrderStatus,
    p.ProductID,
    p.ProductName,
    c.CategoryName,
    od.Quantity,
    od.UnitPrice,
    od.DiscountPercent,
    od.LineTotal
from Sales.Orders o
inner join Sales.OrderDetails od
on o.OrderID = od.OrderID
inner join Inventory.Products p
on od.ProductID = p.ProductID
inner join Inventory.Categories c
on p.CategoryID = c.CategoryID

select * from vw_OrderDetails
where OrderStatus = 'Completed'

/*View Task 4 — Müştəri xərcləmə görünüşü
• Elə bir view yarat ki:
• Customers, Orders, OrderDetails cədvəllərini join etsin
• hər müştəri üzrə ümumi sifariş sayını hesablasın
• ümumi xərcləməni və son sifariş tarixini çıxartsın
• müştərinin tam adını bir sütunda göstərsin
• müştəri analitikası üçün hazır görünüş yaratsın
• Göstərilməlidir:
• CustomerID
• CustomerFullName
• TotalOrders
• TotalSpent
• AverageOrderValue
• LastOrderDate
• İstifadə olunacaq mövzular:
VIEW, JOIN, AGGREGATE, GROUP BY
--
Müştəri üzrə yalnız Completed sifarişlərdən TotalOrders, TotalSpent, AverageOrderValue və LastOrderDate
hesablanmalıdır. Sifarişi olmayan müştərilər də istənirsə LEFT JOIN ilə saxlanmalıdır.*/

select * from Sales.Customers
select * from Sales.OrderDetails
select * from Sales.Orders

create view vw_CustomerSpending
as
select
    c.CustomerID,
    concat(c.FirstName, ' ', c.LastName) as CustomerFullName,
    count(distinct o.OrderID) as TotalOrders,
    isnull(sum(od.LineTotal), 0) as TotalSpent,
    case
        when count(distinct o.OrderID) = 0 then 0
        else sum(od.LineTotal) * 1.0 / count(distinct o.OrderID)
    end as AverageOrderValue,
    max(o.OrderDate) as LastOrderDate
from Sales.Customers c
left join Sales.Orders o
    on c.CustomerID = o.CustomerID
    and o.OrderStatus = 'Completed'
left join Sales.OrderDetails od
    on o.OrderID = od.OrderID
group by
    c.CustomerID,
    c.FirstName,
    c.LastName

select * from vw_CustomerSpending
order by TotalSpent desc

/*View Task 5 — Kritik stok monitorinq görünüşü
• Elə bir view yarat ki:
• Products, Categories, Suppliers cədvəllərini join etsin
• yalnız stok səviyyəsi kritik həddə olan məhsulları göstərsin
• stok fərqini ayrıca sütunda çıxartsın
• risk statusunu məntiqi şəkildə göstərsin
• anbar nəzarəti üçün monitorinq görünüşü yaratsın
• Göstərilməlidir:
• ProductID
• ProductCode
• ProductName
• CategoryName
• SupplierName
• UnitsInStock
• ReorderLevel
• StockGap
• RiskStatus
• İstifadə olunacaq mövzular:
VIEW, JOIN, WHERE, CASE
--
UnitsInStock <= ReorderLevel olan məhsullar göstərilməli. StockGap = ReorderLevel - UnitsInStock.
RiskStatus: Out of Stock / Critical / Low Risk kimi CASE məntiqi ilə müəyyən edilməlidir.*/

select * from Inventory.Products
select * from Inventory.Categories
select * from Management.Suppliers

create view vw_CriticalStockMonitor
as
select
    p.ProductID,
    p.ProductCode,
    p.ProductName,
    c.CategoryName,
    s.SupplierName,
    p.UnitsInStock,
    p.ReorderLevel,
    (p.ReorderLevel - p.UnitsInStock) as StockGap,
    case
        when p.UnitsInStock = 0 then 'Out of Stock'
        when p.UnitsInStock < p.ReorderLevel then 'Critical'
        else 'Low Risk'
    end as RiskStatus
from Inventory.Products p
inner join Inventory.Categories c
    on p.CategoryID = c.CategoryID
inner join Management.Suppliers s
    on p.SupplierID = s.SupplierID
where p.UnitsInStock <= p.ReorderLevel

select * from vw_CriticalStockMonitor
order by StockGap desc

/*View Task 6 — Günlük satış görünüşü
• Elə bir view yarat ki:
• Orders və OrderDetails cədvəllərini join etsin
• sifariş tarixini gün səviyyəsində qruplaşdırsın
• hər gün üzrə sifariş sayı, satılan məhsul sayı və ümumi gəliri çıxartsın
• gündəlik report üçün hazır struktur versin
• Göstərilməlidir:
• SaleDate
• TotalOrders
• TotalUnitsSold
• TotalRevenue
• AverageOrderValue
• İstifadə olunacaq mövzular:
VIEW, DATE FUNCTIONS, AGGREGATE, GROUP BY
--
Completed sifarişlər gün üzrə qruplaşdırılmalı. TotalOrders, TotalUnitsSold, TotalRevenue və
AverageOrderValue çıxarılmalıdır.*/

select * from Sales.OrderDetails
select * from Sales.Orders

create view vw_DailySales
as 
select 
    cast(o.OrderDate as date) as SaleDate,
    count(distinct o.OrderID) as TotalOrders,
    sum(od.Quantity) as TotalUnitsSold,
    sum(od.LineTotal) as TotalRevenue,
    sum(od.LineTotal) * 1.0 / count(distinct o.OrderID) as AverageOrderValue
from Sales.Orders o
inner join Sales.OrderDetails od
on o.OrderID = od.OrderID
where o.OrderStatus = 'Completed'
group by cast(o.OrderDate as date)

select * from vw_DailySales
order by SaleDate

/*View Task 7 — Aylıq satış görünüşü
• Elə bir view yarat ki:
• Orders və OrderDetails cədvəllərindən istifadə etsin
• ili və ayı tarixdən çıxartsın
• aylıq sifariş sayı və gəliri hesablasın
• trend analizi üçün istifadə oluna bilən struktur yaratsın
• Göstərilməlidir:
• SalesYear
• SalesMonth
• TotalOrders
• TotalUnitsSold
• TotalRevenue
• AverageOrderValue
• İstifadə olunacaq mövzular:
VIEW, YEAR, MONTH, AGGREGATE, GROUP BY
--
Completed sifarişlər il+ay üzrə qruplaşdırılmalı. TotalOrders, TotalUnitsSold, TotalRevenue və
AverageOrderValue çıxarılmalıdır.*/

select * from Sales.OrderDetails
select * from Sales.Orders

create view vw_MonthlySales
as
select
    year(o.OrderDate) as SalesYear,
    month(o.OrderDate) as SalesMonth,
    count(distinct o.OrderID) as TotalOrders,
    sum(od.Quantity) as TotalUnitsSold,
    sum(od.LineTotal) as TotalRevenue,
    sum(od.LineTotal) * 1.0 / count(distinct o.OrderID) as AverageOrderValue
from Sales.Orders o
inner join Sales.OrderDetails od
    on o.OrderID = od.OrderID
where o.OrderStatus = 'Completed'
group by
    year(o.OrderDate),
    month(o.OrderDate)

select * from vw_MonthlySales
order by SalesYear, SalesMonth

/*View Task 8 — Return analizi görünüşü
• Elə bir view yarat ki:
• Returns, Products, Categories cədvəllərini join etsin
• məhsul və kateqoriya üzrə qaytarılma göstəricilərini çıxartsın
• qaytarılan ümumi say və refund məbləğini hesablansın
• return analizi üçün hazır görünüş yaratsın
• Göstərilməlidir:
• ProductID
• ProductName
• CategoryName
• TotalReturns
• TotalUnitsReturned
• TotalRefundAmount
• İstifadə olunacaq mövzular:
VIEW, JOIN, AGGREGATE, GROUP BY
--
Approved returns əsas götürülməli, məhsul və kateqoriya üzrə TotalReturns, TotalUnitsReturned və
TotalRefundAmount hesablanmalıdır.*/

select * from Inventory.Categories
select * from Inventory.Products
select * from Sales.Returns

create view vw_ReturnAnalysis
as
select
    p.ProductID,
    p.ProductName,
    c.CategoryName,
    count(r.ReturnID) as TotalReturns,
    sum(r.ReturnQuantity) as TotalUnitsReturned,
    sum(r.RefundAmount) as TotalRefundAmount
from Sales.Returns r
inner join Inventory.Products p
    on r.ProductID = p.ProductID
inner join Inventory.Categories c
    on p.CategoryID = c.CategoryID
where r.ReturnStatus = 'Approved'
group by
    p.ProductID,
    p.ProductName,
    c.CategoryName

select * from vw_ReturnAnalysis
order by TotalRefundAmount desc