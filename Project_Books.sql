-- Create Database
CREATE DATABASE OnlineBookstore;

-- Switch to the database
USE OnlineBookstore;

-- Create Tables
DROP TABLE IF EXISTS Books;
CREATE TABLE Books (
    Book_ID INT IDENTITY(1,1) PRIMARY KEY,
    Title VARCHAR(100),
    Author VARCHAR(100),
    Genre VARCHAR(50),
    Published_Year INT,
    Price NUMERIC(10, 2),
    Stock INT
);
DROP TABLE IF EXISTS customers;
CREATE TABLE Customers (
    Customer_ID INT IDENTITY(1,1) PRIMARY KEY ,
    Name VARCHAR(100),
    Email VARCHAR(100),
    Phone VARCHAR(15),
    City VARCHAR(50),
    Country VARCHAR(150)
);
DROP TABLE IF EXISTS orders;
CREATE TABLE Orders (
    Order_ID INT IDENTITY(1,1) PRIMARY KEY,
    Customer_ID INT,
    Book_ID INT,
    Order_Date DATE,
    Quantity INT,
    Total_Amount NUMERIC(10, 2),

    FOREIGN KEY (Customer_ID) REFERENCES Customers(Customer_ID),
    FOREIGN KEY (Book_ID) REFERENCES Books(Book_ID)
);

SELECT * FROM Books;
SELECT * FROM Customers;
SELECT * FROM Orders;


-- Import Data into Books Table

BULK INSERT Books
FROM 'D:\Sukhada\ExcelComputers_DataAnalytics\Satish_Dhawale\SQL\Books.csv'
WITH (
    FIRSTROW = 2,
    FIELDTERMINATOR = ',',
    ROWTERMINATOR = '0x0d0a'
);
SELECT * FROM Books

-- Import Data into Customers Table
BULK INSERT Customers
FROM 'D:\Sukhada\ExcelComputers_DataAnalytics\Satish_Dhawale\SQL\Customers.csv'
WITH (
    FIRSTROW = 2,
    FIELDTERMINATOR = ',',
    ROWTERMINATOR = '0x0d0a'
);
SELECT * FROM Customers

-- Import Data into Orders Table
BULK INSERT Orders
FROM 'D:\Sukhada\ExcelComputers_DataAnalytics\Satish_Dhawale\SQL\Orders.csv'
WITH (
    FIRSTROW = 2,
    FIELDTERMINATOR = ',',
    ROWTERMINATOR = '0x0d0a'
);
SELECT * FROM Orders


-- 1) Retrieve all books in the "Fiction" genre:
SELECT * FROM Books WHERE Genre = 'Fiction'



-- 2) Find books published after the year 1950:
SELECT * FROM Books WHERE Published_Year > 1950;


-- 3) List all customers from the Canada:
SELECT * FROM Customers WHERE Country = 'Canada';


-- 4) Show orders placed in November 2023:
SELECT * FROM Orders WHERE Order_Date LIKE '%2023-11%';


-- 5) Retrieve the total stock of books available:
SELECT SUM(Stock) AS Total_Stock FROM Books 


-- 6) Find the details of the most expensive book:
SELECT *FROM Books
WHERE Price = (SELECT MAX(Price) FROM Books);


-- 7) Show all customers who ordered more than 1 quantity of a book:
SELECT * FROM Orders WHERE Quantity > 1;

-- 8) Retrieve all orders where the total amount exceeds $20:
SELECT * FROM Orders WHERE Total_Amount > 20;

-- 9) List all genres available in the Books table:
SELECT  DISTINCT(Genre) FROM Books;   


-- 10) Find the book with the lowest stock:
SELECT *FROM Books
WHERE Stock = (SELECT MIN(Stock) FROM Books);


-- 11) Calculate the total revenue generated from all orders:
SELECT  SUM(Total_Amount) AS Total_Revenue FROM Orders  


-- Advance Questions : 

-- 1) Retrieve the total number of books sold for each genre:
SELECT B.Genre, 
       SUM(O.Quantity) AS Total_Books_Sold
FROM Orders O
INNER JOIN Books B
    ON O.Book_ID = B.Book_ID
GROUP BY B.Genre;



-- 2) Find the average price of books in the "Fantasy" genre:
SELECT AVG(Price) AS Avg_Price FROM Books WHERE Genre='Fantasy';



-- 3) List customers who have placed at least 2 orders:
SELECT Customer_ID, Quantity FROM Orders WHERE Quantity>=2;


-- 4) Find the most frequently ordered book:
SELECT TOP 1
    O.Book_ID,
    B.Title,
    COUNT(O.Order_ID) AS Order_Count
FROM Orders O
INNER JOIN Books B
    ON O.Book_ID = B.Book_ID
GROUP BY O.Book_ID, B.Title
ORDER BY COUNT(O.Order_ID) DESC;



-- 5) Show the top 3 most expensive books of 'Fantasy' Genre :
SELECT  TOP 3 * FROM Books where Genre='Fantasy' order by Price DESC;


-- 6) Retrieve the total quantity of books sold by each author:
SELECT B.Author,
       SUM(O.Quantity) AS Total_Quantity_Sold
FROM Books B
INNER JOIN Orders O
ON B.Book_ID = O.Book_ID
GROUP BY B.Author;


-- 7) List the cities where customers who spent over $30 are located:
SELECT C.City, SUM(O.Total_Amount) AS Total_Spent
FROM Customers C
INNER JOIN Orders O
ON C.Customer_ID = O.Customer_ID
GROUP BY C.City
HAVING SUM(O.Total_Amount) > 30;

-- 8) Find the customer who spent the most on orders:
SELECT TOP 1
    C.Customer_ID,
    C.Name,
    SUM(O.Total_Amount) AS Total_Spent
FROM Customers C
INNER JOIN Orders O
    ON C.Customer_ID = O.Customer_ID
GROUP BY C.Customer_ID, C.Name
ORDER BY Total_Spent DESC;


--9) Calculate the stock remaining after fulfilling all orders:
SELECT 
    B.Book_ID,
    B.Title,
    B.Stock AS Original_Stock,
    ISNULL(SUM(O.Quantity), 0) AS Total_Ordered,
    B.Stock - ISNULL(SUM(O.Quantity), 0) AS Remaining_Stock
FROM Books B
LEFT JOIN Orders O
    ON B.Book_ID = O.Book_ID
GROUP BY B.Book_ID, B.Title, B.Stock;




