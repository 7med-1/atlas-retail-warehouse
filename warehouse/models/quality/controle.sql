select (select count(*) from {{ ref('dim_magasin') }}) as magasins,
       (select count(*) from {{ ref('dim_produit') }}) as produits,
       (select count(*) from {{ ref('dim_client') }}) as clients,
       (select count(*) from {{ ref('dim_date') }}) as jours,
       (select count(*) from {{ ref('stg_ventes') }}) as entrees,
       (select count(*) from {{ ref('fait_ventes') }}) as ventes,
       (select count(*) from {{ ref('rejets_ventes') }}) as rejets
