--Database Name
CREATE DATABASE  InventoryManagementSystem
GO
USE InventoryManagementSystem
GO

-- =====================================================================
-- Inventory Management System - DDL File
-- =====================================================================

-- 1. Categories Table (3NF)
CREATE TABLE Categories (
    CategoryID INT PRIMARY KEY IDENTITY(1,1),
    CategoryName NVARCHAR(50) NOT NULL
);
GO

-- 2. Suppliers Table (3NF)
CREATE TABLE Suppliers (
    SupplierID INT PRIMARY KEY IDENTITY(1,1),
    SupplierName NVARCHAR(100) NOT NULL,
    ContactPerson NVARCHAR(50),
    Phone NVARCHAR(20)
);
GO

-- 3. Products Table
CREATE TABLE Products (
    ProductID INT PRIMARY KEY IDENTITY(1,1),
    ProductName NVARCHAR(100) NOT NULL,
    CategoryID INT FOREIGN KEY REFERENCES Categories(CategoryID),
    SupplierID INT FOREIGN KEY REFERENCES Suppliers(SupplierID),
    Price MONEY NOT NULL,
    StockQuantity INT DEFAULT 0
);
GO

-- 4. StockIn Table (To track when inventory is added)
CREATE TABLE StockIn (
    StockInID INT PRIMARY KEY IDENTITY(1,1),
    ProductID INT FOREIGN KEY REFERENCES Products(ProductID),
    QuantityAdded INT NOT NULL,
    DateAdded DATETIME DEFAULT GETDATE()
);
GO

-- Function to get current stock of a specific product
CREATE FUNCTION fnGetProductStock(@PID INT)
RETURNS INT
AS
BEGIN
    RETURN (SELECT StockQuantity FROM Products WHERE ProductID = @PID);
END;
GO


-- Procedure to register a new product
CREATE PROCEDURE spAddNewProduct
    @Name NVARCHAR(100), @CatID INT, @SuppID INT, @Price MONEY, @InitialStock INT
AS
BEGIN
    INSERT INTO Products (ProductName, CategoryID, SupplierID, Price, StockQuantity)
    VALUES (@Name, @CatID, @SuppID, @Price, @InitialStock);
END;
GO



-- Trigger to auto-update Product Stock when new stock is added to StockIn table
CREATE TRIGGER trUpdateStockAfterEntry
ON StockIn AFTER INSERT
AS
BEGIN
    UPDATE p
    SET p.StockQuantity = p.StockQuantity + i.QuantityAdded
    FROM Products p 
    INNER JOIN inserted i ON p.ProductID = i.ProductID;
END;
GO

-- View to see complete inventory status with Category and Supplier
CREATE VIEW vInventoryStatus AS
SELECT 
    p.ProductID, p.ProductName, c.CategoryName, s.SupplierName, 
    p.Price, p.StockQuantity, (p.Price * p.StockQuantity) AS TotalValue
FROM Products p
JOIN Categories c ON p.CategoryID = c.CategoryID
JOIN Suppliers s ON p.SupplierID = s.SupplierID;
