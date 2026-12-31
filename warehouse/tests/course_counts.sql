-- Benchmarks specific to the two course files.
select * from {{ ref('controle') }}
where (magasins, produits, clients, jours, entrees, ventes, rejets)
   <> (13, 162, 2601, 731, 418953, 418611, 342)
