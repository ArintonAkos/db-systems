use Lab6_Mozi;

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

IF NOT EXISTS (
	SELECT *
	FROM sys.columns
	WHERE object_id = OBJECT_ID(N'[dbo].[Vetites]')
		AND name = 'Terem'
)
BEGIN
	ALTER TABLE Vetites
	ADD TeremID INT;

	ALTER TABLE 
END
GO

DROP TABLE IF EXISTS Termek;

CREATE TABLE Termek (
	TeremID INT IDENTITY,
	Kapacitas INT DEFAULT(30),
	CONSTRAINT PK_TeremID PRIMARY KEY(TeremID),
);