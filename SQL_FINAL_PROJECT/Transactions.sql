
create procedure usp_CompleteOrder
    @OrderID int
as
begin
    set nocount on;
    set xact_abort on;

    begin try
        begin transaction;

        -- sifarişin mövcudluğunu və statusunu yoxlayırıq
        if not exists (
            select 1
            from Sales.Orders 
            where OrderID = @OrderID
              and OrderStatus = 'Pending'
        )
        begin
            throw 50001, 'Sifaris movcud deyil ve ya Pending statusunda deyil!', 1;
        end;

        -- sifarişdə məhsul olub-olmadığını yoxlayırıq
        if not exists (
            select 1
            from Sales.OrderDetails
            where OrderID = @OrderID
        )
        begin
            throw 50002, 'Sifarisde mehsul yoxdur!', 1;
        end;

        -- filialı əldə edirik
        declare @BranchID int;

        select @BranchID = BranchID
        from Sales.Orders
        where OrderID = @OrderID;

        -- anbarda kifayət qədər məhsul olub-olmadığını yoxlayırıq
        if exists (
            select 1
            from Inventory.Products p 
            inner join (
                select
                    ProductID,
                    sum(Quantity) as TotalQuantity
                from Sales.OrderDetails
                where OrderID = @OrderID
                group by ProductID
            ) od
                on p.ProductID = od.ProductID
            where p.UnitsInStock < od.TotalQuantity
        )
        begin
            throw 50003, 'Anbarda kifayet qeder mehsul yoxdur!', 1;
        end;

        -- anbar qalığını azaldırıq
        update p
        set p.UnitsInStock = p.UnitsInStock - od.TotalQuantity
        from Inventory.Products p
        inner join (
            select
                ProductID,
                sum(Quantity) as TotalQuantity
            from Sales.OrderDetails
            where OrderID = @OrderID
            group by ProductID
        ) od
            on p.ProductID = od.ProductID;

        -- stok hərəkətləri cədvəlinə çıxış qeydi əlavə edirik
        insert into Inventory.StockMovements
        (
            ProductID,
            BranchID,
            MovementType,
            Quantity,
            MovementDate,
            ReferenceType,
            ReferenceID,
            Note
        )
        select
            ProductID,
            @BranchID,
            'OUT',
            sum(Quantity),
            getdate(),
            'Order',
            @OrderID,
            'Order completed'
        from Sales.OrderDetails
        where OrderID = @OrderID
        group by ProductID;

        -- sifarişin statusunu dəyişirik
        update Sales.Orders
        set OrderStatus = 'Completed'
        where OrderID = @OrderID;

        commit transaction;

        print 'Sifaris ugurla tamamlandi!';

    end try

    begin catch
        if @@trancount > 0
            rollback transaction;

        throw;
    end catch
end;

exec usp_CompleteOrder @OrderID = 11;

select *
from Sales.Orders
where OrderID = 11;

select *
from Inventory.Products;

select *
from Inventory.StockMovements
where ReferenceID = 1
  and ReferenceType = 'Order';