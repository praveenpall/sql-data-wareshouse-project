/* 
===================================================================================================
DDL Script : Create Gold Views
===================================================================================================
Scrip Purpose:
    This script creates views for the gold layer in the data warehouse .
    the gold layer represents the final dimension and fact tables (Star Schema)

    Each view performs transformations and combines data from the silver layer
    to produce a clean,enriched, and business-ready dataset
Usage:
    -These views can be queried directly for analytics and reporting.
===================================================================================================
*/
--Customer relationship table using 'silver.crm_cust_info' ,'silver.erp_loc_a101','silver.erp_cust_az12' in 'Gold Layer'
CREATE VIEW gold.dim_customer as 
select 
	ROW_NUMBER() over(order by cst_id) as customer_key,
	ci.cst_id as  customer_id,
	ci.cst_key as customer_number,
	ci.cst_firstname as first_name,
	ci.cst_lastname as last_name,
	la.cntry as country,
	ci.cst_materail_status as  marital_status,
	case when ci.cst_gndr != 'n/a' then ci.cst_gndr --CRM is the Master for gender
		 else coalesce(ca.gen,'n/a') 
	end as gender,
	ca.bdate as birthdate,
ci.cst_create_date as create_date
from silver.crm_cust_info as ci
Left join silver.erp_cust_az12 ca
on ci.cst_key = ca.cid
left join silver.erp_loc_a101 la
on ci.cst_key = la.cid



---Create view of  products table in gold layers using tables from 'silver.crm_prd_info','silver.erp_px_cat_g1v2'

create view gold.dim_products AS
select 
	ROW_NUMBER() over(order by pn.prd_start_date ,pn.prd_key) as product_key,
	pn.prd_id as product_id,
	pn.prd_key as product_number,
	pn.prd_name as product_name ,
	pn.cat_id as category_id,
	pc.cat as category,
	pc.subcat as subcategory,
	pc.maintenace ,
	pn.prd_cost as cost,
	pn.prd_line as product_line,
	pn.prd_start_date as start_date
from silver.crm_prd_info as pn
left join silver.erp_px_cat_g1v2 pc
on pn.cat_id = pc.id
where pn.prd_end_date is null --Filter out all historical data

---Create view of  sales table in gold layers using tables from 'silver.crm_prd_info','silver.erp_px_cat_g1v2'
DROP VIEW IF EXISTS gold.fact_sales;
GO

CREATE VIEW gold.fact_sales AS

SELECT
    sd.sls_ord_num AS order_number,
    pr.product_key,
    cu.customer_key,
    sd.sls_order_dt AS order_date,
    sd.sls_ship_dt AS shipping_date,
    sd.sls_due_dt AS due_date,
    sd.sls_sales AS sales_amount,
    sd.sls_quantity AS quantity,
    sd.sls_price AS price

FROM silver.crm_sales_details AS sd

LEFT JOIN gold.dim_products AS pr
    ON sd.sls_prd_key = pr.product_number

LEFT JOIN gold.dim_customer AS cu
    ON sd.sls_cust_id = cu.customer_id;
GO
