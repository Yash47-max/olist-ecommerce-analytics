
/* =============================================================================
   PROJECT   : Olist E-Commerce Analytics
   FILE      : olist_database_setup.sql
   DATABASE  : olist_analytics (MySQL)

   PURPOSE:
       Create the Olist database tables, import CSV files, inspect duplicate
       review IDs, and validate the imported data.

       The imported data is used for SQL analysis and the Power BI dashboard.

   HOW TO RUN:
       1. Run olist_00_initial_setup.sql first.
       2. Update the CSV folder path in Section 3 if required.
       3. Run this script from Section 1 to Section 5.

   IMPORTANT:
       TRUNCATE deletes all existing records from a table before importing.
       Run this script only when you intend to perform a full data reload.

       LOAD DATA LOCAL INFILE must be enabled on both server and client.
       In MySQL Workbench:
       Edit Connection > Advanced > Others
       Add: OPT_LOCAL_INFILE=1

   CONTENTS:
       1. Database Setup
       2. Create Tables
       3. Import CSV Data
       4. Review Duplicate Analysis
       5. Data Validation

   ============================================================================= */


/* =============================================================================
   1. DATABASE SETUP
   ============================================================================= */

CREATE DATABASE IF NOT EXISTS olist_analytics;

USE olist_analytics;

-- Confirm the active database.
SELECT DATABASE() AS active_database;

-- Confirm LOCAL INFILE is enabled on the server.
SHOW GLOBAL VARIABLES LIKE 'local_infile';


/* =============================================================================
   2. CREATE TABLES

   Eight tables follow the original Olist dataset, along with one review
   staging table. Original CSV column names are preserved, including
   the spelling "lenght" used in the source dataset.
   ============================================================================= */


-- 2.1 CUSTOMERS
-- One row per customer_id.

CREATE TABLE IF NOT EXISTS olist_customers (
    customer_id VARCHAR(50) PRIMARY KEY,
    customer_unique_id VARCHAR(50),
    customer_zip_code_prefix INT,
    customer_city VARCHAR(100),
    customer_state CHAR(2)
);


-- 2.2 ORDERS
-- One row per order.

CREATE TABLE IF NOT EXISTS olist_orders (
    order_id VARCHAR(50) PRIMARY KEY,
    customer_id VARCHAR(50),
    order_status VARCHAR(30),
    order_purchase_timestamp DATETIME,
    order_approved_at DATETIME,
    order_delivered_carrier_date DATETIME,
    order_delivered_customer_date DATETIME,
    order_estimated_delivery_date DATETIME
);


-- 2.3 ORDER ITEMS
-- One row per product within an order.

CREATE TABLE IF NOT EXISTS olist_order_items (
    order_id VARCHAR(50),
    order_item_id INT,
    product_id VARCHAR(50),
    seller_id VARCHAR(50),
    shipping_limit_date DATETIME,
    price DECIMAL(12,2),
    freight_value DECIMAL(12,2),
    PRIMARY KEY (order_id, order_item_id)
);


-- 2.4 PAYMENTS
-- An order can have multiple payment records.

CREATE TABLE IF NOT EXISTS olist_payments (
    order_id VARCHAR(50),
    payment_sequential INT,
    payment_type VARCHAR(30),
    payment_installments INT,
    payment_value DECIMAL(12,2),
    PRIMARY KEY (order_id, payment_sequential)
);


-- 2.5 PRODUCTS

CREATE TABLE IF NOT EXISTS olist_products (
    product_id VARCHAR(50) PRIMARY KEY,
    product_category_name VARCHAR(100),
    product_name_lenght INT,
    product_description_lenght INT,
    product_photos_qty INT,
    product_weight_g  INT,
    product_length_cm  INT,
    product_height_cm  INT,
    product_width_cm   INT
);


-- 2.6 SELLERS

CREATE TABLE IF NOT EXISTS olist_sellers (
    seller_id VARCHAR(50) PRIMARY KEY,
    seller_zip_code_prefix  INT,
    seller_city  VARCHAR(100),
    seller_state  CHAR(2)
);


-- 2.7 GEOLOCATION
-- No primary key because ZIP codes can appear multiple times.

CREATE TABLE IF NOT EXISTS olist_geolocation (
    geolocation_zip_code_prefix  INT,
    geolocation_lat DOUBLE,
    geolocation_lng  DOUBLE,
    geolocation_city  VARCHAR(100),
    geolocation_state  CHAR(2)
);


-- 2.8 CATEGORY TRANSLATION
-- Portuguese category names mapped to English names.

CREATE TABLE IF NOT EXISTS olist_category_translation (
    product_category_name VARCHAR(100) PRIMARY KEY,
    product_category_name_english VARCHAR(100)
);


-- 2.9 REVIEW STAGING
-- review_id is not a primary key because the original dataset
-- contains repeated review IDs.
-- This is the review table used by the Power BI dashboard.

CREATE TABLE IF NOT EXISTS review_staging (
    review_id VARCHAR(50),
    order_id VARCHAR(50),
    review_score INT,
    review_comment_title TEXT,
    review_comment_message TEXT,
    review_creation_date DATETIME,
    review_answer_timestamp DATETIME
);


-- Confirm that all required tables exist.

SHOW TABLES;


/* =============================================================================
   3. IMPORT CSV DATA

   Import process:
       1. TRUNCATE the existing table.
       2. LOAD DATA LOCAL INFILE to import the CSV.
       3. Skip the first row because it contains column headers.

   Empty date and numeric fields are converted to NULL where required.

   IMPORTANT:
       Update the folder path below if your CSV files are stored elsewhere.
   ============================================================================= */


-- 3.1 CUSTOMERS

TRUNCATE TABLE olist_customers;

LOAD DATA LOCAL INFILE
'E:/Pen drive/Data Analysis project/Olist_Analytics/olist_customers_dataset.csv'
INTO TABLE olist_customers
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(
    customer_id,
    customer_unique_id,
    customer_zip_code_prefix,
    customer_city,
    customer_state
);


-- 3.2 ORDERS
-- Empty delivery and approval dates are converted to NULL.

TRUNCATE TABLE olist_orders;

LOAD DATA LOCAL INFILE
'E:/Pen drive/Data Analysis project/Olist_Analytics/olist_orders_dataset.csv'
INTO TABLE olist_orders
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(
    order_id,
    customer_id,
    order_status,
    order_purchase_timestamp,
    @approved,
    @carrier,
    @delivered,
    order_estimated_delivery_date
)
SET
    order_approved_at = NULLIF(@approved, ''),
    order_delivered_carrier_date  = NULLIF(@carrier, ''),
    order_delivered_customer_date = NULLIF(@delivered, '');


-- 3.3 ORDER ITEMS

TRUNCATE TABLE olist_order_items;

LOAD DATA LOCAL INFILE
'E:/Pen drive/Data Analysis project/Olist_Analytics/olist_order_items_dataset.csv'
INTO TABLE olist_order_items
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(
    order_id,
    order_item_id,
    product_id,
    seller_id,
    shipping_limit_date,
    price,
    freight_value
);


-- 3.4 PAYMENTS

TRUNCATE TABLE olist_payments;

LOAD DATA LOCAL INFILE
'E:/Pen drive/Data Analysis project/Olist_Analytics/olist_order_payments_dataset.csv'
INTO TABLE olist_payments
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(
    order_id,
    payment_sequential,
    payment_type,
    payment_installments,
    payment_value
);


-- 3.5 PRODUCTS
-- Empty numeric fields are converted to NULL.

TRUNCATE TABLE olist_products;

LOAD DATA LOCAL INFILE
'E:/Pen drive/Data Analysis project/Olist_Analytics/olist_products_dataset.csv'
INTO TABLE olist_products
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(
    product_id,
    product_category_name,
    @name_len,
    @desc_len,
    @photos,
    @weight,
    @length,
    @height,
    @width
)
SET
    product_name_lenght = NULLIF(@name_len, ''),
    product_description_lenght = NULLIF(@desc_len, ''),
    product_photos_qty = NULLIF(@photos, ''),
    product_weight_g  = NULLIF(@weight, ''),
    product_length_cm  = NULLIF(@length, ''),
    product_height_cm = NULLIF(@height, ''),
    product_width_cm = NULLIF(@width, '');


-- 3.6 SELLERS

TRUNCATE TABLE olist_sellers;

LOAD DATA LOCAL INFILE
'E:/Pen drive/Data Analysis project/Olist_Analytics/olist_sellers_dataset.csv'
INTO TABLE olist_sellers
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(
    seller_id,
    seller_zip_code_prefix,
    seller_city,
    seller_state
);


-- 3.7 GEOLOCATION
-- This file contains approximately one million rows.

TRUNCATE TABLE olist_geolocation;

LOAD DATA LOCAL INFILE
'E:/Pen drive/Data Analysis project/Olist_Analytics/olist_geolocation_dataset.csv'
INTO TABLE olist_geolocation
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(
    geolocation_zip_code_prefix,
    geolocation_lat,
    geolocation_lng,
    geolocation_city,
    geolocation_state
);


-- 3.8 CATEGORY TRANSLATION

TRUNCATE TABLE olist_category_translation;

LOAD DATA LOCAL INFILE
'E:/Pen drive/Data Analysis project/Olist_Analytics/product_category_name_translation.csv'
INTO TABLE olist_category_translation
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(
    product_category_name,
    product_category_name_english
);


-- 3.9 REVIEWS
-- Empty comments and invalid zero dates are converted to NULL.

TRUNCATE TABLE review_staging;

LOAD DATA LOCAL INFILE
'E:/Pen drive/Data Analysis project/Olist_Analytics/olist_order_reviews_dataset.csv'
INTO TABLE review_staging
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(
    review_id,
    order_id,
    review_score,
    @comment_title,
    @comment_message,
    @creation_date,
    @answer_date
)
SET
    review_comment_title = NULLIF(@comment_title, ''),
    review_comment_message  = NULLIF(@comment_message, ''),
    review_creation_date = NULLIF(NULLIF(@creation_date, '0000-00-00 00:00:00'), ''),
    review_answer_timestamp = NULLIF(NULLIF(@answer_date, '0000-00-00 00:00:00'), '');


/* =============================================================================
   4. REVIEW DUPLICATE ANALYSIS

   The original reviews dataset contains repeated review_id values.
   We preserve all review records in review_staging instead of deleting
   repeated IDs or creating an unnecessary second review table.

   A repeated review_id does not automatically mean the row is an
   accidental duplicate. It can represent multiple review records.
   ============================================================================= */


-- 4.1 Total records, unique review IDs, and extra repeated-ID records.

SELECT
    COUNT(*) AS total_rows,
    COUNT(DISTINCT review_id) AS unique_review_ids,
    COUNT(*) - COUNT(DISTINCT review_id) AS extra_duplicate_rows
FROM review_staging;


-- 4.2 Preview review IDs that occur more than once.

SELECT
    review_id,
    COUNT(*) AS occurrences
FROM review_staging
GROUP BY review_id
HAVING COUNT(*) > 1
ORDER BY occurrences DESC
LIMIT 10;


-- 4.3 Inspect repeated review IDs with their associated orders.

SELECT
    review_id,
    order_id,
    review_score
FROM review_staging
WHERE review_id IN (
    SELECT review_id
    FROM review_staging
    GROUP BY review_id
    HAVING COUNT(*) > 1
)
ORDER BY review_id
LIMIT 20;


/* =============================================================================
   5. DATA VALIDATION

   Expected row counts are based on the standard Olist Kaggle dataset.
   Review staging contains 99,223 rows in the current project import.

   If counts differ, check the relevant CSV import before continuing.
   ============================================================================= */


-- 5.1 Verify row counts of all imported tables.

SELECT 'olist_customers' AS table_name, COUNT(*) AS total_rows
FROM olist_customers

UNION ALL

SELECT 'olist_orders', COUNT(*)
FROM olist_orders

UNION ALL

SELECT 'olist_order_items', COUNT(*)
FROM olist_order_items

UNION ALL

SELECT 'olist_payments', COUNT(*)
FROM olist_payments

UNION ALL

SELECT 'review_staging', COUNT(*)
FROM review_staging

UNION ALL

SELECT 'olist_products', COUNT(*)
FROM olist_products

UNION ALL

SELECT 'olist_sellers', COUNT(*)
FROM olist_sellers

UNION ALL

SELECT 'olist_geolocation', COUNT(*)
FROM olist_geolocation

UNION ALL

SELECT 'olist_category_translation', COUNT(*)
FROM olist_category_translation;


-- Expected counts:
-- Customers:              99,441
-- Orders:                 99,441
-- Order Items:           112,650
-- Payments:              103,886
-- Reviews (staging):      99,223
-- Products:               32,951
-- Sellers:                 3,095
-- Geolocation:         1,000,163
-- Category Translation:      71


-- 5.2 Review summary.

SELECT
    COUNT(*) AS total_reviews,
    COUNT(DISTINCT review_id) AS unique_review_ids,
    ROUND(AVG(review_score), 2) AS average_rating
FROM review_staging;


-- 5.3 Check missing review IDs.
-- Expected result: 0.

SELECT COUNT(*) AS missing_review_ids
FROM review_staging
WHERE review_id IS NULL
   OR review_id = '';


-- 5.4 Relationship check: orders without matching customers.
-- Expected result: 0.

SELECT COUNT(*) AS orders_without_customer
FROM olist_orders o
LEFT JOIN olist_customers c
    ON o.customer_id = c.customer_id
WHERE c.customer_id IS NULL;


-- 5.5 Relationship check: order items without matching orders.
-- Expected result: 0.

SELECT COUNT(*) AS items_without_order
FROM olist_order_items i
LEFT JOIN olist_orders o
    ON i.order_id = o.order_id
WHERE o.order_id IS NULL;


-- 5.6 Relationship check: order items without matching sellers.
-- Expected result: 0.

SELECT COUNT(*) AS items_without_seller
FROM olist_order_items i
LEFT JOIN olist_sellers s
    ON i.seller_id = s.seller_id
WHERE s.seller_id IS NULL;


-- 5.7 Order status distribution.

SELECT
    order_status,
    COUNT(*) AS total_orders
FROM olist_orders
GROUP BY order_status
ORDER BY total_orders DESC;


-- 5.8 Preview records from the main tables.

SELECT * FROM olist_customers LIMIT 10;

SELECT * FROM olist_orders LIMIT 10;

SELECT * FROM olist_category_translation LIMIT 10;


/* =============================================================================
   END OF DATABASE SETUP AND IMPORT SCRIPT

   Main review table for this project: review_staging

   Database: olist_analytics
   ============================================================================= */
