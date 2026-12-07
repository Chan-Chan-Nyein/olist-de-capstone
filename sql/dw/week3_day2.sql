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
	   pg_typeof(order_purchase_timestamp ::date )
from raw.orders
