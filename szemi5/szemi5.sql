/*use Konyvesuzlet_szem4;
GO

CREATE OR ALTER PROCEDURE spLegkisebbOsszeguVasarlas(
	@pKezdoIdop date,
	@pVegsoIdop date,
	@pn smallint,
	@psz smallint
) AS
BEGIN
	SET NOCOUNT ON

	IF (@pKezdoIdop > GETDATE() OR @pVegsoIdop > GETDATE() OR @psz > @pn)
	BEGIN
		RAISERROR('hibas bemenet', 11, 1)
		RETURN -2
	END

	DROP TABLE IF EXISTS #MinKonyvek;
	DROP TABLE IF EXISTS #OsszVasarlasok;

	SELECT KonyvKod
	INTO #MinKonyvek
	FROM Konyvek
	WHERE MegjEv = (SELECT MIN(MegjEv) FROM Konyvek)

	SELECT V.VasarloID, SUM(ISNULL(K.EladasiAr, 0)) Osszeg
	INTO #OsszVasarlasok
	FROM Vasarlasok V
	JOIN VasarlasTartalma VT ON VT.VasarlasID = V.VID
	-- JOIN #MinKonyvek M ON M.KonyvKod = VT.KonyvKod
	JOIN Konyvek K ON K.KonyvKod = VT.KonyvKod
	WHERE (V.Datum BETWEEN @pKezdoIdop AND @pVegsoIdop)
	GROUP BY V.VasarloID;

	SELECT TOP(@pn) V.VNev, OV.Osszeg
	FROM #OsszVasarlasok OV
	JOIN Vasarlok V ON V.VasarloID = OV.VasarloID
	WHERE Osszeg = (SELECT MIN(Osszeg) FROM #OsszVasarlasok)

	IF @@ROWCOUNT < @psz
	BEGIN
		RAISERROR('Kevesebb talalat!', 11, 2)
		RETURN -1
	END
	ELSE
	BEGIN
		-- SELECT @pOut = -- atlag
		RETURN 0
	END


	DROP TABLE #MinKonyvek;
	DROP TABLE #OsszVasarlasok;
END

DECLARE @ret_val INT
EXEC @ret_val = spLegkisebbOsszeguVasarlas '1900-01-01', '2022-12-8', 2, 1,
	@Out OUT
SELECT @ret_val, @Out
*/
USE Meccsek_szem;

SELECT DISTINCT * 
FROM Csapatok Cs
JOIN Meccsek M ON M.Cs1OKod = Cs.OrszagKod OR M.Cs2OKod = Cs.OrszagKod
WHERE (M.Cs1OKod = (
	SELECT OrszagKod
	FROM Csapatok
	WHERE CsapatNev = 'angol valogatott'
) OR M.Cs2OKod = (
	SELECT OrszagKod
	FROM Csapatok
	WHERE CsapatNev = 'angol valogatott'
)) AND Cs.CsapatNev <> 'angol valogatott';
GO

CREATE OR ALTER FUNCTION GolokSzama(@CsapatNev varchar(255))
RETURNS INT AS
BEGIN
	SET NOCOUNT ON
	
	IF NOT EXISTS (
		SELECT 1
		FROM Csapatok CS
		WHERE CS.CsapatNev = @CsapatNev
	)
	BEGIN
		RAISERROR('Nem letezik csapat ilyen csapatnevvel!', 11, 1)
		RETURN -2
	END

	DECLARE @CsapatID INT;

	SELECT @CsapatID = CS.OrszagKod
	FROM Csapatok CS
	WHERE CS.CsapatNev = @CsapatNev;

	IF NOT EXISTS (
		SELECT 1
		FROM Meccsek M
		WHERE (M.Cs1OKod = @CsapatID OR M.Cs2OKod = @CsapatID)
	)
	BEGIN
		RETURN 0;
	END

	DECLARE @GOL1 INT;
	DECLARE @GOL2 INT;

	SELECT @GOL1 = SUM(ISNULL(M.Cs1Goljai, 0))
	FROM Meccsek M
	WHERE M.Cs1OKod = @CsapatID;

	SELECT @GOL2 = SUM(ISNULL(M.Cs2Goljai, 0))
	FROM Meccsek M
	WHERE M.Cs2OKod = @CsapatID;

	RETURN @GOL1 + @GOL2;
END
GO

DECLARE @GOL INT
EXEC @GOL = GolokSzama 'angol valogatott'
SELECT @GOL