with app_data as (
    select * from {{ ref('stg_application') }}
)

select
    client_hash_id,
    client_id,
    contract_type,
    owns_car,
    owns_real_estate,
    -- Binning the loan payment for the affordability matrix
    floor(loan_annuity / 5000) * 5000 as loan_annuity_bin
from app_data

/*
--- FILE SUMMARY ---
1. Source: Reads from the stg_application view.
2. Transformation: Isolates the categorical features of the loan and physical collateral (assets).
3. Feature Engineering: Created a 'loan_annuity_bin' grouping payments into clean $5K increments to smooth out line charts in Power BI.
*/