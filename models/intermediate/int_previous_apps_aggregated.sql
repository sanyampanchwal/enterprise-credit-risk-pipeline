with staged_prev_apps as (
    select * from {{ ref('stg_previous_application') }}
)

select 
    client_hash_id,
    client_id,
    count(previous_app_id) as total_previous_apps,
    sum(case when contract_status = 'Approved' then 1 else 0 end) as total_previous_approvals,
    sum(case when contract_status = 'Refused' then 1 else 0 end) as total_previous_refusals
from staged_prev_apps
group by client_hash_id, client_id

/*
1. Source: Reads from the cleaned stg_previous_application view.
2. Transformation: Flattened the historical application log using GROUP BY client_id.
3. Feature Engineering: Used conditional aggregation (SUM CASE) to pivot categorical statuses into hard numeric counts. This creates distinct features for total past applications, approvals, and refusals per client.
*/