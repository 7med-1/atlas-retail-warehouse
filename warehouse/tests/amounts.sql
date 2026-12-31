select id_vente from {{ ref('fait_ventes') }}
where marge is null or chiffre_affaires <> montant_brut - montant_remise
   or marge <> chiffre_affaires - cout_achat
