-- Create Database
CREATE DATABASE OnlineBookstore;

-- Switch to the database
\c OnlineBookstore;

-- Create Tables
DROP TABLE IF EXISTS Books;
CREATE TABLE Books (
    Book_ID SERIAL PRIMARY KEY,
    Title VARCHAR(100),
    Author VARCHAR(100),
    Genre VARCHAR(50),
    Published_Year INT,
    Price NUMERIC(10, 2),
    Stock INT
);
DROP TABLE IF EXISTS customers;
CREATE TABLE Customers (
    Customer_ID SERIAL PRIMARY KEY,
    Name VARCHAR(100),
    Email VARCHAR(100),
    Phone VARCHAR(15),
    City VARCHAR(50),
    Country VARCHAR(150)
);
DROP TABLE IF EXISTS orders;
CREATE TABLE Orders (
    Order_ID SERIAL PRIMARY KEY,
    Customer_ID INT REFERENCES Customers(Customer_ID),
    Book_ID INT REFERENCES Books(Book_ID),
    Order_Date DATE,
    Quantity INT,
    Total_Amount NUMERIC(10, 2)
);

SELECT * FROM Books;
SELECT * FROM Customers;
SELECT * FROM Orders;

/*
-- Import Data into Books Table
COPY Books(Book_ID, Title, Author, Genre, Published_Year, Price, Stock) 
FROM'C:/Users/shari/Desktop/onlinebookstore-sql-analysis-postgresql/data/Books.csv'
DELIMITER ',' 
CSV HEADER;


-- Import Data into Customers Table
COPY Customers(Customer_ID, Name, Email, Phone, City, Country) 
FROM' ‪C:\Users\shari\Desktop\onlinebookstore-sql-analysis-postgresql\data\Customers.csv '
DELIMITER ',' 
CSV HEADER;

-- Import Data into Orders Table
COPY Orders(Order_ID, Customer_ID, Book_ID, Order_Date, Quantity, Total_Amount) 
FROM '‪C:\Users\shari\Desktop\onlinebookstore-sql-analysis-postgresql\data\Orders.csv'
DELIMITER ',' 
CSV HEADER;

*/


-- 1) Retrieve all books in the "Fiction" genre:
SELECT title, genre
FROM Books
WHERE genre='Fiction'

-- 2) Find books published after the year 1950:
SELECT title, Published_Year
FROM Books
WHERE Published_Year>1950

-- 3) List all customers from the Canada:
SELECT Name, Country
FROM Customers
WHERE country='Canada'

-- 4) Show orders placed in November 2023:
SELECT * FROM Orders
WHERE order_Date BETWEEN '2023-11-01' AND '2023-11-30'

-- 5) Retrieve the total stock of books available:
SELECT SUM(stock) AS av_stock
FROM Books

-- 6) Find the details of the most expensive book:
SELECT * FROM books 
ORDER BY price DESC LIMIT 3

-- 7) Show all customers who ordered more than 1 quantity of a book:
SELECT * FROM orders
WHERE quantity>1

-- 8) Retrieve all orders where the total amount exceeds $20:
SELECT * FROM orders
WHERE total_amount>20

-- 9) List all genres available in the Books table:
SELECT DISTINCT genre, 
       SUM(stock) OVER(PARTITION BY genre) AS SUM_GEN
FROM Books

-- 10) Find the book with the lowest stock:
SELECT * FROM Books ORDER BY stock LIMIT 3

-- 11) Calculate the total revenue generated from all orders:
SELECT SUM(total_amount) AS revenue FROM orders
-- Advance Questions : 

-- 1) Retrieve the total number of books sold for each genre:
SELECT b.genre, SUM(o.quantity)
FROM orders o
INNER JOIN books b
ON b.book_id=o.book_id
GROUP BY(genre)


-- 2) Find the average price of books in the "Fantasy" genre:
SELECT AVG(price) AS AVG_price
FROM books
WHERE genre='Fantasy'


-- 3) List customers who have placed at least 2 orders: with customer name
SELECT o.customer_id, c.Name, COUNT(o.order_id) AS orde_count
FROM orders o
JOIN customers c
ON o.customer_id=c.customer_id
GROUP BY o.customer_id, c.name
HAVING COUNT(order_id)>=2
-- 4) Find the most frequently ordered book:
SELECT b.title, COUNT(o.*) AS most_orderbook
FROM orders o
JOIN books b
ON b.book_id=o.book_id
GROUP BY b.title
ORDER BY most_orderbook DESC ;

-- 5) Show the top 3 most expensive books of 'Fantasy' Genre :

SELECT title,genre,price
FROM books
WHERE genre='Fantasy'
ORDER BY price DESC LIMIT 3;

-- 6) Retrieve the total quantity of books sold by each author:
SELECT b.author,  SUM(o.quantity )AS total_sold
FROM orders o
JOIN books b
ON o.book_id=b.book_id
GROUP BY b.author ORDER BY total_sold DESC;

-- 7) List the cities where customers who spent over $30 are located:
SELECT c.city, SUM(o.total_amount) AS total_spent
FROM orders o
JOIN customers c
ON c.customer_id=o.customer_id
GROUP BY c.city
HAVING SUM(o.total_amount)>30
ORDER BY city;

-- 8) Find the customer who spent the most on orders:
SELECT c.customer_id, c.name, SUM(o.total_amount) AS TOTAL_spent
FROM orders o
JOIN customers c
ON o.customer_id=c.customer_id
GROUP BY c.customer_id, c.name
ORDER BY TOTAL_spent DESC LIMIT 1;

--9) Calculate the stock remaining after fulfilling all orders:
SELECT b.book_id, b.title, b.stock, COALESCE(SUM(o.quantity),0) AS total_quantity,
b.stock-COALESCE(SUM(o.quantity),0) AS remaining_book
FROM books b
 LEFT JOIN orders o
ON b.book_id=o.book_id 
GROUP BY b.book_id
ORDER BY title 







