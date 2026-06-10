with app_data as (select client_hash_id, client_id from {{ ref('stg_application') }}),
     bureau as (select * from {{ ref('int_bureau_aggregated') }}),
     prev as (select * from {{ ref('int_previous_apps_aggregated') }}),
     inst as (select * from {{ ref('int_installments_aggregated') }})

select
    app_data.client_hash_id,
    app_data.client_id,
    
    case when bureau.active_bureau_loans > 0 then 'Y' else 'N' end as has_active_external_loans,
    case when prev.total_previous_refusals > 0 then 'Y' else 'N' end as history_of_refusal,
    
    case 
        when inst.max_days_late > 30 then 'Chronic Late'
        when inst.max_days_late > 0 then 'Occasional Late'
        else 'Perfect Payer' 
    end as payment_behavior_category

from app_data
left join bureau on app_data.client_id = bureau.client_id
left join prev on app_data.client_id = prev.client_id
left join inst on app_data.client_id = inst.client_id

/*

1. Source: Joins the core application spine with the three aggregated intermediate tables.
2. Feature Engineering: Converted raw mathematical aggregations (e.g., max_days_late) into explicit categorical flags ('Chronic Late', 'history_of_refusal')
 so the business team can easily slice the data by behavioral risk profiles.
*/