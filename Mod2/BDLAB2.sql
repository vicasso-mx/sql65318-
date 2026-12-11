USE master;
GO
IF EXISTS (SELECT name FROM sys.databases WHERE name = 'IndexTuningLab')
BEGIN
    
ALTER DATABASE IndexTuningLab SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    
DROP DATABASE IndexTuningLab;
END
GO
CREATE DATABASE IndexTuningLab;
GO


USE IndexTuningLab;
GO

ALTER DATABASE IndexTuningLab SET RECOVERY SIMPLE;
GO

SET NOCOUNT ON;
SET IMPLICIT_TRANSACTIONS OFF;

IF @@TRANCOUNT <> 0
    THROW 50001, 'Ejecuta la carga en una sesión sin transacciones abiertas.', 1;

DECLARE @TotalFilas    int = 500000;
DECLARE @TamanoLote    int = 10000;
DECLARE @Cargadas      bigint = (SELECT COUNT_BIG(*) FROM dbo.Orders);
DECLARE @FilasDelLote  int;
DECLARE @Hoy           datetime = GETDATE();

IF @Cargadas > @TotalFilas
    THROW 50002, 'Orders ya supera las 500,000 filas previstas.', 1;

WHILE @Cargadas < @TotalFilas
BEGIN
    SET @FilasDelLote =
        CASE WHEN @TotalFilas - @Cargadas < @TamanoLote
             THEN @TotalFilas - @Cargadas
             ELSE @TamanoLote
        END;

    INSERT INTO dbo.Orders
        (CustomerID, OrderDate, ShipDate, OrderTotal,
         OrderStatus, ShipCity, ShipRegion, ProductCategory)
    SELECT TOP (@FilasDelLote)
        ABS(CHECKSUM(NEWID()) % 10000) + 1,

        DATEADD(DAY, -ABS(CHECKSUM(NEWID()) % 1095), @Hoy),

        DATEADD(DAY, ABS(CHECKSUM(NEWID()) % 7),
            DATEADD(DAY, -ABS(CHECKSUM(NEWID()) % 1095), @Hoy)),

        ABS(CHECKSUM(NEWID()) % 5000) + 10.00,

        CHOOSE(1 + ABS(CHECKSUM(NEWID()) % 4),
            'Pending', 'Shipped', 'Delivered', 'Cancelled'),

        CHOOSE(1 + ABS(CHECKSUM(NEWID()) % 10),
            'Seattle', 'Portland', 'San Francisco', 'Los Angeles', 'Denver',
            'Chicago', 'New York', 'Boston', 'Miami', 'Dallas'),

        CHOOSE(1 + ABS(CHECKSUM(NEWID()) % 4),
            'West', 'Midwest', 'East', 'South'),

        CHOOSE(1 + ABS(CHECKSUM(NEWID()) % 5),
            'Electronics', 'Clothing', 'Home Goods', 'Books', 'Sporting Goods')
    FROM sys.all_columns AS c1
    CROSS JOIN sys.all_columns AS c2;

    SET @Cargadas += @@ROWCOUNT;
    CHECKPOINT;
END;

-- Verificar el total y los dos predicados que antes devolvían cero filas.
SELECT
    COUNT_BIG(*) AS TotalOrdenes,
    COUNT_BIG(CASE WHEN OrderStatus = 'Shipped' AND ShipCity = 'Seattle'
                   THEN 1 END) AS Consulta2_ShippedSeattle,
    COUNT_BIG(CASE WHEN OrderStatus = 'Delivered'
                    AND OrderTotal BETWEEN 1000 AND 2000
                   THEN 1 END) AS Consulta4_DeliveredEnRango
FROM dbo.Orders;
GO