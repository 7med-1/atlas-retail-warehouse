-- Marge totale
SELECT ROUND(SUM(marge), 2) AS "Marge totale"
FROM atlas_dbt.fait_ventes;
