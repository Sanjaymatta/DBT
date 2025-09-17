select 
     *
From
    {{ source('source', 'dim_customer') }}