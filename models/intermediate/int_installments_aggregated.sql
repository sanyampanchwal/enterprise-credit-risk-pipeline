with staged_installments as (
    select * from {{ ref('stg_installments') }}
)

select 
    client_hash_id,
    client_id,
    max(days_late) as max_days_late,
    sum(case when days_late > 0 then 1 else 0 end) as total_late_payments,
    sum(is_underpaid) as total_underpayments
from staged_installments
group by client_hash_id, client_id

/*
1. Source: Reads from the cleaned stg_installments view.
2. Transformation: Flattened millions of individual payment ledger rows into one risk summary row per client.
3. Feature Engineering: Aggregated the row-level calculations from staging to find the absolute worst payment delay (MAX days_late)
 and the total frequency of bad behavior (count of late payments and underpayments).
*/