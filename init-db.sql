IF NOT EXISTS (SELECT
  name
FROM
  sys.databases
WHERE name = 'CPT')
BEGIN
  CREATE DATABASE CPT;
END
GO

-- Wait until CPT is online
DECLARE @retries INT = 10;
WHILE @retries > 0 AND DB_ID('CPT') IS NULL
BEGIN
  PRINT 'Waiting for CPT to be created...';
  SET @retries -= 1;
  WAITFOR DELAY '00:00:02';
END
GO

-- Now safely switch to CPT
USE CPT;
GO

-- Table: LiftCompanies
CREATE TABLE LiftCompanies (
    id INT PRIMARY KEY IDENTITY(1,1),
    name NVARCHAR(255) NOT NULL,
    telephone NVARCHAR(50) NOT NULL
);

-- Table: LiftTypes
CREATE TABLE LiftTypes (
    id INT PRIMARY KEY IDENTITY(1,1),
    type NVARCHAR(100) NOT NULL,
    description NVARCHAR(255) NOT NULL
);

-- Table: Lifts
CREATE TABLE Lifts (
    id INT PRIMARY KEY IDENTITY(1,1),
    liftTypeId INT NOT NULL,
    liftCompanyId INT NOT NULL,
    pricePerDay MONEY NOT NULL,
    FOREIGN KEY (liftTypeId) REFERENCES LiftTypes(id),
    FOREIGN KEY (liftCompanyId) REFERENCES LiftCompanies(id)
);

-- Table: LiftOrders
CREATE TABLE LiftOrders (
    id INT PRIMARY KEY IDENTITY(1,1),
    liftId INT NOT NULL,
    deliveryDate DATE NOT NULL,
    returnDate DATE NOT NULL,
    confirmationNumber NVARCHAR(100) NOT NULL,
    notes NVARCHAR(MAX),
    FOREIGN KEY (liftId) REFERENCES Lifts(id)
);

-- Seed data for LiftCompanies with fake phone numbers
-- LiftCompanies
SET IDENTITY_INSERT LiftCompanies ON;
INSERT INTO LiftCompanies (id, name, telephone) VALUES
(1, 'United Rentals', '555-0100'),
(2, 'Sunbelt Rentals', '555-0200'),
(3, 'Home Depot Rental', '555-0300'),
(4, 'Lowes Tool Rental', '555-0400'),
(5, 'Genie Equipment', '555-0500'),
(6, 'JLG Industries', '555-0600');
SET IDENTITY_INSERT LiftCompanies OFF;

-- LiftTypes
SET IDENTITY_INSERT LiftTypes ON;
INSERT INTO LiftTypes (id, type, description) VALUES
(1, 'scissor_lift', 'Self-propelled scissor lifts for vertical access'),
(2, 'boom_lift', 'Articulating and telescopic boom lifts for reaching over obstacles'),
(3, 'cherry_picker', 'Compact lifts ideal for indoor use and tight spaces'),
(4, 'telehandler', 'Telescopic handlers with lifting and extending capabilities'),
(5, 'personnel_lift', 'Single-person vertical mast lifts for maintenance work'),
(6, 'spider_lift', 'Track-mounted lifts for rough terrain and outdoor use');
SET IDENTITY_INSERT LiftTypes OFF;

-- Lifts (30 total, ensuring at least 2 companies per lift type)
SET IDENTITY_INSERT Lifts ON;
INSERT INTO Lifts (id, liftTypeId, liftCompanyId, pricePerDay) VALUES
-- Scissor Lifts
(1, 1, 1, 85.00),   -- United Rentals
(2, 1, 2, 92.00),   -- Sunbelt Rentals
(3, 1, 3, 78.00),   -- Home Depot
(4, 1, 4, 82.00),   -- Lowes
(5, 1, 6, 88.00),   -- JLG

-- Boom Lifts
(6, 2, 1, 145.00),  -- United Rentals
(7, 2, 2, 155.00),  -- Sunbelt Rentals
(8, 2, 5, 165.00),  -- Genie
(9, 2, 6, 152.00),  -- JLG
(10, 2, 4, 142.00), -- Lowes

-- Cherry Pickers
(11, 3, 1, 95.00),  -- United Rentals
(12, 3, 3, 89.00),  -- Home Depot
(13, 3, 5, 98.00),  -- Genie
(14, 3, 2, 105.00), -- Sunbelt Rentals

-- Telehandlers
(15, 4, 2, 185.00), -- Sunbelt Rentals
(16, 4, 1, 175.00), -- United Rentals
(17, 4, 6, 195.00), -- JLG
(18, 4, 4, 172.00), -- Lowes
(19, 4, 5, 188.00), -- Genie

-- Personnel Lifts
(20, 5, 1, 65.00),  -- United Rentals
(21, 5, 3, 58.00),  -- Home Depot
(22, 5, 5, 72.00),  -- Genie
(23, 5, 2, 68.00),  -- Sunbelt Rentals
(24, 5, 4, 62.00),  -- Lowes

-- Spider Lifts
(25, 6, 6, 225.00), -- JLG
(26, 6, 2, 235.00), -- Sunbelt Rentals
(27, 6, 5, 245.00), -- Genie
(28, 6, 1, 215.00), -- United Rentals
(29, 6, 4, 220.00), -- Lowes
(30, 6, 3, 210.00); -- Home Depot

SET IDENTITY_INSERT Lifts OFF;

-- Sample LiftOrders
SET IDENTITY_INSERT LiftOrders ON;
INSERT INTO LiftOrders (id, liftId, deliveryDate, returnDate, confirmationNumber, notes) VALUES
(1, 1, '2025-07-25', '2025-07-27', 'UR-2025-001', 'Store ceiling light fixture replacement, main shopping floor'),
(2, 15, '2025-07-30', '2025-08-03', 'SB-2025-045', 'Warehouse racking installation, loading dock area'),
(3, 11, '2025-08-01', '2025-08-01', 'UR-2025-002', 'Security camera installation in electronics department'),
(4, 25, '2025-08-05', '2025-08-12', 'JLG-2025-078', 'Exterior store sign maintenance and seasonal banner installation'),
(5, 20, '2025-08-10', '2025-08-15', 'UR-2025-003', 'Inventory system setup on high shelving units');
SET IDENTITY_INSERT LiftOrders OFF;
