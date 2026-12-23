-- =====================================================
-- RAILWAY MANAGEMENT SYSTEM - MySQL Mini Project
-- Requires MySQL 8.0.16 or later (for CHECK constraints)
-- =====================================================

DROP DATABASE IF EXISTS RailwayManagement;
CREATE DATABASE RailwayManagement;
USE RailwayManagement;

-- -----------------------------------------------------
-- 1. TABLES
-- -----------------------------------------------------

CREATE TABLE Passenger (
    passenger_id INT PRIMARY KEY AUTO_INCREMENT,
    name         VARCHAR(100) NOT NULL,
    age          INT CHECK (age > 0 AND age < 120),
    gender       VARCHAR(10),
    phone        VARCHAR(15),
    email        VARCHAR(100) UNIQUE
);

CREATE TABLE Train (
    train_id     INT PRIMARY KEY AUTO_INCREMENT,
    train_number VARCHAR(20) UNIQUE NOT NULL,
    train_name   VARCHAR(100) NOT NULL,
    train_type   VARCHAR(50)
);

CREATE TABLE Station (
    station_id   INT PRIMARY KEY AUTO_INCREMENT,
    station_code VARCHAR(10) UNIQUE NOT NULL,
    station_name VARCHAR(100) NOT NULL,
    city         VARCHAR(100)
);

CREATE TABLE Train_Schedule (
    schedule_id    INT PRIMARY KEY AUTO_INCREMENT,
    train_id       INT NOT NULL,
    station_id     INT NOT NULL,
    stop_order     INT NOT NULL,          -- 1 = origin, 2 = next stop, ...
    arrival_time   TIME,                  -- NULL at origin
    departure_time TIME,                  -- NULL at final stop
    platform_no    INT,
    FOREIGN KEY (train_id)   REFERENCES Train(train_id),
    FOREIGN KEY (station_id) REFERENCES Station(station_id),
    UNIQUE (train_id, station_id),
    UNIQUE (train_id, stop_order)
);

CREATE TABLE Booking (
    booking_id          INT PRIMARY KEY AUTO_INCREMENT,
    passenger_id        INT NOT NULL,
    train_id            INT NOT NULL,
    journey_date        DATE NOT NULL,
    source_station      INT NOT NULL,
    destination_station INT NOT NULL,
    seat_number         VARCHAR(10),
    class_type          VARCHAR(30),
    fare                DECIMAL(10,2) NOT NULL CHECK (fare > 0),
    booking_status      VARCHAR(20) NOT NULL DEFAULT 'Pending',
    FOREIGN KEY (passenger_id)        REFERENCES Passenger(passenger_id),
    FOREIGN KEY (train_id)            REFERENCES Train(train_id),
    FOREIGN KEY (source_station)      REFERENCES Station(station_id),
    FOREIGN KEY (destination_station) REFERENCES Station(station_id),
    CHECK (source_station <> destination_station),
    UNIQUE (train_id, journey_date, seat_number)   -- no double booking of a seat
);

CREATE TABLE Payment (
    payment_id     INT PRIMARY KEY AUTO_INCREMENT,
    booking_id     INT NOT NULL UNIQUE,    -- one payment per booking
    payment_date   DATE,
    amount         DECIMAL(10,2) NOT NULL CHECK (amount > 0),
    payment_method VARCHAR(30),
    payment_status VARCHAR(20) NOT NULL DEFAULT 'Pending',
    FOREIGN KEY (booking_id) REFERENCES Booking(booking_id)
);

-- -----------------------------------------------------
-- 2. SAMPLE DATA
-- -----------------------------------------------------

INSERT INTO Passenger (name, age, gender, phone, email) VALUES
('Rahul Patil', 21, 'Male',   '9876543210', 'rahul@gmail.com'),
('Sneha Joshi', 22, 'Female', '9876501234', 'sneha@gmail.com'),
('Amit Shinde', 25, 'Male',   '9823456789', 'amit@gmail.com');

INSERT INTO Train (train_number, train_name, train_type) VALUES
('12124', 'Deccan Queen',      'Express'),
('11010', 'Sinhagad Express',  'Express'),
('12127', 'Intercity Express', 'Superfast');

INSERT INTO Station (station_code, station_name, city) VALUES
('PUNE', 'Pune Junction',                  'Pune'),
('CSMT', 'Chhatrapati Shivaji Maharaj Terminus', 'Mumbai'),
('LNL',  'Lonavala',                       'Lonavala');

-- Sample timings (for project demonstration only)
INSERT INTO Train_Schedule
(train_id, station_id, stop_order, arrival_time, departure_time, platform_no) VALUES
(1, 1, 1, NULL,       '07:15:00', 1),
(1, 3, 2, '08:40:00', '08:42:00', 2),
(1, 2, 3, '10:25:00', NULL,       4),
(2, 1, 1, NULL,       '06:15:00', 2),
(2, 3, 2, '07:40:00', '07:42:00', 1),
(2, 2, 3, '10:10:00', NULL,       5),
(3, 2, 1, NULL,       '17:10:00', 6),
(3, 3, 2, '19:35:00', '19:37:00', 2),
(3, 1, 3, '21:30:00', NULL,       3);

INSERT INTO Booking
(passenger_id, train_id, journey_date, source_station, destination_station,
 seat_number, class_type, fare, booking_status) VALUES
(1, 1, '2027-01-05', 1, 2, 'C1-25', 'AC Chair Car', 650.00, 'Confirmed'),
(2, 2, '2027-01-06', 1, 2, 'S2-18', 'Sleeper',      350.00, 'Confirmed'),
(3, 3, '2027-01-07', 2, 1, 'C1-12', 'AC Chair Car', 550.00, 'Pending');

INSERT INTO Payment
(booking_id, payment_date, amount, payment_method, payment_status) VALUES
(1, '2026-12-27', 650.00, 'UPI',  'Paid'),
(2, '2026-12-27', 350.00, 'Card', 'Paid'),
(3, '2026-12-27', 550.00, 'UPI',  'Pending');

-- -----------------------------------------------------
-- 3. VIEW
-- -----------------------------------------------------

CREATE VIEW Booking_Summary AS
SELECT
    b.booking_id,
    p.name            AS passenger,
    t.train_name      AS train,
    s1.station_name   AS from_station,
    s2.station_name   AS to_station,
    b.journey_date,
    b.seat_number,
    b.class_type,
    b.fare,
    b.booking_status
FROM Booking b
JOIN Passenger p ON b.passenger_id        = p.passenger_id
JOIN Train t     ON b.train_id            = t.train_id
JOIN Station s1  ON b.source_station      = s1.station_id
JOIN Station s2  ON b.destination_station = s2.station_id;

-- -----------------------------------------------------
-- 4. TRIGGER: confirm the booking when payment becomes 'Paid'
-- -----------------------------------------------------

DELIMITER //
CREATE TRIGGER trg_payment_paid
AFTER UPDATE ON Payment
FOR EACH ROW
BEGIN
    IF NEW.payment_status = 'Paid' AND OLD.payment_status <> 'Paid' THEN
        UPDATE Booking
        SET booking_status = 'Confirmed'
        WHERE booking_id = NEW.booking_id;
    END IF;
END//
DELIMITER ;

-- -----------------------------------------------------
-- 5. QUERIES
-- -----------------------------------------------------

-- Q1. All passengers
SELECT * FROM Passenger;

-- Q2. Full booking details (using the view)
SELECT * FROM Booking_Summary;

-- Q3. Total revenue (only payments that are Paid)
SELECT SUM(amount) AS Total_Revenue
FROM Payment
WHERE payment_status = 'Paid';

-- Q4. Number of bookings and total fare per train
SELECT t.train_name, COUNT(b.booking_id) AS total_bookings, SUM(b.fare) AS total_fare
FROM Train t
LEFT JOIN Booking b ON t.train_id = b.train_id
GROUP BY t.train_name;

-- Q5. Passengers whose payment is still pending
SELECT p.name, b.booking_id, py.amount, py.payment_method
FROM Payment py
JOIN Booking b   ON py.booking_id   = b.booking_id
JOIN Passenger p ON b.passenger_id  = p.passenger_id
WHERE py.payment_status = 'Pending';

-- Q6. Trains that stop at Pune, with timings
SELECT t.train_name, ts.arrival_time, ts.departure_time, ts.platform_no
FROM Train_Schedule ts
JOIN Train t   ON ts.train_id   = t.train_id
JOIN Station s ON ts.station_id = s.station_id
WHERE s.station_code = 'PUNE';

-- Q7. Route of Deccan Queen in order
SELECT ts.stop_order, s.station_name, ts.arrival_time, ts.departure_time
FROM Train_Schedule ts
JOIN Station s ON ts.station_id = s.station_id
JOIN Train t   ON ts.train_id   = t.train_id
WHERE t.train_name = 'Deccan Queen'
ORDER BY ts.stop_order;

-- Q8. Booking with the highest fare
SELECT * FROM Booking_Summary
ORDER BY fare DESC
LIMIT 1;

-- Q9. Trigger demo (run these two lines to test it)
-- UPDATE Payment SET payment_status = 'Paid' WHERE booking_id = 3;
-- SELECT booking_id, booking_status FROM Booking WHERE booking_id = 3;
