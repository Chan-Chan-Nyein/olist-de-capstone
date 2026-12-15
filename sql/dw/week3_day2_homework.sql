--Q1. NULL audit: count NULLs in product_category_name and product_weight_g.

select 'Total',count(*)  from raw.products union 
select 'Category_Null',count(*)  from raw.products where product_category_name is null union
select 'Weight_Null',count(*)  from raw.products where product_weight_g is null ;

select 
	count(*) as total,
	count(*)-count(product_category_name ) as Category_Null,
	count(*)-count(product_weight_g  ) as Weight_Null
from 
	raw.products;


--Q2. For each month of purchase, what is the average delivery time, and 
--how many orders (and what percentage) were delivered within 30 days of purchase?

select * from raw.orders o  ;

with datechange as (
		select
			order_purchase_timestamp,
			to_char(date_trunc('month',order_purchase_timestamp),'YYYY-MM') as purchased_month,
			order_delivered_customer_date:: date - order_purchase_timestamp:: date as delivered_days
		from 
			raw.orders o
		where o.order_status = 'delivered' and o.order_delivered_customer_date is not null
)
		select
			purchased_month ,
			count(*) as total_orders,
			sum(case when delivered_days < 30 then 1 else 0 end	) as delivered_within_30days,
			round(AVG(delivered_days) ,2) as averger_deliverytime,
			round(100 * sum(case when delivered_days < 30 then 1 else 0 end)/count(*),2) as percent_delivered_days
		from datechange
		group by purchased_month 
		order by purchased_month
;



--Q.3On which day of the week do customers place the most orders? 
--Show each weekday’s name and number, and the total orders for that day, sorted from busiest to quietest.
select 
	extract(DOW from order_purchase_timestamp ) as weekday_num,
	to_char(order_purchase_timestamp, 'DAY') as weekday_name,
	count(*) as total_orders
from raw.orders o
group by 1,2
order by 3 desc;


--Q.4 What is the total revenue for each product category, shown with its English name? 
--If a category has no English translation, show the original Portuguese name instead. 
--If the product has no category at all, show it as ‘unknown’.


with Product_revenue as (
	select oi.product_id ,sum(oi.freight_value + oi.price ) as Revenue
	from raw.order_items oi 
	group by 1
)
select 
	coalesce(ct.product_category_name_english ,ct.product_category_name ) as Category ,
	sum(PR.revenue ) as Total_revenue
from raw.products p --revenue product - 32951
left join Product_revenue PR on pr.product_id = p.product_id
left join raw.category_translation ct on ct.product_category_name = p.product_category_name 
group by 1
order by 2 desc
;


--Q.5 Group delivered orders by delivery speed:
--•           Fast: 7 days or less from purchase to delivery.
--•            Normal: 8 to 14 days.
--•           Slow: 15 to 30 days.
--•           Very slow: more than 30 days.
--How many orders fall into each group, and what percentage of the total is each?

select * from raw.orders o ;

with Product_deleivery as (
	select 
		o.order_id ,
		o.order_delivered_customer_date :: date - o.order_purchase_timestamp :: date as delivered_days
	from raw.orders o
	where o.order_status ='delivered'),
speed_group as (
	select 
		case when delivered_days <= 7 then 'Fast'
			 when delivered_days between 8 and 14 then 'Normal'
			 when delivered_days between 15 and 30 then 'Slow'
			 else 'Very slow'
		end as speed_category
	from Product_deleivery 
)
select 
	speed_category , count(*) as total_orders ,
	round( 100.0 * count(*)/ sum(count(*)) over() ,2) as percentage_orders
from speed_group 
group by 1;


