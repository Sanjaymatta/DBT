with ranked_items as (
    select
        id as item_id,
        name as item_name,
        category,
        updateDate as item_updated_at,
        row_number() over (partition by id order by updateDate desc) as item_rank
    from {{ source('source', 'items') }}
)

select
    item_id,
    item_name,
    category,
    item_updated_at,
    current_timestamp() as transformed_at,
    'source.items' as record_source
from ranked_items
where item_rank = 1
