# Online Bookstore SQL Analysis

A relational database project analyzing a bookstore's sales, inventory, and customer data using PostgreSQL — progressing from basic filtering to window functions across 25 business questions.

---

## Problem

A bookstore needs to answer operational and business questions from its raw sales data — which genres sell best, who its highest-value customers are, what inventory needs restocking — directly from the database, without a BI tool.

---

## Objective

Design a normalized schema and write a progressively advanced set of queries to extract business insights straight from SQL.

---

## Schema

```
Customers (Customer_ID PK)
Books (Book_ID PK)
Orders (Order_ID PK, Customer_ID FK → Customers, Book_ID FK → Books)
```

Three tables — Orders sits in the middle as a junction linking each purchase to a customer and a book.

---

## Dataset

500 books, 500 customers, 500 orders.

| Table | Fields |
|---|---|
| Books | Book_ID, Title, Author, Genre, Published_Year, Price, Stock |
| Customers | Customer_ID, Name, Email, Phone, City, Country |
| Orders | Order_ID, Customer_ID, Book_ID, Order_Date, Quantity, Total_Amount |

---

## Key SQL Techniques Used

| Category | Functions / Clauses |
|---|---|
| Filtering & Sorting | `WHERE`, `ORDER BY`, `LIMIT`, `DISTINCT` |
| Aggregate Functions | `SUM()`, `COUNT()`, `AVG()` |
| Grouping | `GROUP BY`, `HAVING` |
| Joins | `JOIN`, `LEFT JOIN` |
| Null Handling | `COALESCE()` |
| Window Functions | `ROW_NUMBER()`, `RANK()`, `DENSE_RANK()`, `LAG()`, `SUM() OVER()` |
| Window Clauses | `PARTITION BY`, `ORDER BY` (within window) |

---

## Business Questions Answered

- **Filtering & Retrieval** — genre/date/price lookups, most expensive book, lowest stock item, available genres
- **Aggregation** — total revenue, books sold per genre, average price by genre, repeat customers
- **Joins** — most frequently ordered book, top books by genre, sales by author, top-spending customers and their cities
- **Window Functions** — customer spend ranking, best-seller per genre, cumulative revenue over time, order-to-order revenue changes, second-most-expensive book per genre

---

## Featured Queries

### Best-Selling Book Per Genre
Uses `ROW_NUMBER()` with `PARTITION BY` to reset ranking within each genre group:

```sql
SELECT genre, title, books_sold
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
    JOIN Orders o ON b.book_id = o.book_id
    GROUP BY b.genre, b.title
) x
WHERE rn = 1;
```

### Customer Ranking by Lifetime Spend
Uses `DENSE_RANK()` so tied spend amounts share the same rank without skipping numbers:

```sql
SELECT
    c.customer_id,
    c.name,
    c.city,
    SUM(o.total_amount) AS total_spent,
    DENSE_RANK() OVER (ORDER BY SUM(o.total_amount) DESC) AS customer_rank
FROM customers c
JOIN Orders o ON c.customer_id = o.customer_id
GROUP BY c.customer_id, c.name, c.city;
```

### Order-Over-Order Revenue Change
Uses `LAG()` to compare each order against the one before it:

```sql
SELECT
    order_id,
    order_date,
    total_amount,
    LAG(total_amount) OVER (ORDER BY order_date) AS previous_order,
    total_amount - LAG(total_amount) OVER (ORDER BY order_date) AS difference
FROM Orders;
```

---

## Sample Insights

- Total revenue, order count, and units sold across the store
- Best-selling book per genre, identified via `ROW_NUMBER() PARTITION BY` genre
- Full customer ranking by lifetime spend via `DENSE_RANK()`
- Remaining stock per title after netting out all orders
- Cumulative revenue trend and order-to-order revenue swings over time

---

## How to Run

1. Create a PostgreSQL database
2. Run `PROJECT.sql` — it creates all three tables and loads the schema
3. Import `Books.csv`, `Customers.csv`, `Orders.csv` into their respective tables
4. Run any of the 25 queries individually, in order of increasing complexity

---

## Tools

- PostgreSQL

---

## Future Work

- Refactor nested subqueries (used for ranking) into CTEs for readability
- Add indexes on foreign keys and note the performance rationale
- Wrap the top recurring queries into views
