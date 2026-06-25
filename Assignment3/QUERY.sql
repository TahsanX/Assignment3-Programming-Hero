-- =========================================================================
-- 1. CREATE USERS TABLE
-- =========================================================================
CREATE TABLE Users (
    user_id SERIAL PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    role VARCHAR(50) CHECK (role IN ('Football Fan', 'Ticket Manager')),
    phone_number VARCHAR(20)
);

-- =========================================================================
-- 2. CREATE MATCHES TABLE
-- =========================================================================
CREATE TABLE Matches (
    match_id INT PRIMARY KEY,
    fixture VARCHAR(100) NOT NULL,
    tournament_category VARCHAR(50),
    base_ticket_price DECIMAL(10, 2) CHECK (base_ticket_price >= 0),
    match_status VARCHAR(20) CHECK (match_status IN ('Available', 'Selling Fast', 'Sold Out'))
);

-- =========================================================================
-- 3. CREATE BOOKINGS TABLE
-- =========================================================================
CREATE TABLE Bookings (
    booking_id INT PRIMARY KEY,
    user_id INT REFERENCES Users(user_id),
    match_id INT REFERENCES Matches(match_id),
    seat_number VARCHAR(10),
    payment_status VARCHAR(20) CHECK (payment_status IN ('Confirmed', 'Pending', NULL)),
    total_cost DECIMAL(10, 2) CHECK (total_cost >= 0)
);

-- (এখানে আপনার দেওয়া DATA SEEDING অংশটুকু বসবে) --

-- =========================================================================
-- ADDITIONAL QUERIES
-- =========================================================================

-- Query 1: Champions League-এর Available ম্যাচগুলো বের করা
SELECT * FROM Matches 
WHERE tournament_category = 'Champions League' AND match_status = 'Available';

-- Query 2: নামের শুরুতে 'Tanvir' বা 'Haque' আছে এমন ইউজারদের খোঁজা
SELECT * FROM Users 
WHERE full_name ILIKE 'Tanvir%' OR full_name ILIKE '%Haque%';

-- Query 3: পেমেন্ট স্ট্যাটাস NULL হলে 'Action Required' দেখানো
SELECT booking_id, COALESCE(payment_status, 'Action Required') AS payment_status 
FROM Bookings;

-- Query 4: বুকিং ডিটেইলস, ইউজার নেম এবং ম্যাচের ফিক্সচারসহ দেখা
SELECT b.booking_id, u.full_name, m.fixture 
FROM Bookings b
JOIN Users u ON b.user_id = u.user_id
JOIN Matches m ON b.match_id = m.match_id;

-- Query 5: সব ইউজার এবং তাদের বুকিং আইডি (Left Join)
SELECT u.full_name, b.booking_id 
FROM Users u
LEFT JOIN Bookings b ON u.user_id = b.user_id;

-- Query 6: গড় খরচের চেয়ে বেশি দামি বুকিংগুলো বের করা
SELECT * FROM Bookings 
WHERE total_cost > (SELECT AVG(total_cost) FROM Bookings);

-- Query 7: সবচেয়ে দামি ম্যাচটি বাদ দিয়ে পরবর্তী ২টি দামি ম্যাচ বের করা
SELECT * FROM Matches 
ORDER BY base_ticket_price DESC 
LIMIT 2 OFFSET 1;