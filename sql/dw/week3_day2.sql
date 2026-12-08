-- what kind of columns and data type are included in table
SELECT
    column_name,
    data_type
FROM information_schema.columns
WHERE table_schema = 'raw'
  AND table_name = 'orders';

-- which tables are in schema
SELECT table_name
FROM information_schema.tables
WHERE table_schema = 'raw';

select *
from information_schema.columns 
where table_schema = 'raw'
and   table_name = 'orders'
order by ordinal_position ;

select pg_typeof(order_purchase_timestamp ),
	   pg_typeof(order_purchase_timestamp ::date ),
	   order_purchase_timestamp :: date,
	   cast(order_purchase_timestamp as date)
from raw.orders

SELECT ROUND(123.456, 2)   AS r2,      -- 123.46
       ROUND(123.456, -1)  AS r_tens,  -- 120-- -1 means “round to the nearest ten”
       TRUNC(123.456, 1)   AS t1,      -- 123.4
       CEIL(4.1)           AS up,      -- 5
       FLOOR(4.9)          AS down;    -- 4

-- ROUND(x, n) needs NUMERIC, not float
SELECT 
	geolocation_lat ,
	ROUND(geolocation_lat::numeric, 3),
	geolocation_lat ::int,
	geolocation_lat ::numeric
FROM raw.geolocation LIMIT 5;

-- Bucketing, clamping, distance, parity
SELECT FLOOR(price / 50) * 50 AS price_band,
       GREATEST(freight_value, 0) AS freight, --ပေးထားတဲ့ value တွေထဲက အကြီးဆုံး value ကို ယူပေးတယ်။ Freight Value က Negative ဖြစ်နေခဲ့ရင် 0 
       LEAST(price, 1000) AS capped_price,
       ABS(price - 100) AS dist_from_100, --Negative Sign ကို ဖယ်ပေးတယ်။ (20-100) -80 ->80 
       MOD(order_item_id, 2) AS odd_even_2 --အကြွင်း (remainder) Odd/Even ခွဲစစ်ဖို့ သုံးတယ်။
FROM raw.order_items
LIMIT 5;

SELECT
  COUNT(*) - COUNT(order_approved_at)
      AS approved_at_nulls,
  COUNT(*) - COUNT(order_delivered_carrier_date)
      AS carrier_nulls,
  COUNT(*) - COUNT(order_delivered_customer_date)
      AS delivered_nulls
FROM raw.orders;


---- Very Important at JOBS to check null value at system
SELECT
  COUNT(*) - COUNT(order_approved_at) AS approved_at_nulls,
  COUNT(*) - COUNT(order_delivered_carrier_date) AS carrier_nulls,
  COUNT(*) - COUNT(order_delivered_customer_date) AS delivered_nulls
FROM raw.orders;

-- COALESCE: first non-NULL value
SELECT 
	review_comment_title 
FROM raw.order_reviews
where review_comment_title ='';

SELECT COUNT(*)
FROM raw.order_reviews
WHERE review_comment_title IS NULL;

SELECT COUNT(*) AS empty_count
FROM raw.order_reviews
WHERE review_comment_title = '';

SELECT
    COALESCE(review_comment_title, 'abc'),
    review_comment_title
FROM raw.order_reviews
WHERE review_comment_title IS NULL;

SELECT
    review_comment_title,
    COALESCE(review_comment_title, 'abc') AS new_title
FROM raw.order_reviews
LIMIT 20;

select * from raw.order_payments 

SELECT COUNT(*)
FROM raw.products p   ;

SELECT 'customers', COUNT(*) FROM raw.customers
UNION ALL
SELECT 'orders', COUNT(*) FROM raw.orders
UNION ALL
SELECT 'products', COUNT(*) FROM raw.products
UNION ALL
SELECT 'order_items', COUNT(*) FROM raw.order_items
UNION ALL
SELECT 'order_payments', COUNT(*) FROM raw.order_payments
union all
select 'category_translation', count(*) from raw.category_translation ct 
;
SELECT SUM(price) / NULLIF(COUNT(*), 0)
FROM raw.order_items;

SELECT order_purchase_timestamp            AS ts,
       order_purchase_timestamp::date      AS day,
       DATE_TRUNC('month', order_purchase_timestamp) AS month,
       EXTRACT(YEAR FROM order_purchase_timestamp)  AS yr,
       EXTRACT(DOW FROM order_purchase_timestamp) AS weekday, -- 0=Sun
       TO_CHAR(order_purchase_timestamp, 'YYYY-MM') AS ym_text,
       order_purchase_timestamp+ INTERVAL '30 days' AS plus_30d
FROM raw.orders LIMIT 5;

SELECT TO_DATE('15/03/2018', 'DD/MM/YYYY'),
       TO_TIMESTAMP('2018-03-15 14:05','YYYY-MM-DD HH24:MI'),
       MAKE_DATE(2018, 3, 15);

-- Durations-means “the total number of seconds (EPOCH)
SELECT AGE(order_delivered_customer_date,--how much time passed from
           order_purchase_timestamp)      AS age,
       EXTRACT(EPOCH FROM
         order_delivered_customer_date
         - order_purchase_timestamp) / 3600 AS hours
FROM raw.orders LIMIT 5;

SELECT
    order_delivered_customer_date::date
    - order_purchase_timestamp::date
    AS days
FROM raw.orders;

-- Date spine: one row per day, even with 0 orders
SELECT d::date            AS day,
       COUNT(o.order_id)  AS orders
FROM GENERATE_SERIES('2018-01-01'::timestamp,
                     '2018-01-31'::timestamp,
                     INTERVAL '1 day') AS d
LEFT JOIN raw.orders o
  ON  o.order_purchase_timestamp >= d
  AND o.order_purchase_timestamp <  d + INTERVAL '1 day'
GROUP BY d ORDER BY d;





