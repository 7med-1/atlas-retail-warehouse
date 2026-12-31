-- Évolution mensuelle du chiffre d'affaires
SELECT
    LPAD(d.mois::text, 2, '0')
        || ' - ' || d.nom_mois AS "Mois",

    ROUND(SUM(
        CASE WHEN d.annee = 2024
        THEN v.chiffre_affaires ELSE 0 END
    ), 2) AS "CA 2024",

    ROUND(SUM(
        CASE WHEN d.annee = 2025
        THEN v.chiffre_affaires ELSE 0 END
    ), 2) AS "CA 2025"

FROM atlas_dbt.fait_ventes v

JOIN atlas_dbt.dim_date d
    ON v.id_date = d.id_date

GROUP BY d.mois, d.nom_mois
ORDER BY d.mois;
