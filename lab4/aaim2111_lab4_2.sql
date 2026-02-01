-- Nev: Arinton Akos
-- Sorszam: 2

use AdventureWorks2019;

/*
------------------------------------------------------

1. Feladat

------------------------------------------------------

Adjuk meg a Szemelyek eseten (Person) hány rendelést tettek fel.
(A személyek(Person) és vásárlók(Customer) között a
BusinessEntityID-PersonID PK-FK referencia áll fenn)
*/

SELECT P.FirstName, P.LastName, COUNT(SOH.CustomerID) as RendelésekSzáma
FROM Person.Person P
LEFT JOIN Sales.Customer C ON P.BusinessEntityID = C.PersonID
LEFT JOIN Sales.SalesOrderHeader SOH ON C.CustomerID = SOH.CustomerID
GROUP BY P.BusinessEntityID, P.FirstName, P.LastName;

/*
------------------------------------------------------

2. Feladat

------------------------------------------------------

Adjuk meg azon üzletkötőket, akiknek bónusza (lsd. Sales.SalesPerson.Bonus) 
nagyobb, mint az üzletkötők átlagbónusza a ’Canada’-ban
(lsd. Sales.SalesTerritory.Name oszlop)! 
*/

SELECT P.FirstName, P.LastName, SP.Bonus
FROM Person.Person P
JOIN HumanResources.Employee E ON E.BusinessEntityID = P.BusinessEntityID
JOIN Sales.SalesPerson SP ON SP.BusinessEntityID = P.BusinessEntityID
WHERE SP.Bonus > (
	SELECT AVG(SP.Bonus)
	FROM Sales.SalesPerson SP
	JOIN Sales.SalesTerritory ST ON SP.TerritoryID = ST.TerritoryID
	WHERE ST.Name = 'Canada'
);

/*
------------------------------------------------------

3. Feladat

------------------------------------------------------

Adjuk meg minden termék model esetén(Production.ProductModel tábla)  hogy az
adott alkategóriába tartozó termékek hány különböző helyen (raktárban)
találhatóak meg és milyen összmennyiségben (lsd. Production.ProductInventory
tábla), összmennyiség szerint növekvő sorrendben! 
*/

SELECT PM.Name , COUNT(DISTINCT PI.LocationID) AS RaktarakSzama, SUM(PI.Quantity) AS Osszemnnyiseg
FROM Production.ProductModel PM
JOIN Production.Product P ON P.ProductModelID = PM.ProductModelID
JOIN Production.ProductSubcategory PS ON PS.ProductSubcategoryID = P.ProductSubcategoryID
LEFT JOIN Production.ProductInventory PI ON PI.ProductID = P.ProductID
GROUP BY PM.ProductModelID, PM.Name, PS.ProductSubcategoryID
ORDER BY Osszemnnyiseg;

/*
------------------------------------------------------

4. Feladat

------------------------------------------------------

Adjuk meg azon termékeket, melyeket nem vélemenyeztek (Production.ProductReview nem táblában szerepelnek), 
és nincsenek raktáron(nem szerepelnek a Production.ProductInventory táblában)!
A termékek csak egyszer jelenjenek meg a felsorolásban!
*/

SELECT DISTINCT P.Name
FROM Production.Product P
WHERE P.ProductID NOT IN (
	SELECT ProductID
	FROM Production.ProductReview
) AND P.ProductID NOT IN (
	SELECT ProductID
	FROM Production.ProductInventory
)
ORDER BY P.Name;

-- Alternativan lekerdezes
SELECT DISTINCT P.Name
FROM Production.Product P
LEFT JOIN Production.ProductInventory PI ON P.ProductID = PI.ProductID
WHERE P.ProductID NOT IN (
	SELECT ProductID
	FROM Production.ProductReview
) AND PI.ProductID IS NULL
ORDER BY P.Name;



/*
------------------------------------------------------

5. Feladat

------------------------------------------------------

Adjuk meg azon személyeket, akik a  legnagyobb fizetéssel rendelkeznek 
(lsd. HumanResources.EmployeePayHistory. (Rate * PayFrequency) a 
legkésőbbi modositás szerint HumanResources.EmployeePayHistory.ModifiedDate)
és min 2x váltottak részleget (átmentek egyik részlegről a másikra)
(A join-nál szükség van a HumanResources.EmployeeDepartmentHistory, 
HumanResources.Employee és Person.BusinessEntity táblákra.) Ugyanazon a
részlegen többször is dolgozhatott ugyanaz a személy.
*/

DROP TABLE IF EXISTS #LastPaymentHistories;
DROP TABLE IF EXISTS #DeparmentChanges;

SELECT EPH.BusinessEntityID, MAX(EPH.ModifiedDate) AS ModifiedDate
INTO #LastPaymentHistories
FROM HumanResources.EmployeePayHistory EPH
GROUP BY EPH.BusinessEntityID;

SELECT BusinessEntityID, COUNT(*) AS ReszlegekSzama
INTO #DeparmentChanges
FROM HumanResources.EmployeeDepartmentHistory
GROUP BY BusinessEntityID
HAVING COUNT(*) > 1

DECLARE @MaxPayment AS REAL
SELECT @MaxPayment = MAX(EPH.PayFrequency * EPH.Rate)
FROM #LastPaymentHistories LMD
JOIN HumanResources.EmployeePayHistory EPH ON 
(
	EPH.BusinessEntityID = LMD.BusinessEntityID AND 
	EPH.ModifiedDate = LMD.ModifiedDate
);

SELECT P.FirstName, P.LastName, PDC.ReszlegekSzama
FROM Person.Person P
JOIN #DeparmentChanges PDC ON PDC.BusinessEntityID = P.BusinessEntityID
JOIN #LastPaymentHistories LMD ON P.BusinessEntityID = LMD.BusinessEntityID
JOIN HumanResources.EmployeePayHistory EPH 
	ON (EPH.BusinessEntityID = P.BusinessEntityID AND EPH.ModifiedDate = LMD.ModifiedDate)
WHERE EPH.PayFrequency * EPH.Rate = @MaxPayment;

DROP TABLE #DeparmentChanges;
DROP TABLE #LastPaymentHistories;

/*
------------------------------------------------------

6. Feladat

------------------------------------------------------

Adjuk meg azon alkalmazottakat, akik dolgoztak a ’Marketing’ és a ’Purchasing’
nevű részlegeken is! 
A lekérdezést adjuk meg kétféleképpen: i) halmazművelettel, majd ii) anélkül!
*/

-- Halmazmuvelet nelkul
SELECT P.BusinessEntityID, P.FirstName, P.LastName
FROM Person.Person P
WHERE P.BusinessEntityID IN (
	SELECT EDH.BusinessEntityID 
	FROM HumanResources.EmployeeDepartmentHistory EDH
	JOIN HumanResources.Department D ON EDH.DepartmentID = D.DepartmentID
	WHERE D.Name = 'Marketing'
) AND P.BusinessEntityID IN (
	SELECT EDH.BusinessEntityID
	FROM HumanResources.EmployeeDepartmentHistory EDH
	JOIN HumanResources.Department D ON EDH.DepartmentID = D.DepartmentID
	WHERE D.Name = 'Purchasing'
);

-- Halmazmuvelettel
SELECT P.BusinessEntityID, P.FirstName, P.LastName
FROM Person.Person P
JOIN HumanResources.EmployeeDepartmentHistory EDH ON P.BusinessEntityID = EDH.BusinessEntityID
JOIN HumanResources.Department D ON D.DepartmentID = EDH.DepartmentID
WHERE D.Name = 'Marketing'
INTERSECT
SELECT P.BusinessEntityID, P.FirstName, P.LastName
FROM Person.Person P
JOIN HumanResources.EmployeeDepartmentHistory EDH ON P.BusinessEntityID = EDH.BusinessEntityID
JOIN HumanResources.Department D ON D.DepartmentID = EDH.DepartmentID
WHERE D.Name = 'Purchasing';
