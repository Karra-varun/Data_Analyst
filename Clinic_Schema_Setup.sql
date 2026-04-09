-- CLINIC SALES
CREATE TABLE clinic_sales (
    sale_id INT PRIMARY KEY,
    sale_date DATE,
    amount INT,
    sales_channel VARCHAR(50)
);

-- EXPENSES
CREATE TABLE expenses (
    expense_id INT PRIMARY KEY,
    expense_date DATE,
    amount INT
);

INSERT INTO clinic_sales VALUES (1, '2021-11-01', 5000, 'Online');
INSERT INTO clinic_sales VALUES (2, '2021-11-05', 3000, 'Offline');

INSERT INTO expenses VALUES (1, '2021-11-03', 2000);
INSERT INTO expenses VALUES (2, '2021-11-06', 1500);

-- Q1: Revenue by channel
SELECT 
    sales_channel,
    SUM(amount) AS total_revenue
FROM clinic_sales
GROUP BY sales_channel;

-- Q2: Monthly revenue
SELECT 
    MONTH(sale_date) AS month,
    SUM(amount) AS revenue
FROM clinic_sales
GROUP BY MONTH(sale_date);

-- Q3: Profit/Loss
SELECT 
    r.month,
    r.revenue,
    e.expense,
    (r.revenue - e.expense) AS profit
FROM (
    SELECT MONTH(sale_date) AS month, SUM(amount) AS revenue
    FROM clinic_sales
    GROUP BY MONTH(sale_date)
) r
JOIN (
    SELECT MONTH(expense_date) AS month, SUM(amount) AS expense
    FROM expenses
    GROUP BY MONTH(expense_date)
) e
ON r.month = e.month;

-- Q4: Highest sales day
SELECT sale_date, SUM(amount) AS total
FROM clinic_sales
GROUP BY sale_date
ORDER BY total DESC
LIMIT 1;

-- Q5: Days with no sales (basic idea)
SELECT expense_date
FROM expenses
WHERE expense_date NOT IN (
    SELECT sale_date FROM clinic_sales
);