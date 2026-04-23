USE db_miniproject2;
CREATE TABLE Customers(
	customer_id VARCHAR(10) PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    license_no VARCHAR(20) UNIQUE,
    phone VARCHAR(15) NOT NULL,
    address VARCHAR(200) NOT NULL
);
CREATE TABLE Staffs(
	staff_id VARCHAR(10) PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    branch VARCHAR(50) NOT NULL ,
    salary_base DECIMAL(15,2) NOT NULL,
    performance_score DECIMAL(3,2) DEFAULT 0
);
CREATE TABLE Rentals(
	rental_id INT PRIMARY KEY AUTO_INCREMENT,
    customer_id VARCHAR(10),
    FOREIGN KEY (customer_id) REFERENCES Customers(customer_id),
    staff_id VARCHAR(10),
    FOREIGN KEY (staff_id) REFERENCES Staffs(staff_id),
    rental_date TIMESTAMP NOT NULL ,
    return_date TIMESTAMP NOT NULL,
    status ENUM("Booked","PickedUp","Returned","Cancelled") NOT NULL
);
CREATE TABLE Payments (
	payment_id INT PRIMARY KEY AUTO_INCREMENT,
    rental_id INT,
    FOREIGN KEY (rental_id) REFERENCES Rentals(rental_id),
    payment_method VARCHAR(50) NOT NULL,
    payment_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL,
    amount DECIMAL(15,2) NOT NULL
);
INSERT INTO Customers (customer_id, full_name, license_no, phone, address) VALUES
('C001', 'Nguyen Van A', '201234567', '0901234567', '123 Le Loi, TP.HCM'),
('C002', 'Tran Thi B', '201765432', '0912345678', '456 Nguyen Hue, Da Nang'),
('C003', 'Le Van C', '201998877', '0923456789', '789 Tran Hung Dao, Ha Noi'),
('C004', 'Pham Minh D', '201112233', '0934567890', '101 Vo Van Kiet, Can Tho'),
('C005', 'Hoang Thanh E', '201556677', '0945678901', '202 Hai Ba Trung, Hue');

INSERT INTO Staffs (staff_id, full_name, branch, salary_base, performance_score) VALUES
('S001', 'Dang Van NV1', 'Branch Quận 1', 15000000, 4.5),
('S002', 'Nguyen Thi NV2', 'Branch Quận 3', 12000000, 3.8),
('S003', 'Bui Minh NV3', 'Branch Da Nang', 14000000, 4.2),
('S004', 'Vu Hoang NV4', 'Branch Ha Noi', 16000000, 4.9),
('S005', 'Tran Van NV5', 'Branch Ha Noi', 13500000, 3.5);


INSERT INTO Rentals (customer_id, staff_id, rental_date, return_date, status) VALUES
('C001', 'S001', '2025-01-01 08:00:00', '2025-01-05 17:00:00', 'Returned'),
('C002', 'S002', '2025-02-10 09:00:00', '2025-02-12 09:00:00', 'Returned'),
('C003', 'S001', '2025-03-01 10:30:00', '2025-03-05 10:30:00', 'PickedUp'),
('C004', 'S003', '2025-03-15 14:00:00', '2025-03-20 14:00:00', 'Booked'),
('C005', 'S004', '2025-03-20 07:00:00', '2025-03-21 07:00:00', 'Cancelled');


INSERT INTO Payments (rental_id, payment_method, payment_date, amount) VALUES
(1, 'Credit Card', '2025-01-05 17:30:00', 5000000),
(2, 'Cash', '2025-02-12 09:15:00', 2500000),
(3, 'E-Wallet', '2025-03-01 10:45:00', 4000000),
(4, 'Bank Transfer', '2025-03-14 15:00:00', 6000000),
(5, 'Credit Card', '2025-03-19 10:00:00', 500000);

UPDATE Customers
SET address = "Lien Chieu, Da Nang"
WHERE customer_id = "C003";

UPDATE Staffs
SET salary_base = salary_base * 1.1
WHERE staff_id = "S002";
UPDATE Staffs
SET performance_score = 4.8
WHERE staff_id="S002";

DELETE FROM Rentals 
WHERE status = "Cancelled" AND  rental_date < "2024-01-01";

ALTER TABLE Staffs
ADD email VARCHAR(100);

UPDATE Payments
SET amount = amount * 0.95
WHERE payment_method = 'Cash';

CREATE TABLE Staff_Backup LIKE Staffs;
INSERT INTO Staff_Backup SELECT * FROM Staffs;

ALTER TABLE Rentals
ADD CONSTRAINT chk_return_date
CHECK (return_date >= rental_date);

SELECT * FROM Staffs
WHERE  performance_score >=4 AND branch = "Branch Ha Noi";

SELECT * FROM Customers
WHERE full_name LIKE "%Hoang%" AND phone IS NOT NULL;

SELECT  rental_id, rental_date, status FROM Rentals
ORDER BY rental_date DESC;

SELECT * FROM Payment
WHERE payment_method = "Credit Card"
ORDER BY payment_date DESC
LIMIT 3;

SELECT staff_id, full_name FROM Staffs
LIMIT 2 OFFSET 3;

SELECT * FROM Payment
WHERE amount BETWEEN 1000000 AND 5000000;

SELECT * FROM Rentals
WHERE rental_date >= '2024-10-01'
  AND rental_date < '2024-11-01';
  
SELECT DISTINCT city
FROM Staffs;

SELECT staff_id, full_name  FROM Staffs
WHERE city IN ('Hanoi', 'Da Nang'); 

SELECT customer_id, full_name FROM Customers
WHERE license_no IS NULL;

-- Tìm nhân viên có lương cơ bản cao hơn mức lương trung bình của toàn công ty
SELECT staff_id, full_name FROM Staffs
WHERE salary_base > (SELECT AVG(salary_base) FROM Staffs);

-- Hiển thị rental_id, full_name (khách), full_name (nhân viên) và status của các hợp đồng có trạng thái 'PickedUp
SELECT rental_id, full_name, full_name FROM Rentals AS r
JOIN Customers AS c
ON r.customer_id = c.customer_id 
JOIN Staffs AS s
ON r.staff_id = s.staff_id
WHERE status = "PickedUp";

SELECT s.staff_id,s.full_name,r.rental_id
FROM Staffs s
LEFT JOIN Rentals r 
ON s.staff_id = r.staff_id;

SELECT payment_method, SUM(amount) AS total
FROM Payments
GROUP BY payment_method;

SELECT s.full_name, COUNT(r.rental_id) AS contract_count
FROM Staffs AS s
INNER JOIN Rentals AS r
ON s.staff_id = r.staff_id
GROUP BY s.staff_id, s.full_name
HAVING contract_count >- 2;

SELECT r.rental_id,c.customer_name,s.staff_name,p.payment_method,p.amount
FROM Rentals AS r
INNER JOIN Customers
ON r.customer_id=c.customer_id
INNER JOIN Staffs AS s
ON r.staff_id = s.staff_id
INNER JOIN Payments
ON r.rental_id=p.rental_id




