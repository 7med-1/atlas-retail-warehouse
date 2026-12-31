-- Top 10 produits les plus rentables
SELECT
    p.libelle AS "Produit",
    ROUND(SUM(v.marge), 2) AS "Marge"
FROM atlas_dbt.fait_ventes v
JOIN atlas_dbt.dim_produit p
    ON v.id_produit = p.id_produit
GROUP BY p.id_produit, p.libelle
ORDER BY "Marge" DESC
LIMIT 10;
