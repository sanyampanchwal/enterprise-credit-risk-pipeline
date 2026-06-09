{% snapshot snp_application_demographics %}

{{
    config(
        target_schema='snapshots',
        unique_key='sk_id_curr',
        strategy='check',
        check_cols=['name_housing_type']
    )
}}

select * from {{ source('home_credit', 'raw_application') }}

{% endsnapshot %}