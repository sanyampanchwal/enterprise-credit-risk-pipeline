with raw_data as (
    select * from {{ source('home_credit', 'raw_installments') }}
)

select 
    {{ dbt_utils.generate_surrogate_key(['sk_id_curr', 'sk_id_prev', 'days_instalment']) }} as installment_hash_id,
    {{ dbt_utils.generate_surrogate_key(['sk_id_curr']) }} as client_hash_id,
    
    cast(sk_id_curr as integer) as client_id,
    cast(sk_id_prev as integer) as previous_app_id,
    cast(days_instalment as float) as days_instalment_due,
    cast(days_entry_payment as float) as days_actual_payment,
    cast(amt_instalment as float) as expected_payment_amount,
    cast(amt_payment as float) as actual_payment_amount,

    -- Row-level math to flag behavioral risk immediately
    case 
        when cast(days_entry_payment as float) > cast(days_instalment as float) 
        then cast(days_entry_payment as float) - cast(days_instalment as float)
        else 0 
    end as days_late,

    case 
        when cast(amt_payment as float) < cast(amt_instalment as float) then 1 
        else 0 
    end as is_underpaid

from raw_data

/*
1. Source: Ingested raw installment payment logs from Snowflake RAW_BRONZE.
2. Transformation: Renamed cryptic column names to clear English (e.g., days_instalment to days_instalment_due).
3. Feature Engineering: Executed row-level calculations to create two brand
 new analytical columns ('days_late' and 'is_underpaid') by comparing expected vs. actual payment dates and amounts.
*/


/*md5(coalesce(cast(sk_id_curr as varchar), '') || '-' || 
        coalesce(cast(sk_id_prev as varchar), '') || '-' || 
        coalesce(cast(days_instalment as varchar), '')) as installment_hash_id
*/