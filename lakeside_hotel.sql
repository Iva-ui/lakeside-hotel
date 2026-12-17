-- Lakeside Hotel Reservation System
-- Works in DBeaver with a MySQL server from DBngin (MySQL 5.7 or 8.x).
-- Run the whole file with "Execute SQL Script" (Alt+X).
-- Safe to run more than once.

-- Optional: uncomment the next line to wipe everything and start fresh.
-- DROP DATABASE IF EXISTS lakeside_dbeaver;

-- 1. Create the database and tables
CREATE DATABASE IF NOT EXISTS lakeside_dbeaver;
USE lakeside_dbeaver;

CREATE TABLE IF NOT EXISTS guests (
    guest_id INT PRIMARY KEY,
    full_name VARCHAR(80) NOT NULL,
    email VARCHAR(100) UNIQUE
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS rooms (
    room_number INT PRIMARY KEY,
    room_type VARCHAR(30) NOT NULL,
    nightly_price DECIMAL(8,2) NOT NULL,
    CONSTRAINT chk_rooms_price CHECK (nightly_price > 0)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS reservations (
    reservation_id INT AUTO_INCREMENT PRIMARY KEY,
    guest_id INT NOT NULL,
    room_number INT NOT NULL,
    check_in DATE NOT NULL,
    check_out DATE NOT NULL,
    cancelled BOOLEAN NOT NULL DEFAULT FALSE,
    CONSTRAINT fk_res_guest FOREIGN KEY (guest_id) REFERENCES guests(guest_id),
    CONSTRAINT fk_res_room FOREIGN KEY (room_number) REFERENCES rooms(room_number),
    CONSTRAINT chk_res_dates CHECK (check_out > check_in),
    INDEX idx_res_room_dates (room_number, check_in, check_out)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS payments (
    reservation_id INT NOT NULL,
    entry_type VARCHAR(10) NOT NULL,
    amount DECIMAL(8,2) NOT NULL,
    PRIMARY KEY (reservation_id, entry_type),
    CONSTRAINT fk_pay_res FOREIGN KEY (reservation_id) REFERENCES reservations(reservation_id),
    CONSTRAINT chk_pay_amount CHECK ((entry_type = 'Payment' AND amount > 0)
        OR (entry_type = 'Refund' AND amount < 0))
) ENGINE=InnoDB;

-- 2. Insert sample data
INSERT INTO guests (guest_id, full_name, email) VALUES
    (1, 'Anna Becker', 'anna@example.com'),
    (2, 'Luca Romano', 'luca@example.com'),
    (3, 'Nino Beridze', 'nino@example.com'),
    (4, 'Sophie Laurent', 'sophie@example.com')
ON DUPLICATE KEY UPDATE full_name = VALUES(full_name);

INSERT INTO rooms (room_number, room_type, nightly_price) VALUES
    (101, 'Single', 65),
    (102, 'Single', 65),
    (204, 'Double', 95),
    (305, 'Suite', 210)
ON DUPLICATE KEY UPDATE nightly_price = VALUES(nightly_price);

INSERT INTO reservations (reservation_id, guest_id, room_number, check_in, check_out) VALUES
    (1, 1, 101, '2027-07-10', '2027-07-13'),
    (2, 2, 305, '2027-07-08', '2027-07-10'),
    (3, 4, 102, '2027-07-14', '2027-07-16'),
    (4, 1, 204, '2027-07-20', '2027-07-22')
ON DUPLICATE KEY UPDATE guest_id = VALUES(guest_id);

-- 3. Find available rooms (10 to 13 July 2027)
SELECT room_number, room_type, nightly_price
FROM rooms
WHERE room_number NOT IN (
    SELECT room_number
    FROM reservations
    WHERE cancelled = FALSE
      AND check_in < '2027-07-13'
      AND check_out > '2027-07-10'
)
ORDER BY room_number;

-- 4. Book room 204 for Nino (only if it is still free)
INSERT INTO reservations (guest_id, room_number, check_in, check_out)
SELECT 3, r.room_number, '2027-07-10', '2027-07-13'
FROM rooms r
WHERE r.room_number = 204
  AND NOT EXISTS (
      SELECT 1
      FROM (SELECT * FROM reservations) b
      WHERE b.room_number = r.room_number
        AND b.cancelled = FALSE
        AND b.check_in < '2027-07-13'
        AND b.check_out > '2027-07-10'
  );

-- 5. Show reservations and calculate the total cost
SELECT
    g.full_name,
    r.room_number,
    r.room_type,
    b.check_in,
    b.check_out,
    DATEDIFF(b.check_out, b.check_in) AS nights,
    r.nightly_price,
    DATEDIFF(b.check_out, b.check_in) * r.nightly_price AS total_cost
FROM reservations b
JOIN guests g ON g.guest_id = b.guest_id
JOIN rooms r ON r.room_number = b.room_number
WHERE b.cancelled = FALSE
ORDER BY b.reservation_id;

-- Count reservations for each guest
SELECT
    g.full_name,
    COUNT(b.reservation_id) AS bookings
FROM guests g
LEFT JOIN reservations b
    ON g.guest_id = b.guest_id
   AND b.cancelled = FALSE
GROUP BY g.guest_id, g.full_name
ORDER BY bookings DESC, g.full_name;

-- 6. Record Nino's payment
SET @stay = (
    SELECT MAX(reservation_id)
    FROM reservations
    WHERE guest_id = 3
      AND room_number = 204
      AND cancelled = FALSE
      AND check_in = '2027-07-10'
      AND check_out = '2027-07-13'
);

INSERT INTO payments (reservation_id, entry_type, amount)
SELECT
    b.reservation_id,
    'Payment',
    DATEDIFF(b.check_out, b.check_in) * r.nightly_price
FROM reservations b
JOIN rooms r ON r.room_number = b.room_number
WHERE b.reservation_id = @stay
  AND b.cancelled = FALSE
  AND NOT EXISTS (
      SELECT 1
      FROM payments p
      WHERE p.reservation_id = b.reservation_id
        AND p.entry_type = 'Payment'
  );

SELECT *
FROM payments
WHERE reservation_id = @stay;

-- 7. Cancel the reservation and refund the payment
START TRANSACTION;

UPDATE reservations
SET cancelled = TRUE
WHERE reservation_id = @stay;

INSERT INTO payments (reservation_id, entry_type, amount)
SELECT t.reservation_id, 'Refund', -t.paid
FROM (
    SELECT reservation_id, SUM(amount) AS paid
    FROM payments
    WHERE reservation_id = @stay
    GROUP BY reservation_id
    HAVING SUM(amount) > 0
) t;

COMMIT;

-- 8. Show payment and refund history
SELECT *
FROM payments
WHERE reservation_id = @stay
ORDER BY amount DESC;

-- Check the remaining balance
SELECT COALESCE(SUM(amount), 0) AS net_paid
FROM payments
WHERE reservation_id = @stay;

-- Check available rooms again after cancellation
SELECT room_number, room_type, nightly_price
FROM rooms
WHERE room_number NOT IN (
    SELECT room_number
    FROM reservations
    WHERE cancelled = FALSE
      AND check_in < '2027-07-13'
      AND check_out > '2027-07-10'
)
ORDER BY room_number;
