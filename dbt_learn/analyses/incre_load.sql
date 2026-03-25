{% set inc_flag=1 %}
{% set last_load=3 %}
{% set col_list=["sales_id","date_sk","gross_amount"]%}

select 
   {% for col in col_list %}
       {{ col }}
       {% if not loop.last%}, {% endif %}
   {%endfor%}
from {{ref('bronze_sales')}}
where
{% if inc_flag==1 %}
    date_sk > {{ last_load }}
{% endif %}
