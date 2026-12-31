-- CA par région
SELECT
    m.region,
    ROUND(SUM(v.chiffre_affaires), 2) AS "CA"
FROM atlas_dbt.fait_ventes v
JOIN atlas_dbt.dim_magasin m
    ON v.id_magasin = m.id_magasin
GROUP BY m.region
ORDER BY "CA" DESC;
