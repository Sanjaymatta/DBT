{% macro silver_audit_columns(record_source) %}
current_timestamp() as transformed_at,
'{{ record_source }}' as record_source,
'{{ target.name }}' as dbt_target_name
{% endmacro %}
