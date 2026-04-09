-- USERS TABLE
CREATE TABLE users (
    user_id INT PRIMARY KEY,
    name VARCHAR(50),
    email VARCHAR(100)
);

-- ROOMS TABLE
CREATE TABLE rooms (
    room_id INT PRIMARY KEY,
    room_type VARCHAR(50),
    price INT
);

-- BOOKINGS TABLE
CREATE TABLE bookings (
    booking_id INT PRIMARY KEY,
    user_id INT,
    room_id INT,
    booking_date DATE,
    FOREIGN KEY (user_id) REFERENCES users(user_id),
    FOREIGN KEY (room_id) REFERENCES rooms(room_id)
);

-- ITEMS TABLE
CREATE TABLE items (
    item_id INT PRIMARY KEY,
    item_name VARCHAR(50),
    rate INT
);

-- BOOKING COMMERCIALS
CREATE TABLE booking_commercials (
    booking_id INT,
    item_id INT,
    quantity INT,
    FOREIGN KEY (booking_id) REFERENCES bookings(booking_id),
    FOREIGN KEY (item_id) REFERENCES items(item_id)
);

-- USERS
INSERT INTO users VALUES (1, 'Ram', 'ram@gmail.com');
INSERT INTO users VALUES (2, 'Ravi', 'ravi@gmail.com');

-- ROOMS
INSERT INTO rooms VALUES (101, 'Deluxe', 2000);
INSERT INTO rooms VALUES (102, 'Standard', 1500);

-- BOOKINGS
INSERT INTO bookings VALUES (1, 1, 101, '2021-11-10');
INSERT INTO bookings VALUES (2, 2, 102, '2021-11-15');

-- ITEMS
INSERT INTO items VALUES (1, 'Food', 200);
INSERT INTO items VALUES (2, 'Laundry', 100);

-- BOOKING COMMERCIALS
INSERT INTO booking_commercials VALUES (1, 1, 2);
INSERT INTO booking_commercials VALUES (1, 2, 1);   

-- Q1: Last booked room
SELECT *
FROM bookings
ORDER BY booking_date DESC
LIMIT 1;        

-- Q2: Billing in Nov 2021
SELECT 
    b.booking_id,
    SUM(bc.quantity * i.rate) AS total_bill
FROM bookings b
JOIN booking_commercials bc ON b.booking_id = bc.booking_id
JOIN items i ON bc.item_id = i.item_id
WHERE b.booking_date BETWEEN '2021-11-01' AND '2021-11-30'
GROUP BY b.booking_id;

-- Q3: Bills > 1000
SELECT 
    b.booking_id,
    SUM(bc.quantity * i.rate) AS total_bill
FROM bookings b
JOIN booking_commercials bc ON b.booking_id = bc.booking_id
JOIN items i ON bc.item_id = i.item_id
GROUP BY b.booking_id
HAVING SUM(bc.quantity * i.rate) > 1000;

-- Q4: Most & Least ordered items per month
SELECT *
FROM (
    SELECT 
        MONTH(b.booking_date) AS month,
        i.item_name,
        SUM(bc.quantity) AS total_qty,
        RANK() OVER (PARTITION BY MONTH(b.booking_date) ORDER BY SUM(bc.quantity) DESC) AS rnk_desc,
        RANK() OVER (PARTITION BY MONTH(b.booking_date) ORDER BY SUM(bc.quantity) ASC) AS rnk_asc
    FROM bookings b
    JOIN booking_commercials bc ON b.booking_id = bc.booking_id
    JOIN items i ON bc.item_id = i.item_id
    GROUP BY MONTH(b.booking_date), i.item_name
) t
WHERE rnk_desc = 1 OR rnk_asc = 1;

-- Q5: 2nd highest bill
SELECT *
FROM (
    SELECT 
        b.booking_id,
        SUM(bc.quantity * i.rate) AS total_bill,
        DENSE_RANK() OVER (ORDER BY SUM(bc.quantity * i.rate) DESC) AS rnk
    FROM bookings b
    JOIN booking_commercials bc ON b.booking_id = bc.booking_id
    JOIN items i ON bc.item_id = i.item_id
    GROUP BY b.booking_id
) t
WHERE rnk = 2;