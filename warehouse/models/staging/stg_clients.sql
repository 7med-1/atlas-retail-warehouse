-- Keep the first occurrence in file order for each loyalty code.
select distinct on (trim(id_client))
       trim(id_client) as code_client,
       initcap(trim(prenom) || ' ' || trim(nom)) as nom_complet,
       case upper(trim(sexe)) when 'HOMME' then 'M' when 'FEMME' then 'F'
            else upper(trim(sexe)) end as sexe,
       initcap(trim(ville)) as ville, trim(segment) as segment,
       to_date(date_naissance,'DD/MM/YYYY') as date_naissance,
       to_date(date_inscription,'DD/MM/YYYY') as date_inscription
from {{ source('atlas_raw','clients') }}
order by trim(id_client), source_row
