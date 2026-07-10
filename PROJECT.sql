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

-- 1) Retrieve all books in the "Fiction" genre:
SELECT book_id, title, author, genre
FROM Books
WHERE genre = 'Fiction';

-- 2) Find books published after the year 1950:
SELECT book_id, title, published_year
FROM Books
WHERE published_year>1950;

-- 3) List all customers from the Canada:
SELECT customer_id, name, city, country
FROM customers
WHERE country = 'Canada';

-- 4) Show orders placed in November 2023:
SELECT order_id, customer_id, book_id, order_date
FROM Orders
WHERE order_date >= '2023-11-01' AND order_date <= '2023-11-30';

-- 5) Retrieve the total stock of books available:
SELECT SUM(stock) AS Total_Stock
From Books;

-- 6) Find the details of the most expensive book:
SELECT book_id, title, author, genre, published_year, price
FROM Books
ORDER BY price DESC
LIMIT 1;

-- 7) Show all customers who ordered more than 1 quantity of a book:
SELECT
    order_id,
    customer_id,
    book_id,
    quantity,
    total_amount
FROM Orders
WHERE quantity > 1;

-- 8) Retrieve all orders where the total amount exceeds $20:
SELECT order_id, order_date, quantity, total_amount
FROM Orders
WHERE total_amount > 20;

-- 9) List all genres available in the Books table:
SELECT DISTINCT genre AS available_genre
FROM Books;

-- 10) Find the book with the lowest stock:
SELECT
    book_id,
    title,
    author,
    stock
FROM Books
ORDER BY stock ASC
LIMIT 1;

-- 11) Calculate the total revenue generated from all orders:
SELECT 
	COUNT(order_id) AS no_of_orders,
	SUM(quantity) AS total_books_sold,
	SUM(total_amount) AS total_revenue
FROM Orders;


-- 12) Retrieve the total number of books sold for each genre:
SELECT b.Genre, SUM(o.Quantity) AS Total_Books_sold
FROM Orders o
JOIN Books b ON o.book_id = b.book_id
GROUP BY b.Genre;

-- 13) Find the average price of books in the "Fantasy" genre:
SELECT AVG(price) AS avg_price
FROM Books
WHERE genre = 'Fantasy';

-- 14) List customers who have placed at least 2 orders:
SELECT 
	o.customer_id, c.name, COUNT(o.order_id) AS order_count
FROM Customers c
JOIN Orders o
	on c.customer_id = o.customer_id
GROUP BY o.customer_id, c.name	
HAVING COUNT(o.order_id) >= 2;

-- 15) Find the most frequently ordered book:
SELECT b.book_id, b.title, COUNT(o.order_id) AS freq_of_book
FROM Books b
JOIN Orders o
	on b.book_id = o.book_id
GROUP BY b.book_id, b.title
ORDER BY COUNT(o.order_id) DESC
LIMIT 1;

-- 16) Show the top 3 most expensive books of 'Fantasy' Genre :
SELECT book_id, title, genre, price
FROM Books
WHERE genre = 'Fantasy'
ORDER BY price DESC LIMIT 3;

-- 17) Retrieve the total quantity of books sold by each author:
SELECT b.author, SUM(o.quantity) AS total_books
FROM Books b
JOIN Orders o
	on b.book_id = o.book_id
GROUP BY b.author;

-- 18) List the cities where customers who spent over $30 are located:
SELECT DISTINCT
    c.city
FROM Customers c
JOIN Orders o
ON c.customer_id = o.customer_id
WHERE o.total_amount > 30
ORDER BY c.city;

-- 19) Find the customer who spent the most on orders:
SELECT c.customer_id, c.name, sum(o.total_amount) as total_spent
FROM Orders o
join customers c
	on o.customer_id = c.customer_id
group by c.customer_id,c.name
ORDER BY total_spent desc
limit 1;

--20) Calculate the stock remaining after fulfilling all orders:
SELECT b.book_id, b.title, b.stock, COALESCE(SUM(o.quantity),0) AS Order_quantity,  
	b.stock- COALESCE(SUM(o.quantity),0) AS Remaining_Quantity
FROM books b
LEFT JOIN orders o ON b.book_id=o.book_id
GROUP BY
    b.book_id,
    b.title,
    b.stock
ORDER BY b.book_id;


--21) Rank all customers based on the total amount they have spent in the bookstore:
SELECT c.customer_id, c.name, c.city, sum(o.total_amount) as total_spent,
	DENSE_RANK() OVER(
	ORDER BY sum(o.total_amount) DESC) as customer_rank
FROM customers c
JOIN Orders o
	ON c.customer_id = o.customer_id
GROUP BY
    c.customer_id,
    c.name,
    c.city;

--22) Identify the highest-selling book within each genre based on quantity sold:
SELECT
    genre,
    title,
    books_sold
FROM (
    SELECT
        b.genre,
        b.title,
        SUM(o.quantity) AS books_sold,
        ROW_NUMBER() OVER (
            PARTITION BY b.genre
            ORDER BY SUM(o.quantity) DESC
        ) AS rn
    FROM Books b
    JOIN Orders o
        ON b.book_id = o.book_id
    GROUP BY
        b.genre,
        b.title
) x
WHERE rn = 1;

--23) Show the cumulative revenue generated by the bookstore over time:
SELECT o.order_id, o.order_date, o.total_amount,
	SUM(o.total_amount) OVER(
	ORDER BY o.order_date asc
	) AS cummulative_revenue
FROM orders o;

--24) For every order, display the amount of the previous order and calculate the difference:
SELECT
    order_id,
    order_date,
    total_amount,
    LAG(total_amount)
        OVER(ORDER BY order_date) AS previous_order,
    total_amount -
    LAG(total_amount)
        OVER(ORDER BY order_date) AS difference
FROM Orders;

--25) Identify the second most expensive book available in every genre:
SELECT
    title,
    genre,
    price
FROM (
    SELECT
        title,
        genre,
        price,
        ROW_NUMBER() OVER (
            PARTITION BY genre
            ORDER BY price DESC
        ) AS rn
    FROM Books
) x
WHERE rn = 2;
