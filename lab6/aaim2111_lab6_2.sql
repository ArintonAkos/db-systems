-- Nev: Arinton Akos
-- Sorszam: 2

use Lab6_Mozi;

-- Vezessük fel az int típusú bevétel mezőt a Filmek táblához,
-- alapértelmezetten az értéke legyen 0.

ALTER TABLE Vetites
DROP CONSTRAINT IF EXISTS FK_Vetites_Termek;
DROP TABLE IF EXISTS Termek;

IF NOT EXISTS (
	SELECT *
	FROM sys.columns
	WHERE object_id = OBJECT_ID(N'[dbo].[Filmek]')
		AND name = 'Bevetel'
)
BEGIN
	ALTER TABLE Filmek
	ADD Bevetel INT DEFAULT(0);
END
GO

-- Készítsünk egy Termek táblát, amely tartalmazzon egy int
-- típusú TeremID mezőt, amely a terem azonosítója legyen,
-- illetve a Termek tábla tartalmazzon egy int típusú 
-- kapacitás mezőt is, ez a terem férőhelyeinek számát
-- tartalmazza, alapértelmezetten legyen 30.
CREATE TABLE Termek (
	TeremID INT IDENTITY,
	Kapacitas INT DEFAULT(30),
	CONSTRAINT PK_TeremID PRIMARY KEY(TeremID),
);
GO

-- Módosítsuk a Vetítés táblát úgy, hogy a Terem mező helyett
-- egy TeremID nevű, int típusú mező legyen, mely egy 
-- hivatkozás legyen a megfelelő termekre. A már az 
-- adatbázisban levő vetítések ne vesszenek el, hanem az 
-- eddigi Terem értékek legyenek TeremID-k, és ehhez mérten
-- vezessük fel a még nem létező termeket a Termek táblába.
BEGIN TRANSACTION;

IF EXISTS (
	SELECT *
	FROM sys.columns
	WHERE object_id = OBJECT_ID(N'[dbo].[Vetites]')
		AND name = 'TeremID'
)
BEGIN
	ALTER TABLE Vetites
	DROP COLUMN TeremID;
END
GO

ALTER TABLE Vetites 
ADD TeremID INT
CONSTRAINT FK_Vetites_Termek FOREIGN KEY(TeremID) REFERENCES Termek(TeremID);

SET IDENTITY_INSERT Termek ON

INSERT INTO Termek(TeremID, Kapacitas)
SELECT DISTINCT Terem, 30
FROM Vetites
WHERE Terem IS NOT NULL;

SET IDENTITY_INSERT Termek OFF
GO

UPDATE Vetites 
SET TeremID = Terem;

--ALTER TABLE Vetites
--DROP COLUMN Terem;

COMMIT;
GO

-- Írj tárolt eljárást mely egy Vetitést vezet fel és a
-- következő paraméterekkel rendelkezik: @FilmCim, @Datum,
-- @TeremID, @JegyAr. Ellenorizzuk hogy a film mar letezik
-- ha nem kezeljuk hibaként. Abban az esetben ha a terem nem
-- letezik szurjuk be, használva az alapértelmezett férőhely 
-- számot. Ellenőrizuk a beszurás előtt, hogy szabad-e a terem,
-- s ha nem akkor is teritsunk hibát.
DROP PROCEDURE IF EXISTS FelvezetVetitest;
GO

CREATE PROCEDURE FelvezetVetitest(
	@FilmCim VARCHAR(100),
	@Datum DATETIME,
	@TeremID INT,
	@JegyAr DECIMAL(18, 2)
)
AS
BEGIN

	SET NOCOUNT ON;

	-- Ellenorizzuk hogy a film mar letezik
	-- ha nem kezeljuk hibaként.
	DECLARE @FilmID INT;

	SELECT @FilmID = FilmID
	FROM Filmek 
	WHERE FilmCim = @FilmCim;

	IF @FilmID IS NULL
	BEGIN
		RAISERROR('A film nem létezik!', 16, 1);
		RETURN;
	END

	-- Abban az esetben ha a terem nem
	-- letezik szurjuk be, használva az alapértelmezett férőhely 
	-- számot.
	DECLARE @TeremKapacitas INT;

	SELECT @TeremKapacitas = kapacitas 
	FROM Termek WHERE TeremID = @TeremID;

	IF @TeremKapacitas IS NULL
	BEGIN
		SET IDENTITY_INSERT Termek ON

		INSERT INTO Termek (TeremID, kapacitas) 
		VALUES (@TeremID, 30);

		SET IDENTITY_INSERT Termek OFF
	END

	-- Ellenőrizuk a beszurás előtt, hogy szabad-e a terem,
	-- s ha nem akkor is teritsunk hibát.
	DECLARE @VetitesekSzama int;

	SELECT @VetitesekSzama = COUNT(*)
	FROM Vetites
	WHERE FilmID = @FilmID AND VetitesIdopontja = @Datum 
		AND TeremID = @TeremID;

	IF @VetitesekSzama > 0
	BEGIN
		RAISERROR('A terem nem szabad!', 16, 1);
		RETURN;
	END

	INSERT INTO Vetites (FilmID, VetitesIdopontja, TeremID, Ar)
	VALUES (@FilmID, @Datum, @TeremID, @JegyAr);
END
GO

EXEC FelvezetVetitest 'No time to die', '2022-10-12 11:52:00', 8, 14.3
EXEC FelvezetVetitest 'No time to die', '2022-10-12 11:53:00', 9, 14.3
GO

-- EXEC FelvezetVetitest 1,'aaa'

-- Írjunk Insert Trigger-t, amely egy új vetítés beszúrása esetén
-- megfelelően módosítsa a vetített film bevételét. (növeli a vetítés
-- termének kapacitása * árral az adott film bevételét).
DROP TRIGGER IF EXISTS FrissitBevetelt;
GO

CREATE TRIGGER FrissitBevetelt
ON Vetites
AFTER INSERT
AS
BEGIN
	SET NOCOUNT ON;

	UPDATE Filmek
	SET bevetel = ISNULL(bevetel, 0) + (I.Ar * T.kapacitas)
	FROM Filmek F
	JOIN inserted I ON I.FilmID = F.FilmID
	JOIN Termek T ON T.TeremID = I.TeremID
	WHERE F.FilmID = I.FilmID;
END
GO

-- Írjunk Update Trigger-t, amely egy vetítés időpontjának módosításakor
-- ellenőrizze, hogy a módosított időpontban ugyanabból a filmből nincs-e
-- már más vetítés. Ha ilyen problémába ütközünk akkor megfelelő hibakezelést
-- végezzünk.
DROP TRIGGER IF EXISTS EllenorizVetitesModositasakor;
GO

CREATE TRIGGER EllenorizVetitesModositasakor
ON Vetites
AFTER UPDATE
AS
BEGIN
	SET NOCOUNT ON;

	SELECT * FROM INSERTED;
	SELECT * FROM DELETED;

	SELECT U.VetitesID, U.VetitesIdopontja, U.FilmID
	INTO #FrissitettSorok
	FROM INSERTED U
	LEFT JOIN DELETED R ON U.VetitesID = R.VetitesID
	WHERE U.VetitesIdopontja <> R.VetitesIdopontja;

	SELECT V.VetitesID, V.VetitesIdopontja
	INTO #VetitesekUgyanabbanAzIdopontban 
	FROM #FrissitettSorok F
	LEFT JOIN Vetites V ON V.FilmID = F.FilmID
	WHERE V.VetitesIdopontja = F.VetitesIdopontja 
		AND V.VetitesID <> F.VetitesID

	DROP TABLE IF EXISTS #FrissitettSorok;

	IF EXISTS (
		SELECT 1
		FROM #VetitesekUgyanabbanAzIdopontban
	)
	BEGIN
		RAISERROR('Mar van mas vetites ugyanebbol a filmbol!', 16, 1);
		DROP TABLE IF EXISTS #VetitesekUgyanabbanAzIdopontban;
		ROLLBACK TRANSACTION;
	END

	DROP TABLE IF EXISTS #VetitesekUgyanabbanAzIdopontban;
END
GO

-- Írjunk Delete Trigger-t (instead of), amely egy film törlése esetén meggyőződik róla, hogy 
-- a megfelelő referenciák is kitörlődnek az adatbázisból (Szerepel, Vetítés táblák). 
-- Ha egy színésznek nincs több filmje (nem jelenik meg a Szerepel táblában), akkor az adott
-- színészt is töröljük az adatbázisból.
DROP TRIGGER IF EXISTS TorolReferenciat;
GO

CREATE TRIGGER TorolReferenciat
ON Filmek
INSTEAD OF DELETE 
AS
BEGIN
	SELECT DISTINCT FilmID
	INTO #ToroltFilmIDK
	FROM deleted;

	DELETE FROM Szerepel
	WHERE FilmID IN (SELECT * FROM #ToroltFilmIDK);

	DELETE FROM Vetites
	WHERE FilmID IN (SELECT * FROM #ToroltFilmIDK);

	SELECT DISTINCT E.SzineszID
	INTO #SzineszekFilmNelkul
	FROM (
		SELECT Sz.SzineszID, COUNT(F.FilmID) FilmekbenSzerepel
		FROM Szerepel SZ
		LEFT JOIN Filmek F ON F.FilmID = SZ.FilmID
		GROUP BY SzineszID
	) E
	WHERE E.FilmekbenSzerepel = 0;
	
	DELETE FROM Szineszek
	WHERE SzineszID IN (
		SELECT * FROM #SzineszekFilmNelkul
	);

	DROP TABLE #SzineszekFilmNelkul;
	DROP TABLE #ToroltFilmIDK;
END
GO

-- Írjunk tárolt eljárást új film felvezetésére, mely paraméterei @Cim:string,
-- @MegjEv:int, @Hossz:int, @StudioID:int, @MufajID:int, @Szineszek:String.
-- Ha egy Stúdió vagy Műfaj nem létezik akkor dobjunk hibaüzenetet.
-- A Színészek paraméter egy sztring, melyben a film szereplőinek ID-jai vannak
-- felsorolva, vesszővel elválasztva, az első szereplő a film csillaga. 
-- (pl: “1,12,32,11,3,4”, ebben az esetben az 1-es színész a csillagunk,
-- a többiek pedig a mellékszereplők) Ezt a sztringet parse-olni kell,
-- tehát fel kell bontani a különböző komponenseire, ezek lesznek a
-- különböző SzínészID-k. Ha egy színész nem létezik az itt felsoroltak
-- közül akkor dobjunk hibaüzenetet.
DROP PROCEDURE IF EXISTS FelvezetUjFilmet;
GO

CREATE PROCEDURE FelvezetUjFilmet(
	@Cim VARCHAR(100),
	@MegjEv INT,
	@Hossz INT,
	@StudioID INT,
	@MufajID INT,
	@Szineszek VARCHAR(100)
)
AS
BEGIN
	SET NOCOUNT ON
	IF NOT EXISTS (
		SELECT 1
		FROM Studiok
		WHERE StudioID = @StudioID
	)
	BEGIN
		RAISERROR('Nem letezo studio!', 16, 1);
		RETURN;
	END

	IF NOT EXISTS (
		SELECT 1
		FROM Mufajok
		WHERE MufajID = @MufajID
	)
	BEGIN
		RAISERROR('Nem letezo mufaj!', 16, 1);
		RETURN;
	END

	SELECT value
	INTO #Szineszek
	FROM string_split(@Szineszek, ',')
	WHERE RTRIM(value) <> '';

	SELECT * FROM #Szineszek;

	DECLARE SZ_CURSOR CURSOR FOR
	SELECT *
	FROM #Szineszek;

	DECLARE @Csillag INT;
	OPEN SZ_CURSOR;
	FETCH NEXT FROM SZ_CURSOR INTO @Csillag;

	IF @@FETCH_STATUS <> 0
	BEGIN
		RAISERROR('Hiba, nincs szinesz megadva!', 16, 1);
		RETURN;
	END

	DECLARE @Szinesz INT;
	FETCH NEXT FROM SZ_CURSOR INTO @Szinesz;

	WHILE @@FETCH_STATUS = 0  
	BEGIN  
		  IF NOT EXISTS (
			SELECT 1
			FROM Szineszek SZ
			WHERE SZ.SzineszID = @Szinesz
		  )
		  BEGIN
			RAISERROR('Hiba, nem letezo szinesz', 16, 1);
			RETURN;
		  END

		  FETCH NEXT FROM SZ_CURSOR INTO @Szinesz 
	END 

	CLOSE SZ_CURSOR;
	OPEN SZ_CURSOR; --- Visszaszoktetjuk a cursort az elejere

	FETCH NEXT FROM SZ_CURSOR INTO @Csillag;
	
	INSERT INTO Filmek 
	VALUES (
		@Cim, @StudioID, @MufajID, @Csillag, @MegjEv, @Hossz, 0
	);
	DECLARE @FilmID INT;
	SELECT @FilmID = SCOPE_IDENTITY();


	FETCH NEXT FROM SZ_CURSOR INTO @Szinesz;

	WHILE @@FETCH_STATUS = 0  
	BEGIN  
		  INSERT INTO Szerepel
		  VALUES (@Szinesz, @FilmID);

		  FETCH NEXT FROM SZ_CURSOR INTO @Szinesz 
	END 

	CLOSE SZ_CURSOR;
	DEALLOCATE SZ_CURSOR;
	DROP TABLE #Szineszek;
END
GO

EXEC FelvezetUjFilmet 'Langelmek', 2016, 124, 1, 4, '4,2,3,5';
EXEC FelvezetUjFilmet 'Interstellar', 2014, 124, 2, 16, '4,2,3,5';