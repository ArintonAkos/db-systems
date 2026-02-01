use AdventureWorks2019;

-- Kérdezzük le a Person.CountryRegion tábla tartalmát, 
-- és a név alapján fordított ABC sorrendben jelenítsük meg!

-- Kiírandó oszlopok: CountryRegionCode, Name
SELECT CountryRegionCode, Name
FROM Person.CountryRegion
ORDER BY Name DESC;

-- Jelenítsük meg a Sales.CurrencyRate táblából azokat a sorokat, 
-- melyekben a váltott valuta (ToCurrencyCode oszlop) második betűje ‘R’
-- és az átlagos arány (AverageRate oszlop) értéke nagyobb, mint 2!

-- Kiírandó oszlopok: CurrencyRateDate, FromCurrencyCode, ToCurrencyCode, AverageRate
SELECT CurrencyRateDate, FromCurrencyCode, ToCurrencyCode, AverageRate
FROM Sales.CurrencyRate
WHERE ToCurrencyCode LIKE '_R%' AND AverageRate > 2;

-- Jelenítsük meg a termékeket, melyekből legalább 300 darab van raktáron
-- (Production.ProductInventory Quantity oszlopa), melyeket az idén nem 
-- módosítottak (Production.Product tábla ModifiedDate oszlopa szerint)!

-- Kiírandó oszlopok: Production.Product.Name, Production.ProductInventory.Quantity
SELECT * FROM Production.ProductInventory;

SELECT P.Name, PI.Quantity
FROM Production.ProductInventory PI
JOIN Production.Product P on PI.ProductID = P.ProductID
WHERE YEAR(P.ModifiedDate) <> YEAR(GETDATE()) AND PI.Quantity >= 300;

-- Adjuk meg a legkisebb fizetést (HumanResources.EmployeePayHistory tábla
-- Rate oszlopa alapján)!

-- Kiírandó oszlopok: MinPayFromHistory
SELECT MIN(Rate) AS MinPayFromHistory
FROM HumanResources.EmployeePayHistory;

-- Adjuk meg azokat a személyeket (Person.Person tábla) akiknek az email 
-- címében nem szerepel a ‘0’ karakter (Person.EmailAddress tábla EmailAddress
-- oszlopa alapján), és a jelszavukat 2010 után módosították (Person.Password
-- tábla ModifiedDate oszlop alapján), a személyeket a kereszt, közép és vezetéknevük
-- (FirstName, MiddleName és LastName oszlop) alapján növekvő sorrendbe rendezve!
-- (A személyek ID-ját a BusinessEntityID mezőben tárolja az adatbázis.)

-- Kiírandó oszlopok: Person.Person.FirstName, Person.Person.MiddleName,
-- Person.Person.LastName, Person.EmailAddress.EmailAddress
SELECT DISTINCT P.FirstName, P.MiddleName, P.LastName, PE.EmailAddress
FROM Person.Person P
JOIN Person.EmailAddress PE on P.BusinessEntityID = PE.BusinessEntityID
JOIN Person.Password PP on PP.BusinessEntityID = P.BusinessEntityID
WHERE PE.EmailAddress NOT LIKE '%0%' AND YEAR(PP.ModifiedDate) > 2010
ORDER BY FirstName, MiddleName, LastName;

-- Adjuk meg azon személyeket, akik rendelkeznek 'SuperiorCard' vagy 'Distinguish'
-- típusú kredit kártyával, de nem rendelkeznek 'Vista' kártyával (a Sales.CreditCard
-- CardType oszlopa alapján)! (A lekérdezéshez szükségünk van a Sales.PersonCreditCard
-- táblára is.) 

-- Kiírandó oszlopok: Person.Person.FirstName, Person.Person.LastName
SELECT P.FirstName, P.LastName FROM Person.Person P
JOIN Sales.PersonCreditCard PCC on PCC.BusinessEntityID = P.BusinessEntityID
JOIN Sales.CreditCard CC on PCC.CreditCardID = CC.CreditCardID
WHERE NOT EXISTS (
	SELECT 1
	FROM Sales.CreditCard SCC
	WHERE SCC.CreditCardID = CC.CreditCardID AND SCC.CardType = 'Vista'
) AND (CC.CardType = 'SuperiorCard' OR CC.CardType = 'Distinguish')
GROUP BY P.FirstName, P.LastName;