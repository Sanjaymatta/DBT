with sales as (
    select *
    from {{ ref('silver_sales') }}
),

pricing_lookup as (
    select *
    from {{ ref('pricing_status_lookup') }}
),

pricing_summary as (
    select
        pricing_status,
        count(*) as sales_count,
        cast(sum(gross_amount_clean) as decimal(18, 2)) as gross_sales_amount,
        cast(sum(net_amount_clean) as decimal(18, 2)) as net_sales_amount,
        cast(sum(discount_amount) as decimal(18, 2)) as discount_amount,
        cast(avg(discount_rate) as decimal(18, 4)) as avg_discount_rate
    from sales
    group by pricing_status
)

select
    lookup.sort_order,
    lookup.pricing_status,
    lookup.display_name,
    lookup.commercial_meaning,
    coalesce(summary.sales_count, 0) as sales_count,
    coalesce(summary.gross_sales_amount, cast(0 as decimal(18, 2))) as gross_sales_amount,
    coalesce(summary.net_sales_amount, cast(0 as decimal(18, 2))) as net_sales_amount,
    coalesce(summary.discount_amount, cast(0 as decimal(18, 2))) as discount_amount,
    coalesce(summary.avg_discount_rate, cast(0 as decimal(18, 4))) as avg_discount_rate,
    current_timestamp() as metric_generated_at
from pricing_lookup as lookup
left join pricing_summary as summary
    on lookup.pricing_status = summary.pricing_status
