-- Keep exact decimal values until the report aggregates them.
with montants as (
    select id_vente, num_ticket, ligne_ticket, id_date, id_magasin, id_produit, id_client,
           quantite, prix_unitaire, remise_pct, quantite * prix_unitaire as montant_brut,
           quantite * prix_achat_ht as cout_achat
    from {{ ref('int_ventes') }}
    where motif is null
), ventes as (
    select *, montant_brut * remise_pct / 100 as montant_remise
    from montants
)
select *, montant_brut - montant_remise as chiffre_affaires,
       montant_brut - montant_remise - cout_achat as marge
from ventes
