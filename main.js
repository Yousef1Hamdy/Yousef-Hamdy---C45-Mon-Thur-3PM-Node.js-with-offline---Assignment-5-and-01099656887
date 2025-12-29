const mysql = require("mysql2/promise");

async function setupRetailStoreDB() {
  // 1️⃣ Create connection to the database
  const connection = await mysql.createConnection({
    host: "localhost",
    user: "root",
    password: "", // Put your MySQL password here
    database: "RetailStoreDB", // Make sure the database exists
    multipleStatements: true, // Allow multiple statements at once
  });

  try {
    // 2️⃣ Create tables
    await connection.query(`
      CREATE TABLE IF NOT EXISTS Suppliers (
        SupplierID INT AUTO_INCREMENT PRIMARY KEY,
        SupplierName VARCHAR(100),
        ContactNumber VARCHAR(15)
      );

      CREATE TABLE IF NOT EXISTS Products (
        ProductID INT AUTO_INCREMENT PRIMARY KEY,
        ProductName VARCHAR(100) NOT NULL,
        Price DECIMAL(10,2),
        StockQuantity INT,
        SupplierID INT,
        FOREIGN KEY (SupplierID) REFERENCES Suppliers(SupplierID)
      );

      CREATE TABLE IF NOT EXISTS Sales (
        SaleID INT AUTO_INCREMENT PRIMARY KEY,
        ProductID INT,
        QuantitySold INT,
        SaleDate DATE,
        FOREIGN KEY (ProductID) REFERENCES Products(ProductID)
      );
    `);

    // 3️⃣ Add and drop Category column as an example
    await connection.query(`
      ALTER TABLE Products ADD COLUMN Category VARCHAR(50);
      ALTER TABLE Products DROP COLUMN Category;
    `);

    // 4️⃣ Modify ContactNumber column type
    await connection.query(`
      ALTER TABLE Suppliers MODIFY COLUMN ContactNumber VARCHAR(15);
    `);

    // 5️⃣ Ensure ProductName is NOT NULL
    await connection.query(`
      ALTER TABLE Products MODIFY COLUMN ProductName VARCHAR(100) NOT NULL;
    `);

    // 6️⃣ Inserts
    await connection.query(`
      INSERT INTO Suppliers (SupplierName, ContactNumber)
      VALUES ('FreshFoods', '01001234567');
    `);

    // Get SupplierID of 'FreshFoods'
    const [suppliers] = await connection.query(
      `SELECT SupplierID FROM Suppliers WHERE SupplierName = 'FreshFoods'`
    );
    const supplierId = suppliers[0].SupplierID;

    // Insert products
    await connection.query(`
      INSERT INTO Products (ProductName, Price, StockQuantity, SupplierID)
      VALUES 
      ('Milk', 15.00, 50, ${supplierId}),
      ('Bread', 10.00, 30, ${supplierId}),
      ('Eggs', 20.00, 40, ${supplierId});
    `);

    // Get ProductID of 'Milk'
    const [products] = await connection.query(
      `SELECT ProductID FROM Products WHERE ProductName = 'Milk'`
    );
    const milkId = products[0].ProductID;

    // Insert a sale
    await connection.query(`
      INSERT INTO Sales (ProductID, QuantitySold, SaleDate)
      VALUES (${milkId}, 2, '2025-05-20');
    `);

    // 7️⃣ Update price of 'Bread'
    await connection.query(`
      UPDATE Products SET Price = 25.00 WHERE ProductName = 'Bread';
    `);

    // 8️⃣ Delete product 'Eggs'
    await connection.query(`
      DELETE FROM Products WHERE ProductName = 'Eggs';
    `);

    // 9️⃣ Total quantity sold per product
    const [totalSold] = await connection.query(`
      SELECT p.ProductName, SUM(s.QuantitySold) AS TotalSold
      FROM Products p
      LEFT JOIN Sales s ON p.ProductID = s.ProductID
      GROUP BY p.ProductID;
    `);
    console.log("Total Sold per Product:", totalSold);

    // 10️⃣ Product with highest stock
    const [maxStock] = await connection.query(`
      SELECT * FROM Products ORDER BY StockQuantity DESC LIMIT 1;
    `);
    console.log("Product with Highest Stock:", maxStock);

    // 11️⃣ Suppliers starting with 'F'
    const [suppliersF] = await connection.query(`
      SELECT * FROM Suppliers WHERE SupplierName LIKE 'F%';
    `);
    console.log("Suppliers starting with F:", suppliersF);

    // 12️⃣ Products never sold
    const [neverSold] = await connection.query(`
      SELECT p.ProductName
      FROM Products p
      LEFT JOIN Sales s ON p.ProductID = s.ProductID
      WHERE s.SaleID IS NULL;
    `);
    console.log("Products never sold:", neverSold);

    // 13️⃣ All sales with product name and sale date
    const [allSales] = await connection.query(`
      SELECT s.SaleID, p.ProductName, s.QuantitySold, s.SaleDate
      FROM Sales s
      JOIN Products p ON s.ProductID = p.ProductID;
    `);
    console.log("All Sales with Product Name and Date:", allSales);

    // 14️⃣ Create user store_manager and grant SELECT, INSERT, UPDATE
    await connection.query(`
      CREATE USER IF NOT EXISTS 'store_manager'@'localhost' IDENTIFIED BY 'store123';
      GRANT SELECT, INSERT, UPDATE ON RetailStoreDB.* TO 'store_manager'@'localhost';
    `);

    // 15️⃣ Revoke UPDATE permission
    await connection.query(`
      REVOKE UPDATE ON RetailStoreDB.* FROM 'store_manager'@'localhost';
    `);

    // 16️⃣ Grant DELETE permission only on Sales table
    await connection.query(`
      GRANT DELETE ON RetailStoreDB.Sales TO 'store_manager'@'localhost';
    `);

    console.log("Database setup and queries executed successfully.");
  } catch (err) {
    console.error("Error:", err);
  } finally {
    await connection.end();
  }
}

setupRetailStoreDB();
