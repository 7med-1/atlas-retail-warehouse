-- Left joins retain unmatched rows so we can explain every rejection.
select v.*, d.id_date, m.id_magasin, p.id_produit, c.id_client, p.prix_achat_ht,
       case when p.id_produit is null then 'Produit inconnu'
            when m.id_magasin is null then 'Magasin inconnu'
            when c.id_client is null then 'Client inconnu'
            when d.id_date is null then 'Date hors période'
            when quantite is null or quantite <= 0 or prix_unitaire is null
              or prix_unitaire < 0 or remise_pct not between 0 and 100
            then 'Mesure invalide' end as motif
from {{ ref('stg_ventes') }} v
left join {{ ref('dim_date') }} d using (date_complete)
left join {{ ref('dim_magasin') }} m using (code_magasin)
left join {{ ref('dim_produit') }} p using (code_produit)
left join {{ ref('dim_client') }} c using (code_client)
