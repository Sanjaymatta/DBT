with source_data as (
    select *
    from {{ ref('bronze_returns') }}
)

select
    *,
    {{ silver_audit_columns('bronze_returns') }}
from source_data
