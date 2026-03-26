with sales as (
    select *
    from {{ ref('silver_sales') }}
)

select
    current_timestamp() as metric_generated_at,
    count(*) as total_sales_count,
    cast(sum(gross_amount_clean) as decimal(18, 2)) as total_gross_sales_amount,
    cast(sum(net_amount_clean) as decimal(18, 2)) as total_net_sales_amount,
    cast(sum(discount_amount) as decimal(18, 2)) as total_discount_amount,
    cast(avg(discount_rate) as decimal(18, 4)) as avg_discount_rate,
    cast(avg(net_amount_clean) as decimal(18, 2)) as avg_net_sales_amount,
    sum(case when pricing_status = 'discounted' then 1 else 0 end) as discounted_sales_count,
    sum(case when pricing_status = 'full_price' then 1 else 0 end) as full_price_sales_count,
    sum(case when pricing_status = 'free' then 1 else 0 end) as free_sales_count,
    sum(case when pricing_status = 'adjusted' then 1 else 0 end) as adjusted_sales_count
from sales
