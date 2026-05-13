CREATE DATABASE CarRentalManagement;
USE CarRentalManagement;

CREATE TABLE Vehicles(
	vehicle_id VARCHAR(5) PRIMARY KEY,
    vehicle_name VARCHAR(50) NOT NULL,
    vehicle_type VARCHAR(50) NOT NULL CHECK(vehicle_type = 'Sedan' OR vehicle_type = 'SUV' OR vehicle_type = 'Van' OR vehicle_type = 'Hatchback'),
    daily_rate DECIMAL(10,2) CHECK(daily_rate > 0),
    status VARCHAR(50) NOT NULL CHECK(status = 'Available' OR status = 'Rented' OR status = 'Maintenance') DEFAULT 'Available'
);

CREATE TABLE Clients(
	client_id VARCHAR(5) PRIMARY KEY,
    full_name VARCHAR(50) NOT NULL,
    citizen_id VARCHAR(15) NOT NULL UNIQUE,
    phone_number VARCHAR(11) NOT NULL,
    register_date DATE DEFAULT (CURRENT_TIMESTAMP())
);

CREATE TABLE Rentals(
	rental_id VARCHAR(5) PRIMARY KEY,
    client_id VARCHAR(5) NOT NULL,
    vehicle_id VARCHAR(5) NOT NULL,
    start_date DATE NOT NULL,
    expected_return_date DATE NOT NULL,
    total_amount DECIMAL(10,2) CHECK(total_amount >= 0),
    status VARCHAR(50) CHECK(status = 'Active' OR status = 'Completed' OR status = 'Cancelled') DEFAULT 'Active',
    UNIQUE(client_id, vehicle_id),
    FOREIGN KEY (client_id) REFERENCES Clients(client_id),
    FOREIGN KEY (vehicle_id) REFERENCES Vehicles(vehicle_id)
);

CREATE TABLE Payments(
	payment_id VARCHAR(5) PRIMARY KEY,
    rental_id VARCHAR(5) NOT NULL,
    payment_date DATE NOT NULL,
    amount DECIMAL(10,2) NOT NULL CHECK(amount > 0),
    method VARCHAR(20) NOT NULL CHECK(method = 'Cash' OR method = 'Card' OR method = 'Transfer'),
    FOREIGN KEY (rental_id) REFERENCES Rentals(rental_id)
);

CREATE TABLE Maintenance_Logs(
	log_id INT PRIMARY KEY,
    vehicle_id VARCHAR(5) NOT NULL,
    description TEXT NOT NULL,
    maintenance_date DATE NOT NULL,
    cost DECIMAL(10,2) CHECK(cost >= 0) DEFAULT 0, 
    FOREIGN KEY (vehicle_id) REFERENCES Vehicles(vehicle_id)
);

INSERT INTO Vehicles(vehicle_id, vehicle_name, vehicle_type, daily_rate, status)
VALUES	('V001', 'Toyota Vios', 'Sedan', 700000, 'Available'),
		('V002', 'Hyundai Tucson', 'SUV', 1200000, 'Rented'),
        ('V003', 'Ford Transit', 'Van', 1800000, 'Available'),
        ('V004', 'TMazda CX5', 'SUV', 1300000, 'Maintenance'),
        ('V005', 'Kia Morning', 'Hatchback', 500000, 'Available');

INSERT INTO Clients(client_id, full_name, citizen_id, phone_number, register_date)
VALUES	('C001', 'Nguyen Van An', '001199900001', '0901112223', '2024-01-15'),
		('C002', 'Tran Thi Bich', '001198800002', '0988877766', '2024-06-20'),
        ('C003', 'Le Hoang Nam', '001200000003', '0903334445', '2025-03-10'),
        ('C004', 'Nguyen Minh Duc', '001199500004', '0355556667', '2023-12-05'),
        ('C005', 'Pham Thu Ha','001200100005', '0779998881', '2026-01-01');

INSERT INTO Rentals(rental_id, client_id, vehicle_id, start_date, expected_return_date, total_amount, status)
VALUES	('R001', 'C001', 'V002', '2025-01-10', '2025-01-15', 6000000, 'Active'),
		('R002', 'C002', 'V001', '2025-02-05', '2025-02-08', 2100000, 'Completed'),
        ('R003', 'C003', 'V003', '2025-03-12', '2025-03-15', 5400000, 'Completed'),
        ('R004', 'C004', 'V005', '2024-12-20', '2024-12-22', 1000000, 'Completed'),
        ('R005', 'C005', 'V004', '2026-01-05', '2026-01-10', 6500000, 'Cancelled');

INSERT INTO Payments(payment_id, rental_id, payment_date, amount, method)
VALUES	('P001', 'R002', '2025-02-08', 2100000, 'Cash'),
		('P002', 'R003', '2025-03-15', 5400000, 'Transfer'),
        ('P003', 'R004', '2024-12-22', 1000000, 'Card'),
        ('P004', 'R001', '2025-01-10', 3000000, 'Transfer'),
        ('P005', 'R005', '2026-01-05', 2000000, 'Cash');

INSERT INTO Maintenance_Logs(log_id, vehicle_id, description, maintenance_date, cost)
VALUES	(1, 'V004', 'Bao duong dong co', '2025-12-01', 1500000),
		(2, 'V001', 'Thay dau may', '2023-11-15', 300000),
        (3, 'V003', 'Kiem tra phanh', '2024-05-20', 700000),
        (4, 'V005', 'Ve sinh noi that', '2023-10-10', 200000),
        (5, 'V002', 'Sua dieu hoa', '2025-01-05', 900000);
        
-- Lenh update
UPDATE Vehicles
SET daily_rate= daily_rate*1.1
WHERE vehicle_type='SUV';

-- Lenh delete
DELETE FROM Maintenance_Logs
WHERE cost < 500000 and maintenance_date < '2024-01-01';

-- Truy van co ban
-- 1
SELECT *
FROM Rentals
WHERE start_date between '2025-01-01' and '2025-03-31';

-- 2
SELECT full_name,phone_number
FROM clients
WHERE full_name like 'Nguyen%' and year(register_date) <'2025';

-- 3
SELECT *
FROM Payments 
ORDER BY amount desc 
LIMIT 4 offset 2;

-- Truy van nang cao
-- 1
SELECT v.vehicle_name,v.vehicle_type,r.start_date,r.total_amount
FROM vehicles v
LEFT JOIN rentals r on v.vehicle_id= r.vehicle_id;

-- 2
SELECT v.vehicle_id,v.vehicle_name,SUM(p.amount) as Total_amount
FROM vehicles v
LEFT JOIN rentals r on v.vehicle_id= r.vehicle_id
LEFT JOIN payments p on p.rental_id= r.rental_id
GROUP BY v.vehicle_id,v.vehicle_name
HAVING Total_amount > 20000000;

-- 3
SELECT v.vehicle_type,count(r.rental_id) as retal_count
FROM vehicles v
JOIN rentals r on r.vehicle_id = v.vehicle_id
GROUP BY v.vehicle_type
ORDER BY retal_count desc
LIMIT 1;

-- P4 INDEX VA VIEW
-- 1
CREATE INDEX idx_rental_dates ON Rentals(start_date,expected_return_date);

-- 2
CREATE VIEW  vw_vehicle_status_summary AS
SELECT v.vehicle_name,v.vehicle_type,count(r.rental_id) as rental_count,sum(r.total_amount) as total_revenue
FROM vehicles v
LEFT JOIN rentals r on v.vehicle_id = r.vehicle_id
GROUP BY v.vehicle_id,v.vehicle_name,v.vehicle_type;

-- 5 TRIGGER
DELIMITER // 
CREATE TRIGGER  trg_after_payment_insert
AFTER INSERT 
ON Payments
FOR EACH ROW
BEGIN 
	-- Khai bao bien 
	DECLARE v_vehicle_id varchar(5);
    SELECT vehicle_id INTO v_vehicle_id FROM rentals
    WHERE  rental_id = NEW.rental_id;
    
	UPDATE Rentals 
    SET status =  'Completed'
    WHERE rental_id = NEW.rental_id;
    
    UPDATE Vehicles 
    SET status = 'Available'
    WHERE vehicle_id = v_vehicle_id;
		
END //
DELIMITER ;

-- 2 
DELIMITER //
CREATE TRIGGER  trg_prevent_delete_active_client
BEFORE DELETE 
ON clients
FOR EACH ROW
BEGIN 
	-- Tao bien
    DECLARE v_total_rental int;
	SELECT Count(*) INTO v_total_rental
    FROM rentals
    WHERE client_id =old.client_id and status ='Active';
    
    -- Kiem tra loi
    IF v_total_rental > 0
    THEN 
		SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Loi roi ko the xoa';
	END IF;
END //
DELIMITER ;

-- 6 STORED PROCEDURE & TRANSACTION
DELIMITER //
CREATE PROCEDURE sp_get_vehicle_availability.h(
	IN p_vehicle_id VARCHAR(10),
    OUT p_message VARCHAR(50)
)
BEGIN 
	-- Kiem tra dieu kien
    IF NOT EXISTS(
		SELECT 1
        FROM vehicles
        WHERE vehicle_id = p_vehicle_id
    ) THEN 
		SET p_message = 'Vehicle not found';
	ELSE 
		IF EXISTS(
			SELECT 1
            FROM rentals
            WHERE vehicle_id =  p_vehicle_id and status = 'Active'
        ) THEN 
			SET p_message = 'Busy';
		ELSE 
			SET p_message = 'Ready';
		END IF;
	END IF;
END //
DELIMITER ;