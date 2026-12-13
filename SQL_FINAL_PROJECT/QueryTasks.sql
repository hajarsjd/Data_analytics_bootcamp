-----------------------------------------------1. Customer Analytics------------------------------------------------------

/*Query Task 1 — Müştəri sifariş xülasəsi
• Elə bir sorğu yaz ki:
• Customers, Orders, Payments cədvəllərini join etsin
• müştərinin tam adını CONCAT() ilə birləşdirsin
• sifariş ilini və ayını YEAR() və MONTH() ilə çıxartsın
• hər müştəri üzrə ümumi sifariş sayı və ümumi ödənişi hesablansın
• yalnız 2-dən çox sifarişi olan müştərilər göstərilsin
• nəticə ümumi ödənişə görə azalan sıra ilə sıralansın
• İstifadə olunacaq mövzular:
JOIN, STRING FUNCTIONS, DATE FUNCTIONS, AGGREGATE, GROUP BY, HAVING
duzelishler:
Customers, Orders və Payments join edilməlidir. Müştərinin tam adı CONCAT() ilə göstərilməli, sifariş ili və
ayı YEAR()/MONTH() ilə çıxarılmalıdır. Hər müştəri üzrə sifariş sayı və yalnız Paid ödənişlərin ümumi məbləği
hesablanmalıdır. 2-dən çox Completed sifarişi olan müştərilər göstərilməli və nəticə ümumi ödənişə görə
azalan sıralanmalıdır.*/

select * from Sales.Customers
select * from Sales.Orders
select * from Sales.Payments

select 
	c.CustomerID,
	concat(c.FirstName, ' ' , c.LastName) as FullName,
	year(max(o.OrderDate)) as OrderYear,
	month(max(o.OrderDate)) as OrderMonth,
	count(distinct o.OrderID) as TotalOrders,
	sum
	(
        case
            when p.PaymentStatus = 'Paid' then p.Amount
            else 0
        end
    ) as TotalPayment
from Sales.Customers c
inner join Sales.Orders o 
on c.CustomerID = o.CustomerID 
left join Sales.Payments p
on o.OrderID = p.OrderID
where o.OrderStatus = 'Completed'
group by
	c.CustomerID,
	c.FirstName,
	c.LastName
having count(distinct o.OrderID) > 2
order by TotalPayment desc;


/*Query Task 2 — Son 6 ayda ən aktiv müştərilər
• Elə bir sorğu yaz ki:
• Customers, Orders, OrderDetails cədvəllərini join etsin
• yalnız son 6 ayda sifariş vermiş müştəriləri tapsın
• DATEADD() və ya DATEDIFF() istifadə etsin
• hər müştərinin sifariş sayı və ümumi alış məbləğini hesablasın
• ilk 5 ən aktiv müştərini göstərsin
• İstifadə olunacaq mövzular:
JOIN, DATE FUNCTIONS, AGGREGATE, GROUP BY, ORDER BY
--
Son 6 ayda Completed sifariş vermiş müştərilər tapılmalıdır. DATEADD() və ya DATEDIFF() istifadə
edilməlidir. Sifariş sayı və OrderDetails əsasında ümumi alış məbləği hesablanmalı, TOP 5 qaytarılmalıdır.*/

select * from Sales.Customers
select * from Sales.Orders
select * from Sales.OrderDetails

select 
	top 5
	c.CustomerID,
	c.FirstName,
	sum(d.LineTotal) as TotalPurchase,
	count(distinct o.OrderID) as TotalOrders
from Sales.Customers c
inner join Sales.Orders o 
on c.CustomerID = o.CustomerID 
inner join Sales.OrderDetails d
on o.OrderID = d.OrderID
where o.OrderStatus = 'Completed' and
	o.OrderDate >= dateadd(month,-6,getdate())
group by
	c.CustomerID,
	c.FirstName
order by TotalOrders desc;

/*Query Task 3 — Sifarişi olmayan müştərilər
• Elə bir sorğu yaz ki:
• Customers cədvəlindən sifariş verməmiş müştəriləri tapsın
• NOT EXISTS və ya NOT IN istifadə etsin
• müştərinin tam adını çıxartsın
• qeydiyyatdan neçə gün keçdiyini hesablansın
• nəticəni qeydiyyat tarixinə görə sıralasın
• İstifadə olunacaq mövzular:
SUBQUERY, DATE FUNCTIONS, STRING FUNCTIONS, ORDER BY
--
Customers cədvəlindən heç bir sifarişi olmayan müştərilər NOT EXISTS və ya NOT IN ilə tapılmalıdır. Tam ad
və qeydiyyatdan keçən gün sayı göstərilməlidir.*/

select * from Sales.Customers
select * from Sales.Orders

select
	CustomerID,
	concat(FirstName,' ',LastName) as FullName,
	datediff(day, c.RegistrationDate, getdate()) AS DaysRegistered

from Sales.Customers c
where not exists 
	(select 1 from Sales.Orders o
	where c.CustomerID = o.CustomerID)
order by DaysRegistered desc;

/*Query Task 4 — Müştərilərin xərcləməyə görə sıralanması
• Elə bir sorğu yaz ki:
• Customers, Orders, OrderDetails cədvəllərini join etsin
• hər müştərinin ümumi xərclədiyi məbləği hesablansın
• müştəriləri xərcləməyə görə sıralasın
• RANK() və DENSE_RANK() istifadə etsin
• İstifadə olunacaq mövzular:
JOIN, AGGREGATE, WINDOW FUNCTIONS
--
Completed sifarişlərin OrderDetails üzrə ümumi satış məbləği hesablanmalı və RANK() və DENSE_RANK() ilə
sıralanmalıdır.*/

select * from Sales.Customers
select * from Sales.Orders
select * from Sales.OrderDetails

select 
	c.CustomerID,
	concat(FirstName,' ',LastName) as FullName,
	dense_rank() over(order by sum(d.LineTotal) desc) as DenseRankPosition,
	rank() over(order by sum(d.LineTotal) desc) as RankPosition
from Sales.Customers c
inner join Sales.Orders o
on c.CustomerID = o.CustomerID 
inner join Sales.OrderDetails d
on o.OrderID = d.OrderID
where o.OrderStatus = 'Completed'
group by c.CustomerID,
		 concat(FirstName,' ',LastName)


/*Query Task 5 — Hər müştərinin son sifarişi
• Elə bir sorğu yaz ki:
• Customers və Orders cədvəllərini join etsin
• sifarişləri tarixə görə sıralasın
• hər müştəri üçün yalnız ən son sifarişi çıxartsın
• ROW_NUMBER() və PARTITION BY istifadə etsin
• İstifadə olunacaq mövzular:
JOIN, WINDOW FUNCTIONS, PARTITION BY
--ROW_NUMBER() OVER(PARTITION BY CustomerID ORDER BY OrderDate DESC) istifadə edilməli və hər
müştəri üçün yalnız son sifariş qaytarılmalıdır.*/

select * from Sales.Customers
select * from Sales.Orders

with cte_CustomersOrders as 
(
select
	c.CustomerID,
	o.OrderID,
	o.OrderDate,
	row_number() over(partition by c.CustomerID order by OrderDate desc) as RowNumber
from Sales.Customers c
inner join Sales.Orders o
on c.CustomerID = o.CustomerID
)
select * from cte_CustomersOrders
where RowNumber = 1

---------------------------------------------2. Sales & Revenue Analytics------------------------------------------------------------------------

/*Query Task 6 — Kateqoriya üzrə satış analizi
• Elə bir sorğu yaz ki:
• Categories, Products, OrderDetails cədvəllərini join etsin
• hər kateqoriya üzrə satış miqdarı və gəliri hesablansın
• orta satış qiyməti hesablan-sın
• yalnız yüksək satışlı kateqoriyalar göstərilsin
• kateqoriya adı UPPER() ilə formatlansın
• İstifadə olunacaq mövzular:
JOIN, AGGREGATE, GROUP BY, HAVING, STRING FUNCTIONS
--
Completed sifarişlər əsasında kateqoriya üzrə satılan vahid, satış gəliri və orta satış qiyməti hesablanmalıdır.
Yalnız satış gəliri orta kateqoriya gəlirindən yüksək olan kateqoriyalar göstərilməlidir. Kateqoriya adı UPPER()
ilə çıxarılmalıdır.*/

----burda cox cetinlik cekdim

select * from Inventory.Categories
select * from Inventory.Products
select * from Sales.OrderDetails
select * from Sales.Orders

select
    c.CategoryID,
    upper(c.CategoryName) as CategoryName,
    avg(od.UnitPrice) as AvgSalePrice,
    sum(od.Quantity) as SalesQuantity,
    sum(od.LineTotal) as SalesTotal
from Inventory.Categories c
inner join Inventory.Products p
    on c.CategoryID = p.CategoryID
inner join Sales.OrderDetails od
    on p.ProductID = od.ProductID
inner join Sales.Orders o
    on od.OrderID = o.OrderID
where o.OrderStatus = 'Completed'
group by c.CategoryID, c.CategoryName
having sum(od.LineTotal) >
(
    select avg(CategoryRevenue)
    from
    (
        select
            sum(od2.LineTotal) as CategoryRevenue
        from Inventory.Products p2
        inner join Sales.OrderDetails od2
            on p2.ProductID = od2.ProductID
        inner join Sales.Orders o2
            on od2.OrderID = o2.OrderID
        where o2.OrderStatus = 'Completed'
        group by p2.CategoryID
    ) as CategorySales
);

/*Query Task 7 — Endirimli sifarişlərin analizi
• Elə bir sorğu yaz ki:
• Orders, OrderDetails, Customers, Campaigns cədvəllərini join etsin
• kampaniyalı sifarişləri tapsın
• sifariş ayını və ilini çıxartsın
• ümumi endirim və yekun satış hesablasın
• yalnız böyük məbləğli sifarişləri göstərsin
• İstifadə olunacaq mövzular:
JOIN, DATE FUNCTIONS, SUM, GROUP BY, HAVING
--
CampaignID olan və kampaniya tarix/status şərtlərinə uyğun Completed sifarişlər analiz edilməlidir. Sifariş
ili/ayı, ümumi endirim məbləği və yekun satış məbləği hesablanmalıdır. Yalnız yekun məbləği bütün
Completed sifarişlərin orta sifariş məbləğindən yüksək olan sifarişlər göstərilməlidir.*/

select * from Sales.Customers
select * from Marketing.Campaigns
select * from Sales.OrderDetails
select * from Sales.Orders


select 	
	c.CustomerID,
	concat(c.FirstName, ' ', c.LastName) as FullName,
	o.OrderID,
	year(o.OrderDate) as OrderYear,
	month(o.OrderDate) as OrderMonth,
	sum(od.Quantity * od.UnitPrice * od.DiscountPercent / 100) as TotalDiscount,
	sum(od.Quantity * od.UnitPrice - od.Quantity * od.UnitPrice * od.DiscountPercent / 100) as TotalSales
from Sales.Orders o
inner join Sales.Customers c
on o.CustomerID = c.CustomerID
inner join Marketing.Campaigns m
on o.CampaignID = m.CampaignID
inner join Sales.OrderDetails od
on o.OrderID = od.OrderID
where o.OrderStatus = 'Completed' 
and m.CampaignStatus = 'Active' 
and o.OrderDate between m.StartDate and m.EndDate
and m.CampaignID is not null
group by c.CustomerID,
c.FirstName,
c.LastName,
o.OrderID,
o.OrderDate
having sum(od.Quantity * od.UnitPrice - od.Quantity * od.UnitPrice * od.DiscountPercent / 100) > (
select avg(x.OrderTotal) from 
	(select 
	sum(od2.Quantity * od2.UnitPrice -
    od2.Quantity * od2.UnitPrice * od2.DiscountPercent / 100) as OrderTotal
	from Sales.Orders o2 
	inner join Sales.OrderDetails od2 
	on o2.OrderID = od2.OrderID
	where o2.OrderStatus = 'Completed'
	group by o2.OrderID
	) as x
)

/*Query Task 8 — CTE ilə aylıq satış xülasəsi
• Elə bir sorğu yaz ki:
• CTE daxilində aylıq satışları hesablasın
• sifariş sayı, ümumi satış və orta sifariş məbləğini çıxartsın
• yalnız orta aylıq satışdan yüksək olan ayları göstərsin
• İstifadə olunacaq mövzular:
CTE, GROUP BY, AGGREGATE, SUBQUERY
--
CTE daxilində ay üzrə Completed satışlar hesablanmalıdır. Sifariş sayı, satılan vahid, ümumi satış və orta
sifariş dəyəri çıxarılmalıdır. Yalnız orta aylıq satış gəlirindən yüksək gəlirə malik aylar göstərilməlidir.*/

select * from Sales.OrderDetails
select * from Sales.Orders

with cte_MonthlySales as (
select 
	year(o.OrderDate) as OrderYear, 
	month(o.OrderDate) as OrderMonth,
	count(distinct o.OrderID) as OrderCount,
	sum(od.Quantity) as SalesQuantity,
	sum(od.LineTotal) as TotalSales,
	sum(od.LineTotal)/count(distinct o.OrderID) as AvgSales
from Sales.OrderDetails od 
inner join Sales.Orders o
on od.OrderID = o.OrderID
where o.OrderStatus = 'Completed' 
group by year(o.OrderDate) , month(o.OrderDate)
)
select * from cte_MonthlySales
where TotalSales > (select avg(TotalSales) from cte_MonthlySales)

/*Query Task 9 — Saat üzrə satış analizi
• Elə bir sorğu yaz ki:
• Orders və OrderDetails cədvəllərini join etsin
• saat üzrə satışları çıxartsın
• hər saat üzrə sifariş sayı və gəliri hesablasın
• İstifadə olunacaq mövzular:
DATEPART, GROUP BY, AGGREGATE
--
Orders və OrderDetails join edilməli, Completed sifarişlər DATEPART(HOUR, OrderDate) üzrə qruplaşdırılmalı,
hər saat üzrə sifariş sayı və gəlir hesablanmalıdır.*/


select * from Sales.OrderDetails
select * from Sales.Orders


select 
	datepart(hour, o.OrderDate) OrderHour,
	count(distinct o.OrderID) as OrderCount,
	sum(od.LineTotal) as TotalSales
from Sales.OrderDetails od 
inner join Sales.Orders o
on od.OrderID = o.OrderID
where o.OrderStatus = 'Completed' 
group by datepart(hour, o.OrderDate)

/*Query Task 10 — Filial və kateqoriya üzrə satış matrisi
• Elə bir sorğu yaz ki:
• Branches, Orders, OrderDetails, Products, Categories cədvəllərini join etsin
• filial + kateqoriya üzrə satışları hesablasın
• hər kombinasiya üzrə satış miqdarı və gəliri çıxartsın
• İstifadə olunacaq mövzular:
MULTIPLE JOIN, GROUP BY, AGGREGATE
--
Branches, Orders, OrderDetails, Products və Categories join edilməli, yalnız Completed sifarişlər
filial+kateqoriya üzrə qruplaşdırılmalı və satış miqdarı ilə gəlir çıxarılmalıdır.*/

select * from Inventory.Categories
select * from Inventory.Products
select * from Management.Branches
select * from Sales.OrderDetails
select * from Sales.Orders

select 
	b.BranchID,
	b.BranchName,
	c.CategoryID,
	c.CategoryName,
	sum(od.Quantity) as SalesQuantity,
	sum(od.LineTotal) as Totalsales
from Sales.Orders o
inner join Sales.OrderDetails od
on o.OrderID = od.OrderID
inner join Management.Branches b
on o.BranchID = b.BranchID 
inner join Inventory.Products p
on od.ProductID = p.ProductID
inner join Inventory.Categories c
on p.CategoryID = c.CategoryID
where o.OrderStatus = 'Completed' 
group by 	b.BranchID,
	b.BranchName,
	c.CategoryID,
	c.CategoryName

/*Query Task 11 — Rəhbərlik üçün KPI hesabatı
• Elə bir sorğu yaz ki:
• Orders, OrderDetails, Customers, Products, Returns cədvəllərindən istifadə etsin
• ümumi gəlir, sifariş sayı, müştəri sayı hesablasın
• orta sifariş dəyəri və return rate çıxartsın
• bütün KPI-ları bir nəticədə göstərsin
• İstifadə olunacaq mövzular:
AGGREGATE, CASE, KPI ANALYSIS
--
Bir nəticədə Completed sifariş sayı, ümumi satış gəliri, unikal müştəri sayı, orta sifariş dəyəri və return rate
göstərilməlidir. Ödəniş və return join-lərində double-counting yaranmamalıdır; lazım gəldikdə əvvəlcədən
aggregate edilmiş CTE/subquery istifadə edilməlidir.*/

select * from Sales.Customers
select * from Inventory.Products
select * from Sales.Returns
select * from Sales.OrderDetails
select * from Sales.Orders

with cte_KPI as (
select 
	count(distinct c.CustomerID) as CustCount,
	count(distinct o.OrderID) as OrderCount,
	sum(od.LineTotal) as Totalsales,
	sum(od.LineTotal)/count(distinct o.OrderID) as AvgSales
from Sales.Orders o
inner join Sales.OrderDetails od
on o.OrderID = od.OrderID
inner join Sales.Customers c
on o.CustomerID = c.CustomerID
inner join Inventory.Products p
on od.ProductID = p.ProductID
where o.OrderStatus = 'Completed')
,
cte_Returns as (
    select
		count(distinct r.OrderID) as ReturnedOrders
    from Sales.Returns r
	inner join Sales.Orders o2
	on r.OrderID = o2.OrderID
    where ReturnStatus = 'Approved' and o2.OrderStatus = 'Completed'
)
select 
	 ck.CustCount,
    ck.OrderCount,
    ck.TotalSales,
    ck.AvgSales,
    cr.ReturnedOrders,
	ReturnRate = case when ck.OrderCount > 0 
				then cr.ReturnedOrders * 100.0 / ck.OrderCount
				else 0
			end
	from cte_KPI ck
cross join cte_Returns cr

--------------------------------------------------3. Inventory & Product Analytics--------------------------------------------------------

/*Query Task 12 — Stok kritik məhsulların analizi
• Elə bir sorğu yaz ki:
• Products, StockMovements, Branches cədvəllərini join etsin
• kritik stok səviyyəsində olan məhsulları tapsın
• filial üzrə daxilolma və çıxışı ayrıca hesablansın
• məhsul adı və kodu birləşdirilsin
• İstifadə olunacaq mövzular:
JOIN, CASE, STRING FUNCTIONS, AGGREGATE
--
Products, StockMovements və Branches istifadə edilməlidir. UnitsInStock <= ReorderLevel olan məhsullar
tapılmalı, filial üzrə IN və OUT hərəkətləri ayrıca hesablanmalı, məhsul kodu və adı birləşdirilməlidir.*/

select * from Management.Branches
select * from Inventory.Products
select * from Inventory.StockMovements

select 
	b.BranchName,
	concat(p.ProductCode,' - ',p.ProductName) as ProductInfo,
	sum(case
    when sm.MovementType = 'IN' then sm.Quantity
    else 0
end) as TotalIN,
	sum(case
    when sm.MovementType = 'OUT' then sm.Quantity
    else 0
end) as TotalOUT
from Inventory.Products p
left join Inventory.StockMovements sm
on p.ProductID = sm.ProductID
left join Management.Branches b
on sm.BranchID = b.BranchID
where p.UnitsInStock <= p.ReorderLevel
group by b.BranchName,p.ProductCode,p.ProductName

/*Query Task 13 — Subquery ilə orta qiymətdən baha məhsullar
• Elə bir sorğu yaz ki:
• Products, Categories, Suppliers cədvəllərini join etsin
• orta qiyməti subquery ilə hesablansın
• yalnız bu qiymətdən yüksək məhsulları göstərsin
• İstifadə olunacaq mövzular:
SUBQUERY, JOIN
--
Products, Categories və Suppliers join edilməli, UnitPrice orta məhsul qiymətindən yüksək olan məhsullar
subquery ilə tapılmalıdır.*/

select * from Management.Suppliers
select * from Inventory.Products
select * from Inventory.Categories

select 
p.ProductID,
p.ProductName,
p.UnitPrice,
c.CategoryName,
s.SupplierName
from Inventory.Products p
inner join Inventory.Categories c
on p.CategoryID = c.CategoryID
inner join Management.Suppliers s
on p.SupplierID = s.SupplierID
where p.UnitPrice > (select avg(UnitPrice) from Inventory.Products)

/*Query Task 14 — CTE ilə ən çox satılan məhsullar
• Elə bir sorğu yaz ki:
• CTE daxilində məhsul satışlarını hesablasın
• ən çox satılan ilk 5 məhsulu çıxartsın
• kateqoriya ilə birlikdə göstərsin
• İstifadə olunacaq mövzular:
CTE, GROUP BY, ORDER BY
--
CTE daxilində Completed sifarişlər üzrə məhsul satışları hesablanmalı və ilk 5 məhsul kateqoriyası ilə birlikdə
göstərilməlidir.*/

select * from Inventory.Categories
select * from Inventory.Products
select * from Sales.OrderDetails
select * from Sales.Orders

with cte_ProductSales as (
select 
	c.CategoryID,
	c.CategoryName,
	p.ProductID,
	p.ProductName,
	sum(od.Quantity) as totalSales
from Sales.Orders o
inner join Sales.OrderDetails od
on o.OrderID = od.OrderID
inner join Inventory.Products p
on od.ProductID = p.ProductID
inner join Inventory.Categories c
on p.CategoryID = c.CategoryID
where o.OrderStatus = 'Completed'
group by 	c.CategoryID,
			c.CategoryName,
			p.ProductID,
			p.ProductName

)
select top 5 * from cte_ProductSales
order by totalSales desc,ProductID asc

/*Query Task 15 — Birlikdə alınan məhsulların analizi
• Elə bir sorğu yaz ki:
• OrderDetails cədvəlini self join etsin
• eyni sifarişdə birlikdə alınan məhsulları tapsın
• hər cütün neçə dəfə birlikdə alındığını hesablasın
• İstifadə olunacaq mövzular:
SELF JOIN, GROUP BY, AGGREGATE
--
OrderDetails self join edilməli, eyni sifarişdə olan məhsul cütləri tapılmalı, eyni cütün neçə fərqli sifarişdə
birlikdə alındığı hesablanmalıdır. Eyni cüt iki dəfə göstərilməməlidir.*/
	     
select * from Sales.OrderDetails

select 
	od1.ProductID,
	od2.ProductID,
	count(distinct od1.OrderID) as OrderCount
from Sales.OrderDetails od1
join Sales.OrderDetails od2
on od1.OrderID = od2.OrderID and od1.ProductID < od2.ProductID
group by 
	od1.ProductID,
	od2.ProductID

--------------------------------------------------4. Operational & Return Analytics----------------------------------------------------------------

/*Query Task 16 — İşçilərin filial performansı
• Elə bir sorğu yaz ki:
• Employees, Orders, OrderDetails, Branches cədvəllərini join etsin
• hər işçi üzrə sifariş sayı və satış məbləğini hesablasın
• işə qəbuldan keçən illəri hesablansın
• yalnız yüksək performanslı işçiləri göstərsin
• İstifadə olunacaq mövzular:
JOIN, DATE FUNCTIONS, AGGREGATE, HAVING
--
Employees, Orders, OrderDetails və Branches join edilməli, Completed sifarişlər üzrə hər işçinin sifariş sayı
və satış gəliri hesablanmalıdır. İşə qəbuldan keçən illər DATEDIFF() ilə hesablanmalı, yalnız satış gəliri orta
işçi satış gəlirindən yüksək olan işçilər göstərilməlidir.*/

select * from Hr.Employees
select * from Management.Branches
select * from Sales.OrderDetails
select * from Sales.Orders


with cte_AvgSales as(
	select sum(LineTotal) as TotalSales,e1.EmployeeID from Sales.OrderDetails od1
	inner join Sales.Orders o1
	on o1.OrderID = od1.OrderID
	inner join Hr.Employees e1
	on o1.EmployeeID = e1.EmployeeID
	where o1.OrderStatus = 'Completed'
	group by e1.EmployeeID
)
select 
	e.EmployeeID,
	count(distinct o.OrderID) as OrderCount,
	sum(od.LineTotal) as TotalSales,
	b.BranchName,
	datediff(year,e.HireDate,getdate()) as YearsWorked
from Sales.Orders o
inner join Sales.OrderDetails od
on o.OrderID = od.OrderID
inner join Management.Branches b
on o.BranchID = b.BranchID
inner join Hr.Employees e
on o.EmployeeID = e.EmployeeID
where o.OrderStatus = 'Completed'
group by e.EmployeeID,
		 datediff(year,e.HireDate,getdate()),
		 b.BranchName
having sum(od.LineTotal) > (select avg(TotalSales) from cte_AvgSales)


/*Query Task 17 — Return analizi
• Elə bir sorğu yaz ki:
• Returns, Products, Orders, Customers cədvəllərini join etsin
• qaytarılan məhsulları göstərsin
• qaytarma səbəbinin hissəsini çıxartsın
• məhsul üzrə return sayı və refund məbləğini hesablasın
• İstifadə olunacaq mövzular:
JOIN, STRING FUNCTIONS, GROUP BY, HAVING
--
Returns, Products, Orders və Customers join edilməli, Approved returns əsas götürülməlidir. Məhsul üzrə
return sayı, qaytarılan vahid və refund məbləği hesablanmalı, ReturnReason-un ilk hissəsi
LEFT()/CHARINDEX() ilə çıxarılmalıdır.*/

select * from Inventory.Products
select * from Sales.Customers
select * from Sales.Returns
select * from Sales.Orders

------tam deyillllllll 

select 
 p.ProductID,
 p.ProductName,
 case
 when charindex('-', r.ReturnReason) > 0 then
 left(r.ReturnReason, charindex('-', r.ReturnReason) - 1) 
 else r.ReturnReason
 end as ReasonPart,
 count(r.ReturnID) as ReturnCount,
sum(r.ReturnQuantity) as ReturnedQuantity,
sum(r.RefundAmount) as TotalRefund
from Sales.Orders o
inner join  Sales.Returns r
on o.OrderID = r.OrderID
inner join Sales.Customers c
on o.CustomerID = c.CustomerID
inner join Inventory.Products p
on r.ProductID = p.ProductID
where r.ReturnStatus = 'Approved'
group by p.ProductID,p.ProductName, case
 when charindex('-', r.ReturnReason) > 0 then
 left(r.ReturnReason, charindex('-', r.ReturnReason) - 1) 
 else r.ReturnReason
end
having count(r.ReturnID) = 1


/*Query Task 18 — Ödəniş üsulu və şəhər üzrə analiz
• Elə bir sorğu yaz ki:
• Payments, Orders, Customers cədvəllərini join etsin
• yalnız uğurlu ödənişləri nəzərə alsın
• şəhər və ödəniş üsulu üzrə qruplaşdırsın
• əməliyyat sayı və ümumi məbləği hesablansın
• şəhər UPPER(), payment method LOWER() ilə formatlansın
• İstifadə olunacaq mövzular:
JOIN, WHERE, STRING FUNCTIONS, GROUP BY, AGGREGATE
--
Yalnız Paid ödənişlər nəzərə alınmalıdır. Şəhər və PaymentMethod üzrə əməliyyat sayı və ümumi məbləğ
hesablanmalı, şəhər UPPER(), payment method LOWER() ilə formatlanmalıdır.*/

select * from Sales.Payments
select * from Sales.Orders
select * from Sales.Customers

select 
	upper(c.City),
	lower(p.PaymentMethod),
	count(distinct p.PaymentID) as PayCount,
	sum(p.Amount) as TotalPay
from Sales.Payments p
inner join Sales.Orders o
on p.OrderID = o.OrderID
inner join Sales.Customers c
on o.CustomerID = c.CustomerID
where p.PaymentStatus = 'Paid'
group by 	
	c.City,
	p.PaymentMethod