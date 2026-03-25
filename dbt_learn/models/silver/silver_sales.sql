select *
{# from {{  source('silver_source', 'bronze_sales') }} #}
from {{ ref('bronze_sales')}}