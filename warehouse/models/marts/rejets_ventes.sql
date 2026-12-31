select id_vente, num_ticket, date_complete, code_produit, code_magasin, quantite, prix_unitaire, motif
from {{ ref('int_ventes') }}
where motif is not null
