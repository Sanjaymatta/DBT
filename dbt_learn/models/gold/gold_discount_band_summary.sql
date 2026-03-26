with sales as (
    select *
    from {{ ref('silver_sales') }}
),

banded_sales as (
    select
        case
            when discount_rate = 0 then 'no_discount'
            when discount_rate > 0 and discount_rate <= 0.10 then 'low_discount'
            when discount_rate > 0.10 and discount_rate <= 0.25 then 'medium_discount'
            else 'high_discount'
        end as discount_band,
        net_amount_clean,
        discount_amount
    from sales
)

select
    discount_band,
    count(*) as sales_count,
    cast(sum(net_amount_clean) as decimal(18, 2)) as net_sales_amount,
    cast(sum(discount_amount) as decimal(18, 2)) as discount_amount,
    current_timestamp() as metric_generated_at
from banded_sales
group by discount_band
