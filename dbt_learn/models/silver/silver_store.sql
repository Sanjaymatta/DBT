with source_data as (
    select *
    from {{ ref('bronze_store') }}
)

select
    *,
    {{ silver_audit_columns('bronze_store') }}
from source_data
