-- Nev: Arinton Akos
-- Csoport: 521/1
-- Sorszam: 2


/*
-------------------------------------

A. Feladatsor

-------------------------------------

 Az alábbi feladatokat oldjátok meg többféleképpen: 1. egyetlen 
 select-tel történő megoldás (természetesen lehet benne alkérdés),
 2. változók, nézetek vagy temporális táblák használatával 
 történő megoldás. Min 1x használni kell temporális táblát és 
 min 1x nézetet. SELECT utasítások segítségével:

*/

/*
-------------------------------------

1. Feladat

-------------------------------------

Adjuk meg, hogy a legkevesebb szobával rendelkező bentlakások közül
melyikben lakik a legtöbb szakról diák. (Bentlakasok.BNev, 
Bentlakasok.BCim, Bentlakasok.SzobakSzama)

*/

use Lab5_Bentlakas;

-- Egyetlen Select utasitassal

SELECT B.BNev, B.Cim, B.SzobakSzama
FROM Bentlakasok B
WHERE B.SzobakSzama = (
	SELECT MIN(Bentlakasok.SzobakSzama) 
	FROM Bentlakasok
)
AND B.BID IN (
	SELECT BE.BID
	FROM Bentlakasok BE
	LEFT JOIN Szobak SZ ON SZ.BentlakasID = BE.BID
	LEFT JOIN Lakik L ON L.SzobaSzam = SZ.SzobaSzam
	LEFT JOIN Diakok D ON D.DiakID = L.DiakID
	WHERE BE.SzobakSzama = (
		SELECT MIN(Bentlakasok.SzobakSzama) 
		FROM Bentlakasok
	)
	GROUP BY BE.BID
	HAVING COUNT(DISTINCT D.SzakID) = (
		SELECT MAX(BE.Szakokrol)
		FROM (
			SELECT COUNT(DISTINCT D.SzakID) AS Szakokrol
			FROM Bentlakasok BE
			LEFT JOIN Szobak SZ ON SZ.BentlakasID = BE.BID
			LEFT JOIN Lakik L ON L.SzobaSzam = SZ.SzobaSzam
			LEFT JOIN Diakok D ON D.DiakID = L.DiakID
			WHERE BE.SzobakSzama = (
				SELECT MIN(Bentlakasok.SzobakSzama) 
				FROM Bentlakasok
			)
			GROUP BY BE.BID
		) BE
	)
);

-- Temporialis tablakal es valtozokkal

DECLARE @MinSzobakSzama INT;
SELECT @MinSzobakSzama = MIN(Bentlakasok.SzobakSzama) 
FROM Bentlakasok;

DROP TABLE IF EXISTS #BentLakasokMinSzobaSzammal;
DROP TABLE IF EXISTS #BentLakasokSzakokkal;

SELECT *
INTO #BentLakasokMinSzobaSzammal
FROM Bentlakasok B
WHERE B.SzobakSzama = @MinSzobakSzama;

SELECT BMSZ.BID, D.SzakID
INTO #BentLakasokSzakokkal
FROM #BentLakasokMinSzobaSzammal BMSZ
LEFT JOIN Szobak SZ ON SZ.BentlakasID = BMSZ.BID
LEFT JOIN Lakik L ON L.SzobaSzam = SZ.SzobaSzam
LEFT JOIN Diakok D ON D.DiakID = L.DiakID
WHERE BMSZ.SzobakSzama = (
	SELECT MIN(Bentlakasok.SzobakSzama) 
	FROM Bentlakasok
);

SELECT B.BNev, B.Cim, B.SzobakSzama
FROM #BentLakasokMinSzobaSzammal B
WHERE B.BID IN (
	SELECT BE.BID
	FROM #BentLakasokSzakokkal BE
	GROUP BY BE.BID
	HAVING COUNT(DISTINCT BE.SzakID) = (
		SELECT MAX(BE.Szakokrol)
		FROM (
			SELECT COUNT(DISTINCT BE.SzakID) Szakokrol
			FROM #BentLakasokSzakokkal BSZ
			GROUP BY BSZ.BID
		) BE
	)
);

DROP TABLE #BentLakasokSzakokkal;
DROP TABLE #BentLakasokMinSzobaSzammal;


/*
-------------------------------------

2. Feladat

-------------------------------------

Adjuk meg azon diákokat, akik minden szobatípusú szobában 
laktak eddig (vagy laknak jelenleg) a következő formában: 
Vezetéknév_Keresztnév (Életkor). Pl. Mézga_Géza (19)!

*/

SELECT CONCAT(D.Vezeteknev, '_', D.Keresztnev, ' (', D.Eletkor, ')') AS Diak
FROM (
	SELECT *, DATEDIFF(YEAR, Diakok.SzulDatum, GETDATE()) Eletkor
	FROM Diakok
) D
WHERE D.DiakID IN (
	SELECT L.DiakID -- Azok a diakok, akik eddig minden szobatipusban laktak mar
	FROM Lakik L
	JOIN Szobak Sz ON L.SzobaSzam = Sz.SzobaSzam
	GROUP BY L.DiakID
	HAVING COUNT(DISTINCT Sz.SzobaTipusID) = (
		SELECT COUNT(SZT.SzobaTipusID)
		FROM SzobaTipusok SZT
	)
);

-- Nezetekkel

DROP VIEW IF EXISTS DiakokEletkorral;
DROP VIEW IF EXISTS DiakokAkikLaktakAzOsszesSzobatipusban;
GO

CREATE VIEW DiakokEletkorral AS 
SELECT Diakok.DiakID, Diakok.VezetekNev, Diakok.KeresztNev, DATEDIFF(YEAR, Diakok.SzulDatum, GETDATE()) Eletkor
FROM Diakok;
GO

CREATE VIEW DiakokAkikLaktakAzOsszesSzobatipusban AS
SELECT L.DiakID -- Azok a diakok, akik eddig minden szobatipusban laktak mar
FROM Lakik L
JOIN Szobak Sz ON L.SzobaSzam = Sz.SzobaSzam
GROUP BY L.DiakID
HAVING COUNT(DISTINCT Sz.SzobaTipusID) = (
	SELECT COUNT(SZT.SzobaTipusID)
	FROM SzobaTipusok SZT
);
GO

SELECT CONCAT(DE.Vezeteknev, '_', DE.Keresztnev, ' (', DE.Eletkor, ')') AS Diak
FROM DiakokEletkorral DE
WHERE DE.DiakID IN (
	SELECT * 
	FROM DiakokAkikLaktakAzOsszesSzobatipusban
);


DROP VIEW DiakokEletkorral;
DROP VIEW DiakokAkikLaktakAzOsszesSzobatipusban;
GO


/*
-------------------------------------

B. Feladatsor

-------------------------------------

Az alábbi feladatokban is használjunk min 1 feladatnál temporális táblát
és min 1 feladatnál tábla típusú változót. Tárolt eljárások és függvények
segítségével oldjuk meg:

*/


/*
-------------------------------------

1. Feladat

-------------------------------------

 Írjunk függvényt, mely egy táblában visszatéríti azon diákokat (Diakok.VezetekNev-string-,
 Diakok.KeresztNev-string-, Szobak.SzobaSzam-int-, Szobak.Emelet-int-, Miota-date típusú),
 akik olyan szobában laknak jelenleg(!), ahol az ágyak száma nagyobb, mint @pAgyakSzama 
 (bemeneti paraméter, int típusú) és akik a @pSzakNev (string típusú, bemeneti paraméter)
 nevű szakra járnak!

*/

CREATE OR ALTER FUNCTION elsoFeladat (
	@pAgyakSzama INT,
	@pSzakNev VARCHAR(255)
)
RETURNS @keresettDiakok TABLE (
	 VezetekNev VARCHAR(255), 
	 KeresztNev VARCHAR(255), 
	 SzobaSzam INT,
	 Emelet INT,
	 Miota DATE
)
AS
BEGIN
	DECLARE @JelenlegLakik TABLE(
		DiakID INT,
		Miota DATE,
		SzobaSzam INT
	);

	INSERT INTO @JelenlegLakik
	SELECT L.DiakID, L.Miota, L.SzobaSzam
	FROM Lakik L
	WHERE L.Miota = (
		SELECT MAX(Lakik.Miota)
		FROM Lakik
		WHERE Lakik.DiakID = L.DiakID
		GROUP BY Lakik.DiakID
	);

	INSERT INTO @keresettDiakok
	SELECT D.VezetekNev, D.KeresztNev, SZ.SzobaSzam, SZ.Emelet, JL.Miota
	FROM @JelenlegLakik JL
	JOIN Diakok D ON D.DiakID = JL.DiakID
	JOIN Szobak SZ ON SZ.SzobaSzam = JL.SzobaSzam
	JOIN SzobaTipusok SZT ON SZT.SzobaTipusID = SZ.SzobaTipusID
	JOIN Szakok SZA ON SZA.SzakID = D.SzakID 
	WHERE SZT.AgyakSzama > @pAgyakSzama AND SZA.SzakNev = @pSzakNev;
	
	RETURN;
END;
GO

--SELECT * FROM elsoFeladat(2, 'info');
--GO

/*
-------------------------------------

2. Feladat

-------------------------------------

Írjunk tárolt eljárást, amely bemenő paramétere: @pEmelet (int típusú).
A tárolt eljárás segítségével ellenőrizzük le, hogy @pEmelet értéke 0 és 10 
közötti érték. Ha nem, akkor írjunk ki megfelelő hibaüzenetet.
Ellenkező esetben írassuk ki azon legfiatalabb diákokat, akik laktak 
(vagy laknak) olyan szobában, amely @pEmelet-nél magasabb emeleten található
és akik költöztek legtöbb @pSzam alkalommal az utóbbi @pSzam hónapban! 
Ügyeljünk arra, hogy lehet olyan diák, aki egyszer sem költözött az elmúlt @pSzam hónapban! 

*/

CREATE OR ALTER PROCEDURE masodikFeladat (
	@pEmelet INT, 
	@pSzam INT
)
AS
BEGIN
	SET NOCOUNT ON

	IF (@pEmelet > 10 OR @pEmelet < 0)
	BEGIN
		RAISERROR('A megadott emelet helytelen! 0 es 10 kozotti ertek kell legyen!', 12, 1)
		RETURN -2
	END
	

	SELECT DiakID, COUNT(DiakID) Koltozesek
	INTO #UtolsoNHonapbanKoltozesekSzamaDiakonkent
	FROM Lakik L
	JOIN Szobak SZ ON L.SzobaSzam = SZ.SzobaSzam
	WHERE DATEDIFF(MONTH, L.Miota, GETDATE()) < @pSzam
	GROUP BY DiakID

	SELECT D.VezetekNev, D.KeresztNev
	FROM Diakok D
	JOIN #UtolsoNHonapbanKoltozesekSzamaDiakonkent UKSZ ON UKSZ.DiakID = D.DiakID
	JOIN Lakik L ON D.DiakID = L.DiakID
	JOIN Szobak SZ ON L.SzobaSzam = SZ.SzobaSzam
	WHERE DATEDIFF(YEAR, D.SzulDatum, GETDATE()) = ( -- legfiatalabb diákokat, akik laktak  vagy laknak) olyan szobában, amely @pEmelet-nél magasabb emeleten található és akik költöztek legtöbb @pSzam alkalommal az utóbbi @pSzam hónapban
		SELECT MIN(DATEDIFF(YEAR, D.SzulDatum, GETDATE()))
		FROM Diakok D
		JOIN #UtolsoNHonapbanKoltozesekSzamaDiakonkent UKSZ ON UKSZ.DiakID = D.DiakID
	)
	AND SZ.Emelet > @pEmelet AND UKSZ.Koltozesek <= @pSzam
	GROUP BY D.VezetekNev, D.KeresztNev

END
GO

DECLARE @pEmelet INT = 1, @pSzam INT = 5, @RET INT

EXEC @RET = masodikFeladat @pEmelet, @pSzam
GO

/*
-------------------------------------

3. Feladat

-------------------------------------

Írjunk függvényt, mely visszatéríti, hogy a paraméterként megadott diák 
(@pDiakVNev-string -, @pDiakKNev-string-, @pSzulDatum-dátum típusú) 
hány bentlakásban NEM lakott az elmúlt @pEv (@pEv-int típusú) évben!

Megj. Ellenőrizzük a bemeneti adatok helyességét: ne legyen üres, 
illetve létezzen az adott diák, @pEv értéke legyen >=1. 
Nem megfelelő adatok esetén térítsünk vissza -2-t!

*/

CREATE OR ALTER FUNCTION harmadikFeladat (
	@pDiakVNev VARCHAR(255),
	@pDiakKNev VARCHAR(255),
	@pSzulDatum DATE, 
	@pEv INT
)
RETURNS INT
AS
BEGIN
	IF NOT EXISTS(
		SELECT 1
		FROM Diakok
		WHERE 
			Diakok.VezetekNev = @pDiakVNev AND
			Diakok.KeresztNev = @pDiakKNev AND
			Diakok.SzulDatum = @pSzulDatum
	)
	BEGIN
		RETURN -2
	END

	IF @pEv < 1
	BEGIN
		RETURN -2
	END

	DECLARE @bentlakasokSzama INT;
	
	SELECT @bentlakasokSzama = COUNT(BID)
	FROM Bentlakasok;

	RETURN (
		SELECT @bentlakasokSzama - COUNT(DISTINCT B.BID)
		FROM Bentlakasok B
		JOIN Szobak SZ ON SZ.BentlakasID = B.BID
		JOIN Lakik L ON L.SzobaSzam = SZ.SzobaSzam
		JOIN Diakok D ON D.DiakID = L.DiakID
		WHERE DATEDIFF(YEAR, L.Miota, GETDATE()) <= @pEv AND
			  D.VezetekNev = @pDiakVNev AND
			  D.KeresztNev = @pDiakKNev AND
			  D.SzulDatum = @pSzulDatum 
	);
END
GO

DECLARE @pDiakVNev VARCHAR(30) = 'Aradi', @pDiakKNev VARCHAR(30) = 'Mate', @pSzulDatum DATE = '2003-10-01', @pEv INT = 10, @RET INT

EXEC @RET = harmadikFeladat @pDiakVNev, @pDiakKNev, @pSzulDatum, @pEv
SELECT @RET
GO
/*
-------------------------------------

4. Feladat

-------------------------------------

Írjunk tárolt eljárást, mely bemenő paraméterei: @pVNev-string -, @pKNev-string-,
@pSzulDatum-dátum típusú. Ha valamelyik bemeneti paraméterünk nem helyes 
(pl. üres string, mai dátumnál régebbi dátum), térítsünk vissza -1-et. 

A tárolt eljárás segítségével írjuk ki azon szakok nevét, amelyek diákjai több 
bentlakásban szoktak lakni, mint ahány bentlakásban NEM lakott a megadott diák.
Kimeneti paraméterben (@pOut) adjuk meg a feltételt teljesítő szakok számát, 
visszatérítési érték pedig legyen 0. Ha egyetlen szak sem teljesíti a feltételt,
a visszatérítési érték legyen: -2. Megj (teljes pontra): Használjuk az előző
feladatban megírt függvényt.

*/

CREATE OR ALTER PROCEDURE negyedikFeladat (
	@pVNev VARCHAR(255), 
	@pKNev VARCHAR(255),
	@pSzulDatum DATE, 
	@pOut INT OUT
)
AS
BEGIN
	SET NOCOUNT ON

	IF @pVNev = '' OR @pKNev = '' OR @pSzulDatum > GETDATE() 
	BEGIN
        SET @pOut = -1;
        RETURN;
    END;
	
	DECLARE @bentlakasokSzama INT;
	
	SELECT @bentlakasokSzama = COUNT(BID)
	FROM Bentlakasok;

	DECLARE @bentLakasbanNemLakott INT;

	EXEC @bentLakasbanNemLakott = harmadikFeladat @pVNev, @pKNev, @pSzulDatum, 5000
	
	SELECT SZ.SzakNev
	FROM Szakok SZ
	LEFT JOIN Diakok D ON D.SzakID = SZ.SzakID
	LEFT JOIN Lakik L ON L.DiakID = D.DiakID
	LEFT JOIN Szobak S ON S.SzobaSzam = L.SzobaSzam
	GROUP BY SZ.SzakID, SZ.SzakNev
	HAVING COUNT(DISTINCT S.BentlakasID) > @bentLakasbanNemLakott;

	SELECT @pOut = @@ROWCOUNT;
	
	IF @@ROWCOUNT = 0
		RETURN 0;
	ELSE
		RETURN -2;
END
GO



/*
-------------------------------------

5. Feladat

-------------------------------------

 Írjunk tárolt eljárást, mellyel egy új diákra vonatkozó információkat vezethetünk fel az adatbázisba!
 A tárolt eljárás paraméterei: @pDiakVNev, @pDiakKNev, @pDiakCNP, @pSzakNev, @pSzobaSzam, @pBentlakasNev,
 @pMiota! 
 Ha az adott diák már létezik az adatbázisban (CNP-t elég ellenőrizni), írjunk ki megfelelő hibaüzenetet!
 A többi táblába való beszúrás előtt ellenőrizzük, hogy megtalálható-e minden más adat az adatbázisban 
 (pl. létezik-e az adott bentlakás, szak, szoba? stb.)! Ha nem, akkor szúrjuk be az összes megfelelő 
 táblába az új adatokat (a paraméterként meg nem adott értékeket NULL-ra állíthatjuk, ha NINCS az 
 adott mezőhöz Default megszorítás rendelve)!

*/

CREATE OR ALTER PROCEDURE otosFeladat (
	@pDiakVNev VARCHAR(255),
	@pDiakKNev VARCHAR(255),
	@pDiakCNP VARCHAR(13),
	@pSzakNev VARCHAR(255),
	@pSzobaSzam INT,
	@pBentlakasNev VARCHAR(255),
	@pMiota DATE
)
AS
BEGIN
	SET NOCOUNT ON;

	IF EXISTS(SELECT 1 FROM DIAKOK WHERE CNP = @pDiakCNP)
	BEGIN 
		RAISERROR('Nem letezo diak!', 12, 1);
		RETURN;
	END;

	DECLARE @SZID INT;

	SELECT @SZID = SzakID 
	FROM Szakok 
	WHERE SzakNev = @pSzakNev;

	DECLARE @BID INT;

	SELECT @BID = BID 
	FROM Bentlakasok 
	WHERE BNev = @pBentlakasNev;
	
	IF @SZID IS NULL
	BEGIN
		INSERT INTO Szakok (SzakNev)
		VALUES (@pSzakNev);

		SELECT @SZID = @@IDENTITY;
	END;
	
	IF @BID IS NULL
	BEGIN
		INSERT INTO Bentlakasok (BNev, SzobakSzama) 
		VALUES (@pBentlakasNev, 0);

		SELECT @BID = @@IDENTITY;
	END;
	
	INSERT INTO Diakok (CNP, VezetekNev, KeresztNev, SzakID, Email, SzulDatum) 
	VALUES(@pDiakCNP, @pDiakVNev, @pDiakKNev, @SZID, NULL, NULL);
	
	INSERT INTO Szobak (Emelet, BentlakasID, SzobaTipusID)
	VALUES (NULL, @BID, NULL);
	
	INSERT INTO Lakik (DiakID, Miota) 
	VALUES(SCOPE_IDENTITY(), @pMiota);
END;
GO