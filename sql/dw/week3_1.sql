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

--scalar
-- Items priced above the overall average
SELECT order_id, product_id, price
FROM raw.order_items
WHERE price > (SELECT AVG(price)
               FROM raw.order_items)
ORDER BY price DESC LIMIT 10;




