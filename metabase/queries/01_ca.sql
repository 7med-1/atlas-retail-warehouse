-- Chiffre d'affaires
SELECT
    ROUND(SUM(chiffre_affaires), 2) AS "Chiffre d'affaires"
FROM atlas_dbt.fait_ventes;
