{# Illustrative native DCM Jinja; reviewed identifiers and SQL expressions only.
   PLAN must reject each deliberate DCM_POLICY_ERROR sentinel. Do not DEPLOY
   until live render/negative tests establish this behavior. Never omit invalid
   attachment definitions: omission can remove previously managed state. #}

{% macro attach_dmf(metric, target_table, columns,
                    expectation_name=none, expectation_expression=none) %}
    {% if expectation_name is not string
          or not (expectation_name | trim)
          or expectation_expression is not string
          or not (expectation_expression | trim) %}
        DCM_POLICY_ERROR_DQ007_EXPECTATION_REQUIRED;
    {% elif metric is not string or not (metric | trim)
          or target_table is not string or not (target_table | trim)
          or columns is string or not columns %}
        DCM_POLICY_ERROR_DQ007_INVALID_BINDING;
    {% else %}
        ATTACH DATA METRIC FUNCTION {{ metric }}
            TO TABLE {{ target_table }}
            ON ({{ columns | join(', ') }})
            EXPECTATION {{ expectation_name }}
                ({{ expectation_expression }});
    {% endif %}
{% endmacro %}

{% macro completeness_check(target_table, column,
                            max_nulls=0, expectation_name=none) %}
    {% if max_nulls is not integer or max_nulls < 0 %}
        DCM_POLICY_ERROR_DQ007_INVALID_THRESHOLD;
    {% else %}
        {% set resolved_name = expectation_name if expectation_name is not none
                              else column ~ '_COMPLETENESS' %}
        {{ attach_dmf('SNOWFLAKE.CORE.NULL_COUNT', target_table, [column],
                      resolved_name, 'VALUE <= ' ~ max_nulls) }}
    {% endif %}
{% endmacro %}

{% macro required_not_null(target_table, column) %}
    {{ attach_dmf('SNOWFLAKE.CORE.NULL_COUNT', target_table, [column],
                  column ~ '_REQUIRED', 'VALUE = 0') }}
{% endmacro %}

{% macro required_plan_id(target_table) %}
    {{ required_not_null(target_table, 'PLAN_ID') }}
{% endmacro %}

{% macro required_unique(target_table, column) %}
    {# Apply only to an approved grain; separate mandatory NULL_COUNT. #}
    {{ attach_dmf('SNOWFLAKE.CORE.DUPLICATE_COUNT', target_table, [column],
                  column ~ '_UNIQUE', 'VALUE = 0') }}
{% endmacro %}
