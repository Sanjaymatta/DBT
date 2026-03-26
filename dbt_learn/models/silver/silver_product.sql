with source_data as (
    select *
    from {{ ref('bronze_product') }}
)

select
    *,
    {{ silver_audit_columns('bronze_product') }}
from source_data
