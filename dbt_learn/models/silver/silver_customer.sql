with source_data as (
    select *
    from {{ ref('bronze_customer') }}
)

select
    *,
    {{ silver_audit_columns('bronze_customer') }}
from source_data
