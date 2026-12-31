select row_number() over (order by code_magasin) as id_magasin,
       trim(code_magasin) as code_magasin, nom_magasin, ville, region, format,
       surface_m2::numeric, date_ouverture::date, latitude::numeric, longitude::numeric
from {{ source('atlas_raw','magasins') }}
