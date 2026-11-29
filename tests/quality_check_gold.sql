
--Quality of the tables 

select * from gold.dim_customer
select * from gold.dim_products
select * from gold.fact_sales 


--Foreign key Integrity (Dimensions)
select *
from gold.fact_sales f
left join gold.dim_customer c
on  c.customer_key =  f.customer_key
left join gold.dim_products p
on  p.product_key = f.product_key
where c.customer_key is null and p.product_key is null
