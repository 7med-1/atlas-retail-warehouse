-- Bring the department into the product dimension for simpler reporting.
select row_number() over (order by code_produit) as id_produit,
       code_produit, libelle, marque, famille, rayon,
       prix_achat_ht::numeric, prix_vente_ttc::numeric
from {{ source('atlas_raw','produits') }}
left join {{ source('atlas_raw','familles') }} using (code_famille)
