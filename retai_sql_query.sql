CREATE TABLE RETAIL (
	DATE DATE,
	STORE ID VARCHAR(),
	PRODUCT ID VARCHAR(),
	CATEGORY VARCHAR(),
	REGION VARCHAR() INVENTORY LEVEL NUMERIC,
	UNITS SOLD NUMERIC,
	UNITS ORDERED NUMERIC,
	DEMAND FORECAST NUMERIC,
	PRICE NUMERIC,
	DISCOUNT NUMERIC,
	WEATHER CONDITION VARCHAR(),
	HOLIDAY / PROMOTION VARCHAR(),
	COMPETITOR PRICING NUMERIC,
	SEASONALITY VARCHAR()
)
--null value deleting
DELETE FROM RETAIL
WHERE
	"Units Sold" IS NULL
	OR "Inventory Level" IS NULL
	OR "Price" IS NULL
	OR "Category" IS NULL;

--blank cheack
SELECT
	COUNT(*)
FROM
	RETAIL
WHERE
	TRIM("Store ID") = ''
	OR TRIM("Product ID") = ''
	OR TRIM("Category") = ''
	OR TRIM("Region") = ''
	OR TRIM("Weather Condition") = ''
	OR TRIM("Holiday/Promotion") = ''
	OR TRIM("Seasonality") = '';

--formating table name and header
CREATE TABLE RETAIL_CLEAN AS
SELECT
	"Date" AS DATE,
	"Store ID" AS STORE_ID,
	"Product ID" AS PRODUCT_ID,
	"Category" AS CATEGORY,
	"Region" AS REGION,
	"Inventory Level" AS INVENTORY_LEVEL,
	"Units Sold" AS UNITS_SOLD,
	"Units Ordered" AS UNITS_ORDERED,
	"Demand Forecast" AS DEMAND_FORECAST,
	"Price" AS PRICE,
	"Discount" AS DISCOUNT,
	"Weather Condition" AS WEATHER_CONDITION,
	"Holiday/Promotion" AS HOLIDAY_PROMOTION,
	"Competitor Pricing" AS COMPETITOR_PRICING,
	"Seasonality" AS SEASONALITY
FROM
	RETAIL;

--Negative values check
SELECT
	*
FROM
	RETAIL_CLEAN
WHERE
	UNITS_SOLD < 0
	OR PRICE < 0
	OR INVENTORY_LEVEL < 0;

--over all checking o numeric value
SELECT
	*
FROM
	RETAIL_CLEAN
WHERE
	"inventory_level" !~ '^[0-9]+$'
	OR "units_sold" !~ '^[0-9]+$'
	OR "units_ordered" !~ '^[0-9]+$'
	OR "price" !~ '^[0-9]+$'
	OR "discount" !~ '^[0-9]+$';

--Standardize categorical values
SELECT DISTINCT
	REGION
FROM
	RETAIL_CLEAN;

--to fix it
UPDATE RETAIL_CLEAN
SET
	REGION = INITCAP(REGION);

--outlier detection
SELECT
	*
FROM
	RETAIL_CLEAN
WHERE
	PRICE > (
		SELECT
			AVG(PRICE) + 3 * STDDEV(PRICE)
		FROM
			RETAIL_CLEAN
	);

--duplicate check
SELECT
	DATE,
	STORE_ID,
	PRODUCT_ID,
	COUNT(*)
FROM
	RETAIL_CLEAN
GROUP BY
	DATE,
	STORE_ID,
	PRODUCT_ID
HAVING
	COUNT(*) > 1;

--to add coumn revenue
ALTER TABLE RETAIL_CLEAN
ADD COLUMN REVENUE NUMERIC;

--to update column
UPDATE RETAIL_CLEAN
SET
	REVENUE = "units_sold" * "price";

--verifying
SELECT
	"units_sold",
	"price",
	"revenue"
FROM
	RETAIL_CLEAN
LIMIT
	5;

--to find profit margin create coumn
ALTER TABLE RETAIL_CLEAN
ADD COLUMN APPROX_PROFIT NUMERIC;

--update
UPDATE RETAIL_CLEAN
SET
	APPROX_PROFIT = "price" - ("price" * "discount" / 100);

--create profit coumn
ALTER TABLE RETAIL_CLEAN
ADD COLUMN PROFIT NUMERIC;

--update
UPDATE RETAIL_CLEAN
SET
	PROFIT = "units_sold" * "approx_profit";

--for validation
SELECT
	"price",
	"discount",
	"approx_profit",
	"units_sold",
	"profit"
FROM
	RETAIL_CLEAN
LIMIT
	5;

--to check inventory status;create cloumn
ALTER TABLE RETAIL_CLEAN
ADD COLUMN INVENTORY_STATUS VARCHAR(30);

--to update
UPDATE RETAIL_CLEA
SET
	INVENTORY_STATUS = CASE
		WHEN "inventory_level" > "demand_forecast" THEN 'Overstock'
		WHEN "inventory_level" < "units_sold" THEN 'Stockout Risk'
		ELSE 'Healthy'
	END;

--to check result
SELECT
	INVENTORY_STATUS,
	COUNT(*)
FROM
	RETAIL_CLEAN
GROUP BY
	INVENTORY_STATUS;