with raw_data as (
    select * from {{ source('home_credit', 'raw_bureau') }}
)

select 
    --md5(cast(sk_id_bureau as varchar)) as bureau_hash_id
    {{ dbt_utils.generate_surrogate_key(['sk_id_curr']) }} as client_hash_id,
    {{ dbt_utils.generate_surrogate_key(['sk_id_bureau']) }} as bureau_hash_id,
    cast(sk_id_curr as integer) as client_id,
    cast(sk_id_bureau as integer) as bureau_id,
    credit_active as credit_status,
    cast(amt_credit_sum as float) as total_outside_credit,
    cast(amt_credit_sum_debt as float) as total_outside_current_debt,
    cast(amt_credit_sum_overdue as float) as total_outside_amount_overdue
from raw_data

/*
1. Source: Pulled raw external credit bureau logs from Snowflake RAW_BRONZE.
2. Naming: Renamed primary and foreign keys (SK_ID_CURR to client_id) to guarantee clean joins later.
3. Typing: Cast all financial strings to floats and IDs to integers to enforce strict data types and prevent BI math errors.
*/