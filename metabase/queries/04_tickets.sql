-- Nombre de tickets
SELECT COUNT(DISTINCT num_ticket) AS "Tickets"
FROM atlas_dbt.fait_ventes;
