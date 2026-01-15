-- =====================================================================
-- Inventory Management System - DML & Test File
-- =====================================================================

USE InventoryDB;
GO

-- 1. Sample Data Insertion
INSERT INTO Categories (CategoryName) VALUES ('Hardware'), ('Network Device'), ('Peripheral');
INSERT INTO Suppliers (SupplierName, ContactPerson, Phone) 
VALUES ('Tech Distro', 'Mr. Rahim', '01711...'), ('Global IT', 'Ms. Sumi', '01822...');

-- 2. Add Products using Stored Procedure
EXEC spAddNewProduct 'Logitech Mouse', 3, 1, 1200, 20;
EXEC spAddNewProduct 'Monitor 22 inch', 1, 2, 15000, 5;
EXEC spAddNewProduct 'Cisco Router', 2, 2, 8000, 10;
GO

-- 3. Check Initial Inventory Status
SELECT * FROM vInventoryStatus;

-- 4. Adding more stock via StockIn table (Triggers the update)
INSERT INTO StockIn (ProductID, QuantityAdded) VALUES (1, 10); 
INSERT INTO StockIn (ProductID, QuantityAdded) VALUES (2, 5); 
GO

-- 5. Test Function: Get stock for Product ID 1
SELECT dbo.fnGetProductStock(1) AS CurrentStockForMouse;

-- 6. Final Join Query: See which supplier provides which category
SELECT DISTINCT s.SupplierName, c.CategoryName
FROM Products p
JOIN Suppliers s ON p.SupplierID = s.SupplierID
JOIN Categories c ON p.CategoryID = c.CategoryID;
GO

-- 7. Audit: See total inventory value
SELECT SUM(TotalValue) AS WarehouseTotalAsset FROM vInventoryStatus;
GO