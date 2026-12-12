# Olist E-Commerce Analytics

An end-to-end e-commerce analytics project using Python, MySQL, and Power BI to explore sales performance, delivery operations, seller performance, and customer experience for the Brazilian Olist marketplace.

## Project Overview

This project analyzes Olist's public Brazilian e-commerce dataset to answer practical business questions, including:

- How are revenue and orders performing?
- Which product categories generate the highest item-price revenue?
- How often are orders delivered late?
- Do delivery delays relate to lower customer review scores?
- How do delivery and seller performance vary across locations?

## Tools & Technologies

- **Python:** Pandas, NumPy, data cleaning, exploratory data analysis
- **MySQL:** Database creation, data validation, joins, and analytical SQL queries
- **Power BI:** Interactive dashboard, DAX measures, KPI cards, slicers, and drill-through/tooltips

## Repository Structure

```text
olist-ecommerce-analytics/
│
├── 02_Python_Analysis/
│   ├── 01_Data_Inspection_project.ipynb
│   ├── 02_Data_Cleaning_project.ipynb
│   ├── 03_Exploratory_Data_Analysis_project.ipynb
│   └── intermediate/
│       └── orders_cleaned.csv
│
├── 03_Python_Exports/
│   ├── category_revenue.csv
│   ├── cleaned_orders.csv
│   ├── delivery_satisfaction.csv
│   ├── monthly_delivery.csv
│   ├── payment_performance.csv
│   ├── route_performance.csv
│   ├── seller_performance.csv
│   └── state_delivery.csv
│
├── 04_SQL/
│   ├── 01_olist_initial_setup.sql
│   ├── 02_olist_database_setup.sql
│   └── 03_olist_analysis_queries.sql
│
├── 05_Power_BI/
│   ├── Olist_Analytics_Dashboard.pbix
│   └── Dashboard_Screenshots/
│       ├── executive_overview.png
│       ├── delivery_performance.png
│       ├── customer_experience.png
│       ├── executive_overview_enhanced.png
│       ├── delivery_performance_enhanced.png
│       └── customer_experience_enhanced.png
│
└── README.md
```

The original raw dataset files are not included in this repository. Download the **Brazilian E-Commerce Public Dataset by Olist** from [Kaggle](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce) and place the extracted CSV files in a folder named `01_Original_Dataset` at the project root, alongside the folders shown above.

## Key Findings

- **Delivery performance:** 6.77% late-delivery rate; 93.23% of valid delivered orders were early or on time.
- **Delivery volume:** 96,470 delivered orders had valid actual and estimated delivery dates for the Python delivery-timing analysis.
- **Category revenue:** Health & Beauty was the highest-revenue category by item price, at approximately R$1.23 million.
- **Customer experience:** Late-delivered orders had a substantially lower average review score (2.27) than early-delivered orders (4.29). This is an observed association, not proof that delays alone caused lower ratings.

*Revenue by category is based on item price and excludes freight. Delivery-rate calculations exclude delivered orders without the required delivery-date values.*

## Dashboard

The Power BI report contains three pages:

1. **Executive Overview** – revenue, delivered orders, average order value, customers, monthly revenue, and top categories/sellers.
2. **Delivery Performance** – late-delivery rate, delivery status, monthly trends, and state-level comparisons.
3. **Customer Experience** – review scores, low-rating analysis, delivery status versus ratings, and payment analysis.

Open the Power BI file in `05_Power_BI` using Microsoft Power BI Desktop.

## How to Explore the Project

1. Download the raw Olist CSV dataset from the Kaggle link above and place it in `01_Original_Dataset`.
2. Open the notebooks in `02_Python_Analysis` and run them in sequence: inspection, cleaning, then exploratory analysis.
3. Review the exported analytical datasets in `03_Python_Exports`.
4. Use the SQL scripts in `04_SQL` to create and analyze the MySQL database. Update any local CSV import paths in the setup script to match your computer.
5. Open `05_Power_BI/Olist_Analytics_Dashboard.pbix` in Power BI Desktop to explore the interactive report.

## Notes

- This is an analytical portfolio project built for learning and demonstration.
- State-level and seller-level comparisons are descriptive; they should not be interpreted as proof of causation.
- The dataset is provided by Olist and is available publicly through Kaggle.

## 📊 Power BI Dashboard Preview

### 1. Executive Overview

![Executive Overview](05_Power_BI/Dashboard_Screenshots/executive_overview_enhanced.png)

### 2. Delivery Performance

![Delivery Performance](05_Power_BI/Dashboard_Screenshots/delivery_performance_enhanced.png)

### 3. Customer Experience

![Customer Experience](05_Power_BI/Dashboard_Screenshots/customer_experience_enhanced.png)
## Author

**Yash Ramesh Khedekar**

[GitHub Profile](https://github.com/Yash47-max)
