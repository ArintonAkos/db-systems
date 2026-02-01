use Sajat;

DROP TABLE IF EXISTS Rides;
DROP TABLE IF EXISTS Payments;
DROP TABLE IF EXISTS Batteries;
DROP TABLE IF EXISTS Scooters;
DROP TABLE IF EXISTS Warehouses;
DROP TABLE IF EXISTS Users;
DROP TABLE IF EXISTS RolePermissions;
DROP TABLE IF EXISTS Roles;
DROP TABLE IF EXISTS Permissions;

CREATE TABLE Permissions (
	PermissionId INT IDENTITY(1, 1),
	PermissionName NVARCHAR(128),
	CanCreate BIT DEFAULT 0,
	CanView BIT DEFAULT 0,
	CanEdit BIT DEFAULT 0,
	CanDelete BIT DEFAULT 0,
	CONSTRAINT PK_Permissions_PermissionId PRIMARY KEY(PermissionId)
);

CREATE TABLE Roles (
	RoleId INT IDENTITY(1, 1),
	RoleName NVARCHAR(128),
	CONSTRAINT PK_Roles_RoleId PRIMARY KEY(RoleId),
);

CREATE TABLE RolePermissions  (
	PermissionId INT,
	RoleId INT,
	CONSTRAINT PK_RolePermissions_PermissionId PRIMARY KEY(PermissionId, RoleId),
	CONSTRAINT FK_RolePermissions_Roles FOREIGN KEY(RoleId) REFERENCES Roles(RoleId) ON DELETE CASCADE,
	CONSTRAINT FK_RolePermissions_Remissions FOREIGN KEY(PermissionId) REFERENCES [Permissions](PermissionId) ON DELETE CASCADE
);

CREATE TABLE Users (
	UserId INT IDENTITY(1, 1),
	Email NVARCHAR(256),
	PasswordHash NVARCHAR(256),
	FirstName NVARCHAR(128),
	LastName NVARCHAR(128),
	EmailConfirmed BIT DEFAULT 0,
	RoleId INT NULL DEFAULT NULL,
	CONSTRAINT PK_Users_UserId PRIMARY KEY(UserId),
	CONSTRAINT FK_Users_Roles FOREIGN KEY(RoleId) REFERENCES Roles(RoleId) ON DELETE SET NULL
);

CREATE TABLE Warehouses (
	WarehouseId INT IDENTITY(1, 1),
	Name NVARCHAR(128),
	MaxScooterSlots INT DEFAULT 0,
	MaxBatterySlots INT DEFAULT 0,
	CONSTRAINT PK_Warehouses_WarehouseId PRIMARY KEY (WarehouseId),
);

CREATE TABLE Scooters (
	ScooterId INT IDENTITY(1, 1),
	IsAvailable BIT DEFAULT 1,
	Longitude REAL NULL DEFAULT NULL,
	Latitude REAL NULL DEFAULT NULL,
	IsFaulted BIT DEFAULT 0,
	WarehouseId INT NULL DEFAULT NULL,
	IsInWarehouse BIT DEFAULT 0,
	CONSTRAINT PK_Scooters_ScooterId PRIMARY KEY(ScooterId),
	CONSTRAINT FK_Scoters_Warehouses FOREIGN KEY(WarehouseId) REFERENCES Warehouses(WarehouseId) ON DELETE SET NULL,
);

CREATE TABLE Batteries (
	BatteryId INT IDENTITY(1, 1),
	IsCharging BIT DEFAULT 0,
	Percentage INT,
	WarehouseId INT NULL DEFAULT NULL,
	ScooterId INT NULL DEFAULT NULL,
	IsInWarehouse BIT DEFAULT 0,
	IsFaulted BIT DEFAULT 0,
	CONSTRAINT PK_Batteries_BatteryId PRIMARY KEY (BatteryId),
	CONSTRAINT FK_Batteries_Scooters FOREIGN KEY(ScooterId) REFERENCES Scooters(ScooterId) ON DELETE SET NULL,
	CONSTRAINT FK_Batteries_Warehouses FOREIGN KEY(WarehouseId) REFERENCES Warehouses(WarehouseId) ON DELETE SET NULL,
);

-- Azt szeretnenk, hogy egy fizetesnel akar tobb utazast is tudjunk kifizetni
CREATE TABLE Payments (
	PaymentId INT IDENTITY(1, 1),
	PaymentValue REAL,
	PaymentTime DATETIME DEFAULT GETDATE(),
	UserId INT NULL,
	CONSTRAINT PK_Payments_PaymentId PRIMARY KEY (PaymentId),
	-- Nem szeretnenk kitorolni a fizetesi elozmenyeket, ha a felhasznalot torlik
	CONSTRAINT FK_Payments_Users FOREIGN KEY(UserId) REFERENCES Users(UserId) ON DELETE SET NULL,
	CONSTRAINT CK_Payments_PaymentValue CHECK (PaymentValue >= 0)
);

CREATE TABLE Rides (
	RideId INT IDENTITY(1, 1),
	StartTime DATETIME DEFAULT GETDATE(),
	EndTime DATETIME NULL DEFAULT NULL,
	Price REAL NULL DEFAULT NULL,
	UserId INT,
	ScooterId INT,
	PaymentId INT NULL,
	CONSTRAINT PK_Rides_RideId PRIMARY KEY (RideId),
	CONSTRAINT FK_Rides_Users FOREIGN KEY(UserId) REFERENCES Users(UserId) ON DELETE NO ACTION,
	CONSTRAINT FK_Rides_Scooters FOREIGN KEY(ScooterId) REFERENCES Scooters(ScooterId) ON DELETE NO ACTION,
	CONSTRAINT FK_Rides_Payments FOREIGN KEY(PaymentId) REFERENCES Payments(PaymentId) ON DELETE NO ACTION
);

INSERT INTO [Permissions]
VALUES 
	('HomePage', 1, 1, 1, 1), -- Admin
	('HomePage', 0, 1, 1, 0), -- Moderator
	('HomePage', 0, 1, 0, 0), -- User
	('Dashboard', 1, 1, 1, 1), -- Admin
	('Dashboard', 0, 1, 0, 0), -- Moderator
	('Dashboard', 0, 0, 0, 0); -- User

INSERT INTO Roles
VALUES 
	('Admin'),
	('Moderator'),
	('User');

INSERT INTO RolePermissions
VALUES 
	(1, 1),
	(4, 1),
	(2, 2),
	(5, 2),
	(3, 3),
	(6, 3);

INSERT INTO Users 
VALUES 
	('kis.pista@gmail.com', '!dg55[!32', 'Kis', 'Pista', 0, 3),
	('nagy.aron@yahoo.com', 'asd&*127Oasd9()134', 'Nagy', 'Aron', 1, 1),
	('szekely.zoltan@freemail.hu', 'as&*26S73As', 'Szekely', 'Zoltan', 1, 2),
	('ervenytelen.felhasznalo@teszt.ro', 'asdasd', 'Ervenytelen', 'Felhasznalo', 1, 3);

INSERT INTO Warehouses
VALUES
	('Kolozsvar', 150, 500),
	('Budapest', 340, 1000),
	('Sepsiszentgyorgy', 50, 240);

INSERT INTO Scooters
VALUES
	(1, 23.594422, 46.757504, 0, 1, 0),
	(1, 25.786280, 45.862401, 1, 3, 0),
	(0, 19.049071, 47.477768, 0, 2, 1);

INSERT INTO Batteries
VALUES
	(0, 72, NULL, 1, 0, 0),
	(0, 100, NULL, 2, 0, 0),
	(1, 14, 2, 2, 1, 0),
	(0, 0, 2, 2, 1, 1);

INSERT INTO Payments
VALUES
	(15.62, '2022-10-21 17:30', 3),
	(1.12, '2022-10-23 18:12', 3),
	(7.19, '2022-10-22 11:01', 1),
	(0.0, '2022-10-25 12:33', 2);

INSERT INTO Rides
VALUES 
	('2022-10-21 17:30', '2022-10-21 17:30', 15.62, 3, 1, 1),
	('2022-10-23 18:12', '2022-10-23 18:12', 1.12, 3, 2, 2),
	('2022-10-22 11:01', '2022-10-22 11:01', 7.19, 1, 2, 3),
	('2022-10-24 12:01', NULL, NULL, 1, 2, NULL);

/*
UPDATE Users
SET EmailConfirmed = 0
WHERE RoleId = 1;

UPDATE Rides 
SET EndTime = GETDATE(), Price = 0.00
WHERE EndTime IS NULL;

UPDATE P
SET P.PaymentValue = P.PaymentValue * 95 / 100
FROM Payments P
JOIN Users U ON P.UserId = U.UserId
WHERE U.RoleId = 2;

UPDATE S
SET S.WarehouseId = NULL
FROM Scooters S
WHERE S.WarehouseId NOT IN (
	SELECT WarehouseId FROM Warehouses
);

UPDATE Batteries
SET IsCharging = 0
WHERE (IsCharging = 1) AND (IsInWarehouse = 0 OR ScooterId IS NOT NULL);

DELETE FROM Payments
WHERE PaymentValue = 0.0;

DELETE FROM Roles
WHERE RoleName LIKE 'Admin%';

DELETE FROM Batteries
WHERE IsFaulted = 1 AND WarehouseId IS NOT NULL;


DELETE FROM Users
WHERE NOT EXISTS (
	SELECT UserId
	FROM Payments P
	WHERE P.UserId = Users.UserId
);

DELETE P
FROM Payments P
JOIN Users U ON U.UserId = P.UserId
JOIN Roles R ON U.RoleId = R.RoleId
WHERE P.PaymentValue = 0 AND R.RoleName = 'Admin';
*/