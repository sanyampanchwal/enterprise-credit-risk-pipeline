with staged_bureau as (
    select * from {{ ref('stg_bureau') }}
)

select
    client_hash_id,
    client_id,
    count(bureau_id) as total_bureau_loans,
    sum(case when credit_status = 'Active' then 1 else 0 end) as active_bureau_loans,
    sum(coalesce(total_outside_current_debt, 0)) as total_bureau_debt,
    sum(coalesce(total_outside_amount_overdue, 0)) as total_bureau_overdue
from staged_bureau
group by client_hash_id, client_id

/*
1. Source: Reads from the cleaned stg_bureau view.
2. Transformation: Applied GROUP BY client_id to flatten multiple external loan records into a single row per client.
3. Feature Engineering: Created aggregate metrics including total historical loans,
 active loans count, total current debt, and total overdue amounts across all outside banks. 
Used COALESCE to handle null financial values to prevent aggregation errors.
*/