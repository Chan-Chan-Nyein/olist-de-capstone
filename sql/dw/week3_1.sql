-- Sellers with at least one 1-star review
SELECT s.seller_id
FROM raw.sellers s
WHERE EXISTS (
  SELECT 1 FROM raw.order_items oi
  JOIN raw.order_reviews r
    ON r.order_id = oi.order_id
  WHERE oi.seller_id = s.seller_id
    AND r.review_score = 1);

set search_path = raw;
select s.seller_id,r.review_score,oi.seller_id
from order_items oi
join order_reviews r on r.order_id = oi.order_id 
join sellers s on s.seller_id = oi.seller_id
where r.review_score=1 ;

select * from order_items;
select * from sellers;
select * from order_reviews;
select * from orders;
select * from customers;

select count(*) from order_reviews where order_id is null;
select count(*) from order_items where order_id is null;
select count(*) from order_reviews;--99224
select count(*) from order_items;--112650

select *
from raw.order_items oi join raw.orders o on o.order_id = oi.order_id ;

select *
from raw.order_items oi left join raw.order_reviews o on o.order_id = oi.order_id where o.order_id is null;


select s.seller_id,
from sellers s
where exists 
(select 1 from raw.order_items oi 
join raw.order_reviews r on r.order_id = oi.order_id 
where oi.seller_id = s.seller_id
and r.review_score =3
);

with orderwithreview  as (
select s.seller_id as id,r.review_score as score
from raw.order_items oi 
join raw.order_reviews r using (order_id)
join raw.sellers s using (seller_id))
select *
from orderwithreview 
where score =3;

WITH orderwithreview AS (
    SELECT
        s.seller_id AS id,
        r.review_score AS score
    FROM raw.order_items oi
    JOIN raw.order_reviews r
        USING (order_id)
    JOIN raw.sellers s
        USING (seller_id)
)
SELECT *
FROM orderwithreview
WHERE score = 3;


select count(*)
from raw.products p
where exists
(
	select 1
	from raw.order_items oi join raw.order_reviews r on oi.order_id = r.order_id
	where oi.product_id = p.product_id and r.review_score = 1
);

select count(*)
from raw.products p 
join raw.order_items oi on oi.product_id = p.product_id 
join raw.order_reviews r on oi.order_id = r.order_id
where r.review_score = 1 and r.review_score is not null;

--------------------------------------------
--show state which revenue is over 10000000

select count(*) from order_items where order_id is null;
select count(*) from order_items group by order_id having count(*) >2;
select count(*) from orders where customer_id is null;
select count(*) from customers where customer_id is null;
select count(*) from orders;--99441
select count(*) from order_items;--112650
select count(*) from customers;--99441

-- writing simple
select * from customers;
select * from orders;
select * from order_items;

select sum(r.revenue),c.customer_state
from customers c
join orders o on o.customer_id = c.customer_id
join (select oi.order_id,sum(oi.price) as revenue
	from order_items oi 
	group by oi.order_id )  r on r.order_id = o.order_id
group by c.customer_state
having sum(r.revenue)>1000000;


WITH revenue_by_state AS (
  SELECT c.customer_state AS state,
         SUM(oi.price) AS revenue
  FROM raw.order_items oi
  JOIN raw.orders o USING (order_id)
  JOIN raw.customers c USING (customer_id)
  GROUP BY c.customer_state
)
SELECT state, revenue
FROM revenue_by_state
WHERE revenue > 1000000;

with revenue_state_byState as (
select c.customer_state as state,
		sum(oi.price) as revenue
from raw.order_items oi
join raw.orders o using (order_id)
join raw.customers c using (customer_id)
group by c.customer_state)
select state,revenue
from revenue_state_byState 
where revenue >1000000;



select sum(oi.price) as revenue, c.customer_state
from raw.order_items oi
join raw.orders o using (order_id)
join raw.customers c using (customer_id)
group by c.customer_state
having sum(oi.price)>1000000;


----------------------------------------------
-- find seller id which review score -3
select s.seller_id,
from sellers s
where exists 
(select 1 from raw.order_items oi 
join raw.order_reviews r on r.order_id = oi.order_id 
where oi.seller_id = s.seller_id
and r.review_score =3
);

-----------------------------------------------------------
--What is the average order value per delivered order?

select count(*) from order_items where order_id is null;
select count(*) from orders where order_delivered_customer_date is null;--order status and order_delivered_customer_date
select count(*) from orders where customer_id is null;
select count(*) from customers where customer_id is null;
select count(*) from orders;--99441
select count(*) from order_items;--112650
select count(*) from customers;--99441
select * from orders;
select * from order_items;
select * from customers;
--select * from order_payments;
--select * from order_reviews;

-- writing simple
select avg(oi.price) as avg_revenue,oi.order_id
from orders o
join order_items oi using (order_id)
where o.order_status = 'delievery'
group by oi.order_id;

SELECT
    oi.order_id,
    AVG(oi.price) AS avg_revenue
FROM orders o
JOIN order_items oi USING (order_id)
WHERE o.order_status = 'delivery'
GROUP BY oi.order_id;

select avg(revenue)
from
(select oi.order_id, sum(oi.price) as revenue
from order_items oi
group by oi.order_id) oii
join
(select o.order_id
from orders o
where o.order_status ='delivered') oo using (order_id);

with order_revenue as (
select oi.order_id, sum(oi.price) as revenue
from order_items oi
group by oi.order_id
),
orderfilter as (
select o.order_id,revenue
from orders o
join order_revenue orr using(order_id)
where o.order_status ='delivered'
)
select round(avg(revenue),2)
from orderfilter ;

WITH order_revenue AS (      -- step 1: order grain
  SELECT order_id, SUM(price) AS revenue
  FROM raw.order_items GROUP BY order_id
),
delivered AS (               -- step 2: filter
  SELECT o.order_id, o.customer_id, r.revenue
  FROM raw.orders o
  JOIN order_revenue r ON r.order_id = o.order_id
  WHERE o.order_status = 'delivered'
)
SELECT ROUND(AVG(revenue), 2) AS avg_order_value
FROM delivered;              -- step 3: answer


-----------------------------
WITH RECURSIVE days AS (
  -- 1 anchor: the first order date
  SELECT CAST(MIN(order_purchase_timestamp) AS date) AS d
  FROM orders
  UNION ALL
  -- 2 recursive step: add one day  3 stop at the last date
  SELECT d + 1
  FROM days
  WHERE d < (SELECT CAST(MAX(order_purchase_timestamp) AS date)
             FROM orders)--the last purchase_date—stop condition
)
SELECT days.d, COUNT(o.order_id) AS n_orders
FROM days
LEFT JOIN orders o
       ON CAST(o.order_purchase_timestamp AS date) = days.d
GROUP BY days.d
ORDER BY days.d;

------------------------------------------------------------------------------
--LESSONS FOR SUBQUERY
--scalar
-- Items priced above the overall average
SELECT order_id, product_id, price
FROM raw.order_items
WHERE price > (SELECT AVG(price)
               FROM raw.order_items)
ORDER BY price DESC LIMIT 10;


--IN LIST
-- Orders from customers in Rio de Janeiro state
SELECT COUNT(*)
FROM raw.orders
WHERE customer_id IN (SELECT customer_id
                      FROM raw.customers
                      WHERE customer_state = 'RJ');

-- If the list contains a NULL …
SELECT 1
WHERE 5 NOT IN (3, 2,null); -- ANSWER SHOULD BE 1 SINCE 3,2 AND NULL NOT EQUAL TO 1
-- … returns zero rows!


--EXIT/NO EXTIT
-- Sellers with at least one 1-star review
SELECT s.seller_id
FROM raw.sellers s
WHERE EXISTS (
  SELECT 1 FROM raw.order_items oi
  JOIN raw.order_reviews r
    ON r.order_id = oi.order_id
  WHERE oi.seller_id = s.seller_id
    AND r.review_score = 1);


--Dervied table - average order value
SELECT AVG(order_total) AS avg_order
FROM (
    SELECT order_id,
           SUM(price) AS order_total
    FROM raw.order_items
    GROUP BY order_id
) AS t;


-- Items priced above their category's average/categoryတူတဲ့Productတွေရဲံaverage priceထက်စျေးကြီးတဲ့itemတွေကိုရှာတာ
SELECT oi.order_id, p.product_category_name,
       oi.price
FROM raw.order_items oi
JOIN raw.products p ON p.product_id = oi.product_id
WHERE oi.price > (
    SELECT AVG(oi2.price)
    FROM raw.order_items oi2
    JOIN raw.products p2
      ON p2.product_id = oi2.product_id
    WHERE p2.product_category_name
        = p.product_category_name  -- outer row
)
LIMIT 20;
--- WITH CTE
WITH category_avg AS (
    SELECT
        p.product_category_name,
        AVG(oi.price) AS avg_price
    FROM raw.order_items oi
    JOIN raw.products p
        ON p.product_id = oi.product_id
    GROUP BY p.product_category_name
)

SELECT
    oi.order_id,
    p.product_category_name,
    oi.price
FROM raw.order_items oi
JOIN raw.products p
    ON p.product_id = oi.product_id
JOIN category_avg ca
    ON ca.product_category_name = p.product_category_name
WHERE oi.price > ca.avg_price
LIMIT 20;

----IN SELECT
-- Total sale percent in each sales of each category
SELECT p. product_category_name,
       SUM(oi.price) AS sales,
       ROUND(100.0 * SUM(oi.price) /
         (SELECT SUM(price)
          FROM raw.order_items), 1)
         AS pct_of_total
FROM raw.order_items oi
JOIN raw.products p
  ON p.product_id = oi.product_id
GROUP BY p. product_category_name;

---With CTE
with totalPrice as (
	select sum(price) as totalSales
	from raw.order_items
) ------ return one row one value

select p.product_category_name ,sum(oi.price) as sales, round(100.0*sum(oi.price)/totalSales,1) as Percent_Sales
from raw.order_items oi
join raw.products p on p.product_id = oi.product_id 
cross join totalPrice tp ---- add one value in all rows
group by p.product_category_name, tp.totalSales
order by Percent_Sales desc;

--WITH WINDOW
SELECT
    p.product_category_name,
    SUM(oi.price) AS sales,
    ROUND(
        100.0 * SUM(oi.price) / SUM(SUM(oi.price)) OVER (),  --add sum(price)value at each row with window function
        1
    ) AS sales_percentage
FROM raw.order_items oi
JOIN raw.products p
    ON p.product_id = oi.product_id
GROUP BY p.product_category_name
ORDER BY sales_percentage  desc;

---Chaining CTEs: each step builds on the last
--- What is the average order value per delivered order?
WITH order_revenue AS (      -- step 1: order grain
  SELECT order_id, SUM(price) AS revenue
  FROM raw.order_items GROUP BY order_id
),
delivered AS (               -- step 2: filter
  SELECT o.order_id, o.customer_id, r.revenue
  FROM raw.orders o
  JOIN order_revenue r ON r.order_id = o.order_id
  WHERE o.order_status = 'delivered'
)
SELECT ROUND(AVG(revenue), 2) AS avg_order_value
FROM delivered;              -- step 3: answer


---Recurrsive CTE
WITH RECURSIVE days AS (
  -- 1 anchor: the first order date
  SELECT CAST(MIN(order_purchase_timestamp) AS date) AS d
  FROM orders
  UNION ALL
  -- 2 recursive step: add one day  3 stop at the last date
  SELECT d + 1
  FROM days
  WHERE d < (SELECT CAST(MAX(order_purchase_timestamp) AS date)
             FROM orders)--the last purchase_date—stop condition
)
SELECT days.d, COUNT(o.order_id) AS n_orders
FROM days
LEFT JOIN orders o
       ON CAST(o.order_purchase_timestamp AS date) = days.d
GROUP BY days.d
ORDER BY days.d;

--Question: what share of each month's delivered revenue does each product category earn?
--လစဉ် (Monthly) Revenue မှာ Category တစ်ခုစီက ဘယ်လောက် % ပါဝင်လဲ"
explain 
WITH monthly AS (
  SELECT date_trunc('month', o.order_purchase_timestamp) AS month,
         p.product_category_name AS category,
         SUM(i.price) AS revenue
  FROM raw.orders o
  JOIN raw.order_items i ON i.order_id = o.order_id
  JOIN raw.products p ON p.product_id = i.product_id
  WHERE o.order_status = 'delivered'
  GROUP BY 1, 2 -----< monthly revenue , category by delivered status 
), totals AS (
  SELECT month, SUM(revenue) AS month_total
  FROM monthly GROUP BY month ------< monthly revenue
)
SELECT m.month, m.category, m.revenue,
       ROUND(100.0 * m.revenue / t.month_total, 1) AS pct_of_month
FROM monthly m
JOIN totals t ON t.month = m.month
ORDER BY m.month, m.revenue DESC;  

-- 5 orders item, show item revenue and payment total side by side -- without fan-out
with revenue as (
	select order_id, sum(price +freight_value )
	from raw.order_items 
	group by order_id
),
payemnt as (
	select order_id, sum(payment_value ) as paid
	from raw.order_payments 
	group by order_id
)
select *
from revenue r
left join payemnt p on p.order_id = r.order_id 
limit 5;

--Sellers with no 1-star reviews at all — use NOT EXISTS/NOT IN

select count(1) from raw.sellers s where s.seller_id not in (
		select seller_id from raw.order_items oi 
		join raw.order_reviews r 
		on oi.order_id= r.order_id
		where r.review_score = 1
)--1321

select count(1) from raw.sellers s where not EXISTS (
		select 1 from raw.order_items oi 
		join raw.order_reviews r 
		on oi.order_id= r.order_id
		where oi.seller_id = s.seller_id
		and r.review_score = 1
)--1321

set search_path = raw;
--Home Work -Monthly revenue for delivered orders.
with revenue as (
	select order_id, sum( price + freight_value  ) as revenue
	from raw.order_items 
	group by order_id
),
orderdelivery as (
	select o.order_id , o.order_status 
	from raw.orders o
	where o.order_status = 'delivered'
)
select *
from orderdelivery d right join revenue r on r.order_id =d.order_id --join 96,478, right join-98,66

--For each month, which product category earned the most delivered revenue?
with month_cate_reve as (
	select date_trunc('month', o.order_purchase_timestamp) AS Monthly,
	p.product_category_name ,
	sum(oi.price +oi.freight_value ) as revenue from raw.orders o 
	left join raw.order_items oi on oi.order_id = o.order_id 
	left join raw.products p on p.product_id = oi.product_id 
	where o.order_status= 'delivered' 
	group by 1,2
	),
ranked as (
	select * ,row_number() over (
			partition by monthly 
			order by revenue desc) as rn
	from month_cate_reve 
	)
select 
	Monthly,
	Product_category_name,
	revenue
from ranked
where rn=1
order by monthly;
	

with month_cate_reve as (
	select date_trunc('month', o.order_purchase_timestamp) AS Monthly,
	p.product_category_name ,
	sum(oi.price +oi.freight_value ) as revenue from raw.orders o 
	left join raw.order_items oi on oi.order_id = o.order_id 
	left join raw.products p on p.product_id = oi.product_id 
	where o.order_status= 'delivered' 
	group by 1,2
	),
max_revenue as (
	select monthly,max(revenue ) as mxReve
	from month_cate_reve 
	group by monthly 
	order by monthly
)
select mr.monthly ,mr.mxreve ,mcv.product_category_name  from max_revenue mr 
left join month_cate_reve mcv on mcv.monthly = mr.monthly
where mcv.monthly = mr.monthly 
and mcv.revenue = mr.mxreve 
order by mr.monthly ;










