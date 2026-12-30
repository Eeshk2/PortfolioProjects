/*

Cleaning Data in SQL Queries

*/

SET SQL_SAFE_UPDATES = 0;

Select * 
From PortfolioProject.NashvilleHousing

-- ----------------------------------------------------------------------------------------------------------------------

-- Standardize Date Format

Select saleDateConverted, STR_TO_DATE(SaleDate, '%M %e, %Y')
From PortfolioProject.NashvilleHousing

Update NashvilleHousing
SET SaleDate = STR_TO_DATE(SaleDate, '%M %e, %Y')

ALTER TABLE NashvilleHousing 
Add SaleDateConverted DATE; 

Update NashvilleHousing
SET SaleDateConverted = SaleDate;

-- ------------------------------------------------------------------------------------------------------------------------

-- Populate Property Address data

UPDATE NashvilleHousing
SET PropertyAddress = NULL
WHERE TRIM(PropertyAddress) = '';

SELECT *
FROM PortfolioProject.NashvilleHousing
-- WHERE PropertyAddress IS NULL;
order by ParcelID;


SELECT a.ParcelID, a.PropertyAddress, b.ParcelID, b.PropertyAddress, IFNULL(a.PropertyAddress, b.PropertyAddress)
FROM PortfolioProject.NashvilleHousing a
JOIN PortfolioProject.NashvilleHousing b 
	on (a.ParcelID = b.ParcelID
    AND a.UniqueID <> b.UniqueID)
Where a.PropertyAddress IS NULL;


Update PortfolioProject.NashvilleHousing a
JOIN PortfolioProject.NashvilleHousing b 
	on (a.ParcelID = b.ParcelID
    AND a.UniqueID <> b.UniqueID)
SET a.PropertyAddress = IFNULL(a.PropertyAddress, b.PropertyAddress)
Where a.PropertyAddress IS NULL;


-- ------------------------------------------------------------------------------------------------------------------------

-- Breaking out Address into Individual Columns (Address, City, State)


SELECT PropertyAddress
FROM PortfolioProject.NashvilleHousing
-- WHERE PropertyAddress IS NULL;
-- order by ParcelID;

SELECT 
SUBSTRING(PropertyAddress, 1, LOCATE(',', PropertyAddress) -1) as Address 
, SUBSTRING(PropertyAddress, LOCATE(',', PropertyAddress) + 1, LENGTH(PropertyAddress)) as Address

From PortfolioProject.NashvilleHousing

ALTER TABLE NashvilleHousing 
Add PropertySplitAddress VARCHAR(255); 

Update NashvilleHousing
SET PropertySplitAddress = SUBSTRING(PropertyAddress, 1, LOCATE(',', PropertyAddress) -1) 

ALTER TABLE NashvilleHousing 
Add PropertySplitCity VARCHAR(255); 

Update NashvilleHousing
SET PropertySplitCity = SUBSTRING(PropertyAddress, LOCATE(',', PropertyAddress) + 1, LENGTH(PropertyAddress)) 

Select * 
From PortfolioProject.NashvilleHousing


-- Ownder Address ---
Select OwnerAddress
From PortfolioProject.NashvilleHousing


Select 
SUBSTRING_INDEX(OwnerAddress, ',', 1), 
SUBSTRING_INDEX(SUBSTRING_INDEX(OwnerAddress, ',', 2), ',', -1), 
SUBSTRING_INDEX(OwnerAddress, ',', -1)
From PortfolioProject.NashvilleHousing


ALTER TABLE NashvilleHousing 
Add OwnerSplitAddress VARCHAR(255); 

Update NashvilleHousing
SET OwnerSplitAddress = SUBSTRING_INDEX(OwnerAddress, ',', 1)  

ALTER TABLE NashvilleHousing 
Add OwnerSplitCity VARCHAR(255); 

Update NashvilleHousing
SET OwnerSplitCity = SUBSTRING_INDEX(SUBSTRING_INDEX(OwnerAddress, ',', 2), ',', -1) 

ALTER TABLE NashvilleHousing 
Add OwnerSplitState VARCHAR(255); 

Update NashvilleHousing
SET OwnerSplitState = SUBSTRING_INDEX(OwnerAddress, ',', -1)


-- ------------------------------------------------------------------------------------------------------------------------


-- Change Y and N to Yes and No in "Sold as Vacant" field

Select Distinct(SoldAsVacant), Count(SoldAsVacant)
From PortfolioProject.NashvilleHousing
Group by SoldAsVacant
order by 2


Select SoldAsVacant 
, CASE 
	WHEN SoldAsVacant = 'Y' THEN 'Yes'
    WHEN SoldAsVacant = 'N' THEN 'No'
    ELSE SoldAsVacant 
    END
From PortfolioProject.NashvilleHousing


Update NashvilleHousing
SET SoldAsVacant = CASE 
	WHEN SoldAsVacant = 'Y' THEN 'Yes'
    WHEN SoldAsVacant = 'N' THEN 'No'
    ELSE SoldAsVacant 
    END


-- ---------------------------------------------------------------------------------------------------------------------------------------------------------

-- Remove Duplicates

-- Finding Duplicate Rows
WITH RowNumCTE AS (
Select *, 
	ROW_NUMBER() OVER(
    PARTITION BY ParcelID, 
				 PropertyAddress, 
                 SalePrice, 
                 SaleDate, 
                 LegalReference
                 ORDER BY 
					UniqueID 
                    ) row_num
    
From PortfolioProject.NashvilleHousing
-- order by ParcelID
) 
Select * 
From RowNumCTE
Where row_num > 1
Order by PropertyAddress


-- Deleting the Duplicate Rows
DELETE t 
From PortfolioProject.NashvilleHousing t
JOIN ( 
	  Select UniqueID, 
	ROW_NUMBER() OVER(
    PARTITION BY ParcelID, 
				 PropertyAddress, 
                 SalePrice, 
                 SaleDate, 
                 LegalReference
			 ORDER BY 
					UniqueID 
				 ) row_num
    From PortfolioProject.NashvilleHousing
) d ON t.UniqueID = d.UniqueID
WHERE d.row_num > 1;




-- -------------------------------------------------------------------------------------------------------

-- Delete Unused Columns


Select *
From PortfolioProject.NashvilleHousing;

ALTER TABLE PortfolioProject.NashvilleHousing
DROP COLUMN OwnerAddress, 
DROP COLUMN TaxDistrict, 
DROP COLUMN PropertyAddress 

ALTER TABLE PortfolioProject.NashvilleHousing
DROP COLUMN SalesDateConverted, 
DROP COLUMN SaleDate

