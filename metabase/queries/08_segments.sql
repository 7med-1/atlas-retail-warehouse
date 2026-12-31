-- CA par segment client
SELECT
    c.segment,
    ROUND(SUM(v.chiffre_affaires), 2) AS "CA"
FROM atlas_dbt.fait_ventes v
JOIN atlas_dbt.dim_client c
    ON v.id_client = c.id_client
GROUP BY c.segment
ORDER BY "CA" DESC;
