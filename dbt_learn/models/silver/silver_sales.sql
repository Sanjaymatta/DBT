with base_sales as (
    select *
    from {{ ref('bronze_sales') }}
),

valid_sales as (
    select *
    from base_sales
    where sales_id is not null
      and coalesce(gross_amount, 0) >= 0
      and coalesce(net_amount, 0) >= 0
),

enriched_sales as (
    select
        *,
        cast(coalesce(gross_amount, 0) as decimal(18, 2)) as gross_amount_clean,
        cast(coalesce(net_amount, 0) as decimal(18, 2)) as net_amount_clean,
        case
            when coalesce(gross_amount, 0) = 0 then cast(0 as decimal(18, 4))
            else cast(round((coalesce(gross_amount, 0) - coalesce(net_amount, 0)) / gross_amount, 4) as decimal(18, 4))
        end as discount_rate,
        case
            when coalesce(net_amount, 0) = 0 then 'free'
            when coalesce(gross_amount, 0) = coalesce(net_amount, 0) then 'full_price'
            when coalesce(net_amount, 0) < coalesce(gross_amount, 0) then 'discounted'
            else 'adjusted'
        end as pricing_status,
        {{ silver_audit_columns('bronze_sales') }}
    from valid_sales
)

select *
from enriched_sales
