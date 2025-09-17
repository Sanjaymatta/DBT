select 
     *
From
    {{ source('source', 'fact_sales') }}