with app_data as (
    select * from {{ ref('stg_application') }}
)

select 
    client_hash_id,
    client_id,
    gender,
    age_years,
    -- categoryfying age for bi 
    case 
        when age_years < 30 then '20-29'
        when age_years < 40 then '30-39'
        when age_years < 50 then '40-49'
        when age_years < 60 then '50-59'
        else '60+' 
    end as age_bracket,
    education_level,
    family_status,
    housing_type
from app_data

/*
1. Source: Reads from the stg_application view.
2. Transformation: Selects only static demographic attributes of the borrower.
3. Feature Engineering: Added 'age_bracket' text bins to allow executives to instantly filter the dashboard by generational risk cohorts.
*/