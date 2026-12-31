-- Panier moyen
SELECT ROUND(
    SUM(chiffre_affaires) /
    NULLIF(COUNT(DISTINCT num_ticket), 0),
    2
) AS "Panier moyen"
FROM atlas_dbt.fait_ventes;
