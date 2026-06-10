with app_data as (select * from {{ ref('stg_application') }}),
     bureau as (select * from {{ ref('int_bureau_aggregated') }}),
     prev as (select * from {{ ref('int_previous_apps_aggregated') }}),
     inst as (select * from {{ ref('int_installments_aggregated') }})

select 
    app_data.client_hash_id,
    app_data.client_id,
    app_data.is_default,
    app_data.total_income,
    app_data.credit_amount,
    app_data.loan_annuity,
    app_data.years_employed,
    
    -- Using COALESCE to ensure a client with no outside history shows as 0, not NULL
    coalesce(bureau.total_bureau_debt, 0) as total_external_debt,
    coalesce(bureau.total_bureau_overdue, 0) as total_external_overdue,
    coalesce(prev.total_previous_approvals, 0) as count_past_approvals,
    coalesce(inst.total_late_payments, 0) as count_historical_late_payments

from app_data
left join bureau on app_data.client_id = bureau.client_id
left join prev on app_data.client_id = prev.client_id
left join inst on app_data.client_id = inst.client_id

/*
1. Source: The master join combining staging applications with all intermediate mathematical aggregations.
2. Architecture: This table is strictly continuous numerics and foreign keys. It acts as the central gravitational point for the Star Schema.
3. Quality Control: COALESCE functions applied to all left joins to guarantee unbroken math in Power BI DAX calculations.
*/