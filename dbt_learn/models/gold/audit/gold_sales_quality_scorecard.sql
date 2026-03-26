with audit_data as (
    select *
    from {{ ref('silver_sales_audit') }}
)

select
    audit_created_at,
    bronze_row_count,
    silver_row_count,
    bronze_null_sales_id_count,
    bronze_negative_gross_amount_count,
    bronze_negative_net_amount_count,
    discounted_sales_count,
    full_price_sales_count,
    free_sales_count,
    total_net_sales_amount,
    total_discount_amount,
    case
        when bronze_row_count = 0 then cast(0 as decimal(18, 4))
        else cast(round((bronze_row_count - silver_row_count) / bronze_row_count, 4) as decimal(18, 4))
    end as rejection_rate
from audit_data
