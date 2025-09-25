SELECT *
FROM SQL_PROJECTS..NashvilleHousing


-- Standarize date Format

/*
	2013-04-09 00:00:00.000 > 2013-04-09
*/
SELECT SaleDate, CONVERT(Date, SaleDate) AS StandarizeDate
FROM SQL_PROJECTS..NashvilleHousing

/* This is failed to UPDATE the SaleDate */
UPDATE SQL_PROJECTS..NashvilleHousing
SET SaleDate = CONVERT(Date, SaleDate)

/* ALTER Table first, a new column with Date type */
ALTER TABLE SQL_PROJECTS..NashvilleHousing
ADD SaleDateFormatted Date

/* Update new column with existing column values */
UPDATE SQL_PROJECTS..NashvilleHousing
SET SaleDateFormatted = CONVERT(Date, SaleDate)


-- Populate Property Address data
/*
	025 07 0 031.00	  NULL   025 07 0 031.00   410  ROSEHILL CT, GOODLETTSVILLE
	026 01 0 069.00	  NULL   026 01 0 069.00   141  TWO MILE PIKE, GOODLETTSVILLE
	026 05 0 017.00	  NULL   026 05 0 017.00   208  EAST AVE, GOODLETTSVILLE

	There's a property where its has two column with same ParcelID but different UniqueID
	and of them the PropertyAddrress can be NULL
	So, we use the column with exist PropertyAddress to be input/copying in NULL column
	As long as it has the same ParcelID with different UniqueID

	026 05 0 017.00	  EAST AVE, GOODLETTSVILLE   026 05 0 017.00   208  EAST AVE, GOODLETTSVILLE
*/
SELECT aN.ParcelID, aN.PropertyAddress, bN.ParcelID, bN.PropertyAddress,
	ISNULL(aN.PropertyAddress, bN.PropertyAddress)
FROM SQL_PROJECTS..NashvilleHousing aN
JOIN SQL_PROJECTS..NashvilleHousing bN
	ON aN.ParcelID = bN.ParcelID
	AND aN.[UniqueID ] <> bN.[UniqueID ]
WHERE aN.PropertyAddress is NULL

/* Update the NULL PropertyAddress Column */

UPDATE aN
SET PropertyAddress = ISNULL(aN.PropertyAddress, bN.PropertyAddress)
FROM SQL_PROJECTS..NashvilleHousing aN
JOIN SQL_PROJECTS..NashvilleHousing bN
	ON aN.ParcelID = bN.ParcelID
	AND aN.[UniqueID ] <> bN.[UniqueID ]
WHERE aN.PropertyAddress is NULL

/* SELECT TO SEE IF ITS UPDATE */
SELECT aN.ParcelID, aN.PropertyAddress, bN.ParcelID, bN.PropertyAddress
FROM SQL_PROJECTS..NashvilleHousing aN
JOIN SQL_PROJECTS..NashvilleHousing bN
	ON aN.ParcelID = bN.ParcelID
	AND aN.[UniqueID ] <> bN.[UniqueID ]


-- Breaking out PropertyAddress into individual columns (Address, City)

/*
	1808  FOX CHASE  DR, GOODLETTSVILLE
	1917  GRACELAND  DR, GOODLETTSVILLE

	If you see, almost every PropertyAddress has Street and City seperated by (,)
	We need to slice it into two column
*/
SELECT PropertyAddress
FROM SQL_PROJECTS..NashvilleHousing

-- Get Street: 1808  FOX CHASE  DR
/* 
	USE CHARINDEX to find specific characters 
	In this case, comma (,) work as delimiter 
	and -1 at the end to excluded (,)
*/
SELECT SUBSTRING(PropertyAddress, 1, CHARINDEX(',', PropertyAddress) -1) AS StreetAddress
FROM SQL_PROJECTS..NashvilleHousing

-- Get City: GOODLETTSVILLE
SELECT SUBSTRING(PropertyAddress, CHARINDEX(',', PropertyAddress) + 2, LEN(PropertyAddress)) AS CityAddress
FROM SQL_PROJECTS..NashvilleHousing

/* ALTER Table first, a new tcolumn for Property Street Address */
ALTER TABLE SQL_PROJECTS..NashvilleHousing
ADD PropertyStreetAddress Nvarchar(255)

UPDATE SQL_PROJECTS..NashvilleHousing
SET PropertyStreetAddress = SUBSTRING(PropertyAddress, 1, CHARINDEX(',', PropertyAddress) -1)

/* ALTER Table first, a new column for Property City Address */
ALTER TABLE SQL_PROJECTS..NashvilleHousing
ADD PropertyCityAddress Nvarchar(255)

UPDATE SQL_PROJECTS..NashvilleHousing
SET PropertyCityAddress = SUBSTRING(PropertyAddress, CHARINDEX(',', PropertyAddress) + 2, LEN(PropertyAddress))

SELECT *
FROM SQL_PROJECTS..NashvilleHousing



-- Breaking out OwnerAddress into individual columns (Address, City, State)

SELECT OwnerAddress
FROM SQL_PROJECTS..NashvilleHousing

/*
	1808  FOX CHASE DR, GOODLETTSVILLE, TN
	1917  GRACELAND DR, GOODLETTSVILLE, TN

	Right now, we use PARSENAME
	PARSENAME will immediately Get all that seperate by delimeter (,)
	It start from get at the very end of characters
	So we start selecting backwards
*/
SELECT
PARSENAME(REPLACE(OwnerAddress, ',', '.'), 3) AS OwnerStreetAddress,
PARSENAME(REPLACE(OwnerAddress, ',', '.'), 2) AS OwnerCityAddress,
PARSENAME(REPLACE(OwnerAddress, ',', '.'), 1) AS OwnerState
FROM SQL_PROJECTS..NashvilleHousing

/* ALTER Table first, a new column for Owner Street Address */
ALTER TABLE SQL_PROJECTS..NashvilleHousing
ADD OwnerStreetAddress Nvarchar(255)

UPDATE SQL_PROJECTS..NashvilleHousing
SET OwnerStreetAddress = PARSENAME(REPLACE(OwnerAddress, ',', '.'), 3)

/* ALTER Table first, a new column for Owner City Address */
ALTER TABLE SQL_PROJECTS..NashvilleHousing
ADD OwnerCityAddress Nvarchar(255)

UPDATE SQL_PROJECTS..NashvilleHousing
SET OwnerCityAddress = PARSENAME(REPLACE(OwnerAddress, ',', '.'), 2)

/* ALTER Table first, a new column for Owner State Address */
ALTER TABLE SQL_PROJECTS..NashvilleHousing
ADD OwnerState Nvarchar(255)

UPDATE SQL_PROJECTS..NashvilleHousing
SET OwnerState = PARSENAME(REPLACE(OwnerAddress, ',', '.'), 1)

SELECT *
FROM SQL_PROJECTS..NashvilleHousing



-- Change Y and N to 'Yes' and 'No' in SoldAsVacant column
SELECT DISTINCT(SoldAsVacant), COUNT(SoldAsVacant)
FROM SQL_PROJECTS..NashvilleHousing
GROUP BY SoldAsVacant

/*
	Use CASE to handle each condition
*/
SELECT SoldAsVacant,
	CASE WHEN SoldAsVacant = 'Y' THEN 'Yes'
		 WHEN SoldAsVacant = 'N' THEN 'No'
		 ELSE SoldAsVacant
	END
FROM SQL_PROJECTS..NashvilleHousing

/* Update the SoldAsVacant with our CASE */
UPDATE SQL_PROJECTS..NashvilleHousing
SET SoldAsVacant = 
	CASE WHEN SoldAsVacant = 'Y' THEN 'Yes'
		 WHEN SoldAsVacant = 'N' THEN 'No'
		 ELSE SoldAsVacant
	END

SELECT DISTINCT(SoldAsVacant), COUNT(SoldAsVacant)
FROM SQL_PROJECTS..NashvilleHousing
GROUP BY SoldAsVacant


-- Remove Duplicates

/*
	In this case, if we want to know duplicates,
	From the ParcelID, PropertyAddress, SaleDate, SalePrice, LegalReference
	They need to be all the same, to us define it as duplicate

	ROW_NUMBER() here will give a number of row that the value select column had
	or we can say to find duplicate

	We use CTE to do operation with row_num
*/
WITH RowNumCTE AS (
SELECT *,
	ROW_NUMBER() OVER(
	PARTITION BY ParcelID,
				 PropertyAddress,
				 SaleDate,
				 SalePrice,
				 LegalReference
				 ORDER BY
					UniqueID
					) row_num
FROM SQL_PROJECTS..NashvilleHousing
--ORDER BY ParcelID
)
DELETE
FROM RowNumCTE
WHERE row_num > 1



-- Delete unused columns

SELECT *
FROM SQL_PROJECTS..NashvilleHousing

ALTER TABLE SQL_PROJECTS..NashvilleHousing
DROP COLUMN OwnerAddress, PropertyAddress, TaxDistrict, SaleDate