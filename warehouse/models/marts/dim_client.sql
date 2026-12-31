with clients as (
    select *, extract(year from age(date '2025-12-31', date_naissance))::int as age
    from {{ ref('stg_clients') }}
)
select row_number() over (order by code_client) as id_client, *,
       case when age is null then 'Inconnu'
            when age < 25 then '<25' when age < 35 then '25-34'
            when age < 50 then '35-49' when age < 65 then '50-64'
            else '65+' end as tranche_age
from clients
union all
-- Anonymous sales remain visible even without a loyalty card.
select 0, 'C00000', 'Anonyme', null, null, 'Anonyme', null, null, null, 'Inconnu'
