{% snapshot gold_items %}

{{
    config(
        unique_key='item_id',
        strategy='timestamp',
        updated_at='item_updated_at',
        invalidate_hard_deletes=True
    )
}}

select *
from {{ ref('source_gold_items') }}

{% endsnapshot %}
