with bronze_sales as (
    select *
    from {{ ref('bronze_sales') }}
),

silver_sales as (
    select *
    from {{ ref('silver_sales') }}
)

select
    current_timestamp() as audit_created_at,
    count(*) as silver_row_count,
    (select count(*) from bronze_sales) as bronze_row_count,
    (select count(*) from bronze_sales where sales_id is null) as bronze_null_sales_id_count,
    (select count(*) from bronze_sales where coalesce(gross_amount, 0) < 0) as bronze_negative_gross_amount_count,
    (select count(*) from bronze_sales where coalesce(net_amount, 0) < 0) as bronze_negative_net_amount_count,
    sum(case when pricing_status = 'discounted' then 1 else 0 end) as discounted_sales_count,
    sum(case when pricing_status = 'full_price' then 1 else 0 end) as full_price_sales_count,
    sum(case when pricing_status = 'free' then 1 else 0 end) as free_sales_count,
    cast(sum(net_amount_clean) as decimal(18, 2)) as total_net_sales_amount,
    cast(sum(discount_amount) as decimal(18, 2)) as total_discount_amount
from silver_sales
