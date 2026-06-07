with raw_data as (
    select * from {{ source('home_credit', 'raw_application') }}
)

select 
    -- Primary Key & Target
    cast(sk_id_curr as integer) as client_id,
    cast(target as integer) as is_default,
    
    -- Demographics & Contract
    name_contract_type as contract_type,
    code_gender as gender,
    flag_own_car as owns_car,
    flag_own_realty as owns_real_estate,
    cast(cnt_children as integer) as count_children,
    name_education_type as education_level,
    name_family_status as family_status,
    name_housing_type as housing_type,
    
    -- Financials
    cast(amt_income_total as float) as total_income,
    cast(amt_credit as float) as credit_amount,
    cast(amt_annuity as float) as loan_annuity,
    
    -- Time Context (Converting negative days to positive years)
    cast(abs(days_birth) / 365.25 as integer) as age_years,
    
    -- Anomaly Handling: Nullifying the 365243 days employed trap
    case 
        when days_employed = 365243 then null
        else cast(abs(days_employed) / 365.25 as float)
    end as years_employed

from raw_data
-- Filter out bad data rows immediately
where code_gender != 'XNA'