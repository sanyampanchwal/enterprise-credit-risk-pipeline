with raw_data as (
    select * from {{ source('home_credit', 'raw_previous_application') }}
)

select 
    
    {{ dbt_utils.generate_surrogate_key(['sk_id_curr']) }} as client_hash_id,
    {{ dbt_utils.generate_surrogate_key(['sk_id_prev']) }} as prev_app_hash_id,
    cast(sk_id_curr as integer) as client_id,
    cast(sk_id_prev as integer) as previous_app_id,
    name_contract_status as contract_status,
    cast(amt_application as float) as requested_amount,
    cast(amt_credit as float) as approved_credit_amount,
    name_client_type as client_type,
    code_reject_reason as reject_reason
from raw_data

/*
1. Source: Extracted historical internal loan applications from Snowflake RAW_BRONZE.
2. Standardization: Standardized key column names (client_id, previous_app_id) to link correctly with the central application table.
3. Selection: Isolated and casted the critical categorical flags (contract_status) and financial amounts needed to flag clients with a history of being rejected.
--md5(cast(sk_id_prev as varchar)) as prev_app_hash_id
*/


{# 
git checkout -b testttt  
git add .
git commit -m "Triggering CI test"
git push origin test-ci-pipeline 
#}