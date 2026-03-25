{% set apples=["1","2","3"] %}

{% for i in apples %}

    {% if i=='2' %}
      {{ i }}

    {% else %}
      I hate {{ i }}

    {% endif %}

{% endfor %}