USE LAB21;

CREATE TABLE EkszerTipusok ( 
	EkszerTipusID int,
	EkszerTipusNev varchar(64),
	Leiras varchar(1024),
	CONSTRAINT PK_EkszerTipusID PRIMARY KEY(EkszerTipusID)
);
GO

CREATE TABLE Anyagok (
	AnyagID int,
	ANev varchar(64),
	EgysegAr real,
	CONSTRAINT PK_AnyagID PRIMARY KEY(AnyagID)
);
GO

CREATE TABLE Gyartok (
	GyCegNev varchar(64),
	Cim varchar(128),
	Varos varchar(128),
	CONSTRAINT PK_GyCegNev PRIMARY KEY(GyCegNev)
);
GO

CREATE TABLE Ekszerek (
	EkszerID int,
	EkszerNev varchar(128),
	GyartoCegNev varchar(64),
	EkszerTipusID int,
	EkszerAnyagID int,
	Ar real,
	DbSzam int,
	CONSTRAINT PK_EkszerID PRIMARY KEY(EkszerID),
	CONSTRAINT FK_Ekszerek_EkszerTipusok FOREIGN KEY(EkszerTipusID) REFERENCES EkszerTipusok(EkszerTipusID),
	CONSTRAINT FK_Ekszerek_Anyagok FOREIGN KEY(EkszerAnyagID) REFERENCES Anyagok(AnyagID)
);
GO

CREATE TABLE EkszerKepek (
	KepID int,
	EkszerID int,
	CONSTRAINT PK_KepID PRIMARY KEY(KepID),
	CONSTRAINT FK_EkszerKepek_Ekszerek FOREIGN KEY(EkszerID) REFERENCES Ekszerek(EkszerID)
);
GO

CREATE TABLE Megrendelok (
	MegRendeloID int primary key,
	MegrendeloNev varchar(128)
);
GO

CREATE TABLE Rendelesek (
	RendelesID int primary key,
	MegrendeloID int,
	Datum date,
	Vegosszeg real,
	CONSTRAINT FK_Rendelesek_Megrendelok FOREIGN KEY(MegrendeloID) REFERENCES Megrendelok(MegRendeloID)
);
GO

CREATE TABLE RendeltEkszerek (
	RendelesID int,
	EkszerID int, 
	Mennyiseg int,
	CONSTRAINT PK_RendelesID_EkszerID PRIMARY KEY(RendelesID, EkszerID),
	CONSTRAINT FK_RendeltEkszerek_Ekszerek FOREIGN KEY(EkszerID) REFERENCES Ekszerek(EkszerID),
	CONSTRAINT FK_RendeltEkszerek_Rendelesek FOREIGN KEY(RendelesID) REFERENCES Rendelesek(RendelesID)
);
GO

-- Szúrjunk be egy KepURL (string típusú) mezőt az EkszerKepek táblába,
-- melynek alapértelmezés szerinti értéke legyen: ‘google.com’!
ALTER TABLE EkszerKepek
ADD KepURL varchar(256) default 'google.com';
GO

-- Cseréljük át az ANev attribútumot AgyagNev-re az Anyagok táblában!
ALTER TABLE Anyagok
ADD AnyagNev varchar(128);
ALTER TABLE Anyagok
DROP COLUMN ANev;
GO

-- A Gyartok táblába szúrjuk be a GyartoID attribútumot, mely legyen
-- automatikusan sorszámozható és a Gyartok tábla elsődleges kulcsa.
-- A sorszámozást 2-től kezdjük és az értékek hármasával növekedjenek
-- (pl. 2,5,8 stb.).
ALTER TABLE Gyartok
DROP CONSTRAINT PK_GyCegNev;
ALTER TABLE Gyartok
ADD GyartoID INT IDENTITY(2, 3) PRIMARY KEY;
ALTER TABLE Ekszerek
ADD GyartoID INT;
GO

UPDATE E
SET E.GyartoId = Gy.GyartoID
FROM Ekszerek AS E
JOIN Gyartok AS GY ON GY.GyCegNev = E.GyartoCegNev;
GO

ALTER TABLE Ekszerek
ADD CONSTRAINT FK_Ekszerek_Gyartok FOREIGN KEY(GyartoID) REFERENCES Gyartok(GyartoID);
GO

ALTER TABLE Ekszerek
DROP COLUMN GyartoCegNev;
GO

-- Módosítsuk az EkszerTipusok tábla EkszerTipusNev mezőjét oly módon,
-- hogy értékei egyediek legyenek!
ALTER TABLE EkszerTipusok
ADD CONSTRAINT EgyediEkszerTipusNev UNIQUE(EkszerTipusNev);
GO

-- Módosítsuk a RendeltEkszerek Mennyiseg mezőjét oly módon,
-- hogy értéke csak 0-nál nagyobb érték lehessen!
ALTER TABLE RendeltEkszerek
ADD CONSTRAINT MinimumMennyiseg check(Mennyiseg > 0);
GO