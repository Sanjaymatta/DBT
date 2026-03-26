with source_data as (
    select *
    from {{ ref('bronze_date') }}
)

select
    *,
    {{ silver_audit_columns('bronze_date') }}
from source_data
