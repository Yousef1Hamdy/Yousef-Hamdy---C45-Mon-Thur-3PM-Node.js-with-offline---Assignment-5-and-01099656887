-- 
CREATE TABLE Suppliers (
    SupplierID INT AUTO_INCREMENT PRIMARY KEY,
    SupplierName VARCHAR(100),
    ContactNumber VARCHAR(20)
);

CREATE TABLE Products (
    ProductID INT AUTO_INCREMENT PRIMARY KEY,
    ProductName VARCHAR(100),
    Price DECIMAL(10,2),
    StockQuantity INT,
    SupplierID INT,
    FOREIGN KEY (SupplierID) REFERENCES Suppliers(SupplierID)
);

CREATE TABLE Sales (
    SaleID INT AUTO_INCREMENT PRIMARY KEY,
    ProductID INT,
    QuantitySold INT,
    SaleDate DATE,
    FOREIGN KEY (ProductID) REFERENCES Products(ProductID)
);

-- 2️⃣ ADD COLUMN "Category"
    ALTER TABLE Products ADD COLUMN Category VARCHAR(50);

-- 3️⃣ REMOVE COLUMN "Category"
    ALTER TABLE Products DROP COLUMN Category;

-- 4️⃣   CHANGE TYPE OF COLUMN  ContactNumber 
    ALTER TABLE Suppliers MODIFY COLUMN ContactNumber VARCHAR(15);

-- 5️⃣  ADD CONSTRAIN NOT NULL ON ProductName
    ALTER TABLE Products MODIFY COLUMN ProductName VARCHAR(100) NOT NULL;

-- 6️⃣ Perform Basic Inserts 
    -- A ) 
    INSERT INTO Suppliers (SupplierName, ContactNumber) VALUES ('FreshFoods', '01001234567');
    -- B )
    SELECT SupplierID FROM Suppliers WHERE SupplierName = 'FreshFoods';
    -- I )
    INSERT INTO Products (ProductName, Price, StockQuantity, SupplierID)
    VALUES 
    ('Milk', 15.00, 50, 1),
    ('Bread', 10.00, 30, 1),
    ('Eggs', 20.00, 40, 1);

    -- C)
    SELECT ProductID FROM Products WHERE ProductName = 'Milk';
    INSERT INTO Sales (ProductID, QuantitySold, SaleDate)
    VALUES 
    (1, 2, '2025-05-20');

-- 7️⃣ Update the price of 'Bread' to 25.00.
    UPDATE Products SET Price = 25.00 WHERE ProductName = 'Bread';

-- 8️⃣ Delete the product 'Eggs'.
    DELETE FROM Products WHERE ProductName = 'Eggs';

-- 9️⃣ Retrieve the total quantity sold for each product.
    SELECT p.ProductName, SUM(s.QuantitySold) AS TotalSold
    FROM Products p
    LEFT JOIN Sales s ON p.ProductID = s.ProductID
    GROUP BY p.ProductID;

-- 1️⃣0️⃣ Get the product with the highest stock.
    SELECT * FROM Products ORDER BY StockQuantity DESC LIMIT 1;

-- 1️⃣1️⃣ Find suppliers with names starting with 'F'.
    SELECT * FROM Suppliers WHERE SupplierName LIKE 'F%';

-- 1️⃣2️⃣ Show all products that have never been sold.
    SELECT p.ProductName FROM Products p
    LEFT JOIN Sales s ON p.ProductID = s.ProductID
    WHERE s.SaleID IS NULL;

-- 1️⃣3️⃣ Get all sales along with product name and sale date.
    SELECT s.SaleID, p.ProductName, s.QuantitySold, s.SaleDate
    FROM Sales s
    JOIN Products p ON s.ProductID = p.ProductID;

-- 1️⃣4️⃣ Create a user “store_manager” and give them SELECT, INSERT, and UPDATE permissions on all tables.
    CREATE USER 'store_manager'@'localhost' IDENTIFIED BY 'store123';
    GRANT SELECT, INSERT, UPDATE ON RetailStoreDB.* TO 'store_manager'@'localhost';

-- 1️⃣5️⃣ Revoke UPDATE permission from “store_manager”.
    REVOKE UPDATE ON RetailStoreDB.* FROM 'store_manager'@'localhost';

-- 1️⃣6️⃣ Grant DELETE permission to “store_manager” only on the Sales table.
    GRANT DELETE ON RetailStoreDB.Sales TO 'store_manager'@'localhost';
