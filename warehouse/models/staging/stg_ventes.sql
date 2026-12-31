with ventes as (
    select '2024-' || source_row as id_vente, to_date(date_vente,'DD/MM/YYYY') as date_complete, *
    from {{ source('atlas_raw','ventes_2024') }}
    union all
    select '2025-' || source_row, date_vente::date, *
    from {{ source('atlas_raw','ventes_2025') }}
)
select id_vente, date_complete, num_ticket, heure, code_magasin, code_produit,
       coalesce(nullif(trim(id_client),''),'C00000') as code_client,
       quantite::int, replace(prix_unitaire,',','.')::numeric as prix_unitaire,
       coalesce(replace(remise_pct,',','.')::numeric,0) as remise_pct,
       row_number() over (partition by num_ticket order by source_row) as ligne_ticket
from ventes
