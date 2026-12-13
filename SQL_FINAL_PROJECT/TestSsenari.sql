
--tekrar mehsul elave edilmesi
exec p_AddProduct
    @ProductCode = 'PRD001',
    @ProductName = 'Test Product',
    @CategoryID = 1,
    @SupplierID = 1,
    @UnitPrice = 100,
    @CostPrice = 70,
    @UnitsInStock = 20,
    @ReorderLevel = 5,
    @Weight = 1,
    @Color = 'Black',
    @Size = 'Medium';

--menfi mehsul elave edilmesi
exec p_AddProduct
    @ProductCode = 'TEST999',
    @ProductName = 'Negative Price Test',
    @CategoryID = 1,
    @SupplierID = 1,
    @UnitPrice = -100,
    @CostPrice = 70,
    @UnitsInStock = 20,
    @ReorderLevel = 5,
    @Weight = 1,
    @Color = 'Black',
    @Size = 'Medium';

--menfi anbar qaligi
exec p_AddProduct
    @ProductCode = 'TEST998',
    @ProductName = 'Negative Stock Test',
    @CategoryID = 1,
    @SupplierID = 1,
    @UnitPrice = 100,
    @CostPrice = 70,
    @UnitsInStock = -10,
    @ReorderLevel = 5,
    @Weight = 1,
    @Color = 'Black',
    @Size = 'Medium';

--Sehv Category ID
exec p_AddProduct
    @ProductCode = 'TEST997',
    @ProductName = 'Invalid Category Test',
    @CategoryID = 9999,
    @SupplierID = 1,
    @UnitPrice = 100,
    @CostPrice = 70,
    @UnitsInStock = 20,
    @ReorderLevel = 5,
    @Weight = 1,
    @Color = 'Black',
    @Size = 'Medium';