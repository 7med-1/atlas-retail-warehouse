-- Taux de marge par rayon
SELECT
    p.rayon,
    ROUND(
        SUM(v.marge) /
        NULLIF(SUM(v.chiffre_affaires), 0) * 100,
        2
    ) AS "Taux de marge"
FROM atlas_dbt.fait_ventes v
JOIN atlas_dbt.dim_produit p
    ON v.id_produit = p.id_produit
GROUP BY p.rayon
ORDER BY "Taux de marge" DESC;
