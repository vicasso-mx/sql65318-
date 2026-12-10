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
-- Create a large Orders table without indexes
CREATE TABLE dbo.Orders (
    
OrderID INT IDENTITY(1,1) NOT NULL,
    
CustomerID INT NOT NULL,
    
OrderDate DATETIME NOT NULL,
    
ShipDate DATETIME NULL,
    
OrderTotal DECIMAL(18,2) NOT NULL,
    
OrderStatus VARCHAR(20) NOT NULL,
    
ShipCity VARCHAR(50) NOT NULL,
    
ShipRegion VARCHAR(50) NULL,
    
ProductCategory VARCHAR(50) NOT NULL
);
GO
-- Populate with 500,000 rows
INSERT INTO dbo.Orders (CustomerID, OrderDate, ShipDate, OrderTotal,
 
OrderStatus, ShipCity, ShipRegion, ProductCategory)
SELECT 
    
ABS(CHECKSUM(NEWID())) % 10000 + 1,
    
DATEADD(DAY, -ABS(CHECKSUM(NEWID())) % 1095, GETDATE()),
    
DATEADD(DAY, ABS(CHECKSUM(NEWID())) % 7, DATEADD(DAY, -
ABS(CHECKSUM(NEWID())) % 1095, GETDATE())),
    
ABS(CHECKSUM(NEWID())) % 5000 + 10.00,

    
CASE ABS(CHECKSUM(NEWID())) % 4
        
WHEN 0 THEN 'Pending'
        
WHEN 1 THEN 'Shipped'
        
WHEN 2 THEN 'Delivered'
        
ELSE 'Cancelled'
    
END,
    
CASE ABS(CHECKSUM(NEWID())) % 10
        
WHEN 0 THEN 'Seattle'
        
WHEN 1 THEN 'Portland'
        
WHEN 2 THEN 'San Francisco'
        
WHEN 3 THEN 'Los Angeles'
        
WHEN 4 THEN 'Denver'
        
WHEN 5 THEN 'Chicago'
        
WHEN 6 THEN 'New York'
        
WHEN 7 THEN 'Boston'
        
WHEN 8 THEN 'Miami'
        
ELSE 'Dallas'
    
END,
    
CASE ABS(CHECKSUM(NEWID())) % 4
        
WHEN 0 THEN 'West'
        
WHEN 1 THEN 'Midwest'
        
WHEN 2 THEN 'East'
        
ELSE 'South'
    
END,
    
CASE ABS(CHECKSUM(NEWID())) % 5
        
WHEN 0 THEN 'Electronics'
        
WHEN 1 THEN 'Clothing'
        
WHEN 2 THEN 'Home Goods'
        
WHEN 3 THEN 'Books'
        
ELSE 'Sporting Goods'
    
END
FROM sys.all_columns c1
CROSS JOIN sys.all_columns c2;
GO
