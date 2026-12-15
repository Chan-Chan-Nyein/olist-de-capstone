SELECT customer_city,
       INITCAP(customer_city)          AS nice_city,
       UPPER(TRIM(customer_state))     AS state,
       LENGTH(customer_zip_code_prefix) AS zip_len,
       LEFT(customer_zip_code_prefix, 2) AS zip_region,
       customer_city || ' - ' || customer_state
                                       AS label
FROM raw.customers LIMIT 5;
 
SELECT SPLIT_PART('health_beauty', '_', 1);  -- health
SELECT REPLACE('bed_bath_table', '_', ' ');
 
-- Case-insensitive search
SELECT COUNT(*) FROM raw.customers
WHERE customer_city ILIKE '%paulo%';


-- SELECT: line breaks in review text -> one space
SELECT review_comment_message,
       REGEXP_REPLACE(review_comment_message,
                      '[\r\n]+', ' ', 'g') AS one_line
FROM raw.order_reviews
WHERE review_comment_message ~ '[\r\n]';
 
-- SELECT: underscores -> spaces
SELECT product_category_name,
       REGEXP_REPLACE(product_category_name, '_', ' ', 'g')
FROM raw.products;          -- cama_mesa_banho -> cama mesa banho
 
-- WHERE: find cities with symbols (not a-z or space)
SELECT DISTINCT customer_city
FROM raw.customers
WHERE REGEXP_REPLACE(customer_city, '[^a-z ]', '', 'g')
      <> customer_city;     -- santa barbara d'oeste

The business team wants the average order value for each month of 2017, 
counting only delivered orders. Order value is the sum of price for all items in the order.
One row per purchase month in 2017, sorted by month
month formatted as 'YYYY-MM'
orders: the number of delivered orders
avg_order_value: rounded to 2 decimals
Use at least two CTEs. Make sure orders placed late on 31 December are included. 
Run your query on olist_dw, then enter the values for 2017-12:

with order_value as (
	select o.order_id , to_char(o.order_purchase_timestamp, 'YYYY-MM') as Month , sum(oi.price ) as order_value
	from raw.orders o
	join raw.order_items oi 
	on oi.order_id = o.order_id 
	group by 1,2
),
monthly_orders as (
	select 
		month,
		count(order_id) as orders,
		round(avg(order_value),2)
	from order_value
	where month between '2017-1' and '2017-12'
	group by 1
)
select * 
from monthly_orders
order by month;


Classify every order in raw.orders, whatever its status, into one bucket:
Bucket	rule not delivered	order_delivered_customer_date is NULL
fast	7 days or less from purchase to delivery
normal	8 to 14 days
slow	more than 14 days
Return delivery_bucket, orders and pct_of_orders (share of all orders, rounded to 1 decimal), 
largest first. Calculate the grand total with a subquery, not a window function. Run it on olist_dw, then enter:

 
