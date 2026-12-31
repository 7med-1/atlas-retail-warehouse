with audit as (
    select id_vente, 1 as incoming from {{ ref('stg_ventes') }}
    union all
    select id_vente, 0 from {{ ref('fait_ventes') }}
    union all
    select id_vente, 0 from {{ ref('rejets_ventes') }}
)
select id_vente from audit group by id_vente
having count(*) <> 2 or sum(incoming) <> 1
