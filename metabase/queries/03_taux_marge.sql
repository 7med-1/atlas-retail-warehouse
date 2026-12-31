-- Taux de marge
SELECT ROUND(
    SUM(marge) / NULLIF(SUM(chiffre_affaires), 0) * 100,
    2
) AS "Taux de marge"
FROM atlas_dbt.fait_ventes;
