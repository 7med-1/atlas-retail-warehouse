# Atlas input files

Use UTF-8 CSV files with a header row. Preserve the column order below. The loader reads only these filenames.

## magasins.csv

Comma separator, ISO opening dates.

```text
code_magasin,nom_magasin,ville,region,format,surface_m2,date_ouverture,latitude,longitude
```

## produits.csv

Comma separator, decimal point.

```text
code_produit,libelle,marque,code_famille,prix_achat_ht,prix_vente_ttc
```

## familles.csv

Semicolon separator.

```text
code_famille;famille;rayon
```

## clients.csv

Semicolon separator, DD/MM/YYYY dates.

```text
id_client;nom;prenom;sexe;date_naissance;ville;segment;date_inscription
```

## ventes_2024.csv

Semicolon separator, DD/MM/YYYY dates, decimal comma.

```text
num_ticket;date_vente;heure;code_magasin;code_produit;id_client;quantite;prix_unitaire;remise_pct
```

## ventes_2025.csv

Comma separator, YYYY-MM-DD dates, decimal point.

```text
num_ticket,date_vente,heure,code_magasin,code_produit,id_client,quantite,prix_unitaire,remise_pct
```
