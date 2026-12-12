use olist_analytics;

/* =====================================================
- Task 01: Which order statuses exist, and how many orders are in each?
Business purpose: Before analysing sales and delivery, we need to 
 understand the order lifecycle. Some orders are delivered, cancelled,
            unavailable, or still processing.
    ===================================================== */
select
	order_status,
    count(*) as Total_orders
From olist_orders
group by order_status
order by total_orders desc;

/* =====================================================
- Task 02: What is the monthly order trend?
     An e-commerce company needs to understand which months 
  receive more orders. This helps with sales planning, marketing 
			campaigns and resource allocation.
=====================================================================*/
select 
	date_format(order_purchase_timestamp, '%Y-%m') as order_month,
    count(order_id) as total_orders
from olist_orders
group by order_month
order by order_month;

/*=================================================================
- Task 03: Which product categories generate the highest revenue?
	Business purpose: A company needs to identify its strongest 
 product categories to make better inventory and marketing decisions.
========================================================================*/
select
	ct.product_category_name_english As category,
    round(sum(oi.price),2) as total_revenue,
    count(*) as total_items
from olist_order_items oi
Join olist_products p
	On oi.product_id = p.product_id
Left join olist_category_translation ct
	on p.product_category_name = ct.product_category_name
join olist_orders o
	on oi.order_id = o.order_id 
Where o.order_status = 'delivered'
group by ct.product_category_name_english
order by total_revenue Desc
limit 10;

/*==============================================================
- Task 04: Which payment methods do customers prefer?
    Business purpose: Understanding payment preferences helps an
 e-commerce company improve its checkout experience and payment options.
 =========================================================================*/
select 
payment_type,
count(distinct order_id) as total_orders,
Round(Sum(payment_value),2) as total_payment,
Round(Avg(payment_value),2) as average_payment
From olist_payments
Group by payment_type
order by total_payment desc;

/*======================================================================
- Task 05: What is the customer satisfaction level?
Business question: What ratings are customers giving to the platform? 
=======================================================================*/
Select
	review_score,
    Count(*) as total_reviews,
    round(Count(*) * 100.0 / (Select Count(*) From review_staging),2) as percentage
from review_staging
group by review_score
Order by review_score desc;

/*==============================================================================
- Task 06: Which states generate the most orders?
Business question: Which geographical regions have the highest customer demand?
================================================================================*/
Select
	c.customer_state,
    count(o.order_id) as total_orders
from olist_orders o 
join olist_customers c
    on o.customer_id = c.customer_id
group by c.customer_state
order by total_orders desc
limit 10;

/*=====================================================================
- Task 07: Who are the top 10 sellers by revenue?
Business question: Which sellers contribute the most product revenue?
========================================================================*/   
select 
	oi.seller_id,
    count(distinct oi.order_id) as total_orders,
    Round(sum(oi.price),2) as total_revenue
from olist_order_items oi
join olist_orders o 
	On oi.order_id = o.order_id
where o.order_status = 'delivered'
group by oi.seller_id
order by total_revenue desc
limit 10;

/*==========================================================================
- Task 08: What is the average delivery time?
Business question: How many days does the company generally take to deliver an order?
================================================================================*/
Select
	Round(Avg(Datediff(order_delivered_customer_date,order_purchase_timestamp)),2) as avg_delivery_days,
    Min(datediff(order_delivered_customer_date,order_purchase_timestamp)) as fastest_delivery_days,
    Max(datediff(order_delivered_customer_date,order_purchase_timestamp)) as slowest_delivery_days
From olist_orders
Where order_status = 'delivered'
And order_delivered_customer_date is not null;

/*=======================================================================
- Task 09: Which states have the highest average delivery time?
Business question: Which customer locations experience slower deliveries?
===========================================================================*/
Select
	c.customer_state,
    count(o.order_id) as total_orders,
    round(avg(datediff(o.order_delivered_customer_date,o.order_purchase_timestamp)),2) as avg_delivery_days
From olist_orders o
join olist_customers c
	on o.customer_id = c.customer_id
Where o.order_status = 'delivered'
and o.order_delivered_customer_date is not null
Group by c.customer_state
Having count(o.order_id) >= 100
Order by avg_delivery_days desc
limit 10;

/*=========================================================
- Task 10: Does late delivery affect customer ratings?
Business question: Do customers give lower ratings when their orders arrive late?
===============================================================================*/
Select
	Case
		When o.order_delivered_customer_date > o.order_estimated_delivery_date
			Then 'Late Delivery'
		Else 'On Time or Early'
	End as delivery_status,
    Count(r.review_id) as total_reviews,
    round(Avg(r.review_score), 2) as average_rating
From olist_orders o 
Join review_staging r 
	on o.order_id = r.order_id
where o.order_status = 'delivered'
And o.order_delivered_customer_date is not null
And o.order_estimated_delivery_date is not null
Group by delivery_status;

/*=================================================================
- Task 11: How many repeat customers does the platform have?
Business question: How many customers have placed more than one order?
=====================================================================*/
SELECT
    COUNT(*) AS repeat_customers -- Count actual repeat customers
FROM (
    SELECT
        c.customer_unique_id, -- Actual unique customer identifier
        COUNT(o.order_id) AS total_orders -- Count their orders
    FROM olist_orders o
    JOIN olist_customers c
        ON o.customer_id = c.customer_id -- Connect customer records
    GROUP BY c.customer_unique_id -- Group actual customers
    HAVING COUNT(o.order_id) > 1 -- Keep repeat customers
) AS repeat_customer_data;

/*===================================================
- Task 12: What is the average order value (AOV)?
Business question: How much does a customer spend on average per delivered order?
=====================================================================================*/
Use olist_analytics;
SELECT
    ROUND(SUM(oi.price) / COUNT(DISTINCT oi.order_id), 2) AS average_order_value, -- Product revenue per order
    ROUND(SUM(oi.price), 2) AS total_revenue, -- Total product revenue
    COUNT(DISTINCT oi.order_id) AS total_orders -- Unique delivered orders
FROM olist_order_items oi
JOIN olist_orders o
    ON oi.order_id = o.order_id -- Connect items to orders
WHERE o.order_status = 'delivered';

/*=========================================================
- Task 13: Which months have the highest sales revenue?
Business question: During which months does the platform generate the most product revenue?
=================================================================================================*/
Select 
	date_format(o.order_purchase_timestamp,'%Y-%m') as sales_month,
    Round(Sum(oi.price),2) as monthly_revenue,
    Count(Distinct o.order_id) as total_orders
From olist_orders o 
Join olist_order_items oi
	on o.order_id = oi.order_id
where o.order_status = 'delivered'
Group by sales_month
Order by monthly_revenue DESC;

/*=============================================================================
- Task 14: Which product categories have the highest average selling price?
Business question: Which categories sell at higher prices on average?
=============================================================================*/
Select 
	ct.product_category_name_english as category,
	Round(avg(oi.price), 2) as average_price,
    Count(*) as items_sold
From olist_order_items oi
Join olist_products p 
	on oi.product_id = p.product_id
Left join olist_category_translation ct
	on p.product_category_name = ct.product_category_name
Join olist_orders o 
	On oi.order_id = o.order_id
Where o.order_status = 'delivered'
Group by category
having count(*) >= 100
order by average_price desc
limit 10;

/*=================================================================
- Task 15: Which sellers have the highest average review scores?
Business question: Which sellers are associated with better customer satisfaction?
========================================================================================*/
Select 
	oi.seller_id,
    Count(r.review_id) as total_reviews,
    Round(avg(r.review_score),2) as average_rating
From olist_order_items oi
Join review_staging r
	on oi.order_id = r.order_id
Join olist_orders o
	on oi.order_id = o.order_id
Where o.order_status = 'delivered'
Group by oi.seller_id
having count(r.review_id) >= 20
order by average_rating desc;

/*=======================================================
- Task 16: CTE – Find the top 10 states by revenue
Purpose: CTEs help divide complicated SQL queries into smaller, readable steps.
=================================================================================*/

With State_Revenue as (
	Select
		c.customer_state,
        sum(oi.price) as total_revenue 
	From olist_orders o 
    Join olist_customers c 
		on o.customer_id = c.customer_id
	Join olist_order_items oi
		on o.order_id = oi.order_id
	Where o.order_status = 'delivered'
    Group by c.customer_state
)
Select
	customer_state,
    Round(total_revenue, 2) as total_revenue
From State_Revenue
Order by total_revenue desc
limit 10;

/*========================================================
- Task 17: Window Function – Rank sellers by revenue
Purpose: Find the best-performing sellers without losing the individual seller records.
=========================================================================================*/
WITH Seller_Revenue AS (
    SELECT
        oi.seller_id, -- Seller ID
        SUM(oi.price) AS total_revenue -- Seller revenue
    FROM olist_order_items oi
    JOIN olist_orders o
        ON oi.order_id = o.order_id
    WHERE o.order_status = 'delivered'
    GROUP BY oi.seller_id
)
SELECT
    seller_id,
    ROUND(total_revenue, 2) AS total_revenue,
    DENSE_RANK() OVER (
        ORDER BY total_revenue DESC
    ) AS seller_rank -- Rank sellers by revenue
FROM Seller_Revenue
ORDER BY seller_rank
LIMIT 10;

/*=====================================================
- Task 18: Window Function – Monthly revenue growth
Purpose: Identify whether monthly revenue is increasing or decreasing.
=========================================================================*/
WITH Monthly_Revenue AS (
    SELECT
        DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m') AS sales_month,
        SUM(oi.price) AS revenue
    FROM olist_orders o
    JOIN olist_order_items oi
        ON o.order_id = oi.order_id
    WHERE o.order_status = 'delivered'
    GROUP BY sales_month
),
Revenue_Comparison AS (
    SELECT
        sales_month,
        revenue,
        LAG(revenue) OVER (
            ORDER BY sales_month
        ) AS previous_month_revenue -- Previous month's revenue
    FROM Monthly_Revenue
)
SELECT
    sales_month,
    ROUND(revenue, 2) AS revenue,
    ROUND(previous_month_revenue, 2) AS previous_month_revenue,
    ROUND(
        (revenue - previous_month_revenue) * 100.0
        / NULLIF(previous_month_revenue, 0), 2
    ) AS growth_percentage -- Month-on-month growth
FROM Revenue_Comparison
ORDER BY sales_month;