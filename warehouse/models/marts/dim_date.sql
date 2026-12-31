-- Include days without sales. The course numbers Sunday as day 1.
select to_char(d,'YYYYMMDD')::int as id_date, d::date as date_complete,
       extract(year from d)::int as annee, extract(month from d)::int as mois,
       extract(day from d)::int as jour, to_char(d,'"T"Q') as trimestre,
       (array['Janvier','Février','Mars','Avril','Mai','Juin','Juillet','Août',
              'Septembre','Octobre','Novembre','Décembre'])[extract(month from d)::int] as nom_mois,
       extract(dow from d)::int + 1 as num_jour_semaine,
       (array['Dimanche','Lundi','Mardi','Mercredi','Jeudi','Vendredi','Samedi'])
           [extract(dow from d)::int + 1] as nom_jour,
       extract(dow from d) in (0,6) as weekend
from generate_series(timestamp '2024-01-01', timestamp '2025-12-31', interval '1 day') as dates(d)
