# Conception de la base de données

Schéma conceptuel : `docs/mcd.png` (source `mcd.dot`, versions `mcd.svg` et `mcd.pdf`).
Script de création : `database/create_tables.sql` (MySQL 8, base `cooperative_moto`).

## Règles de gestion

1. Une coopérative possède plusieurs motos et plusieurs livreurs.
2. Un livreur peut changer de moto d'un jour à l'autre, mais jamais en cours de tournée : une tournée a une seule moto et un seul livreur.
3. Un jour donné, une moto est conduite par un seul livreur et un livreur utilise une seule moto (le versement d'un livreur = total des recettes de **sa moto** pour la journée). Appliqué par les triggers `trg_tournees_jour_*`.
4. Deux tournées de la même moto, ou du même livreur, ne se chevauchent pas dans le temps (triggers `trg_tournees_chevauchement_*`).
5. Une tournée = un ALLER (dépôt de départ → zone de livraison) puis le RETOUR au dépôt. Sa fin est postérieure à son début.
6. La distance en km est connue à l'avance pour chaque couple (dépôt de départ, zone de livraison). On la compte pour la tournée complète (aller + retour) : **hypothèse à confirmer avec l'enseignant**.
7. Chaque tournée enregistre : début, fin (date + heure), recette (frais de livraison encaissés), carburant. Bénéfice = recette − carburant.
8. Une panne est une période (date de début, date de fin incluses) pour une moto ; elle peut chevaucher deux mois. Deux pannes d'une même moto ne se chevauchent pas (triggers `trg_pannes_chevauchement_*`).
9. Une moto doit travailler 25 jours par mois (base du taux de pannes).
10. Un versement minimum est défini par moto. Le livreur gagne 25 % du versement s'il est ≥ au minimum, 8 % sinon.
11. Les paramètres du salaire (versement minimum par moto, pourcentages) sont historisés avec une date d'effet : on ne modifie jamais une ligne, on en ajoute une nouvelle. Le paramètre applicable un jour J est celui dont la date d'effet est la plus récente ≤ J, donc les anciens salaires restent corrects.

## Modèle logique de données (MLD)

Clé primaire soulignée en texte par `PK`, clé étrangère par `FK`.

| Table | Colonnes |
|---|---|
| `motos` | **PK** `id`, `immatriculation` (unique) |
| `livreurs` | **PK** `id`, `nom` |
| `depots` | **PK** `id`, `nom` (unique) |
| `zones` | **PK** `id`, `nom` (unique) |
| `distances` | **PK** (`depot_id` FK→depots, `zone_id` FK→zones), `km` (> 0) |
| `tournees` | **PK** `id`, `moto_id` FK→motos, `livreur_id` FK→livreurs, (`depot_id`, `zone_id`) FK→distances, `debut`, `fin`, `recette` (≥ 0), `carburant` (≥ 0) |
| `pannes` | **PK** `id`, `moto_id` FK→motos, `date_debut`, `date_fin` |
| `versement_minimum` | **PK** `id`, `moto_id` FK→motos, `montant` (≥ 0), `date_effet` ; unique (`moto_id`, `date_effet`) |
| `parametres_salaire` | **PK** `id`, `taux_haut`, `taux_bas` (0 à 100), `date_effet` (unique) |

Choix de passage MCD → MLD :
- Chaque association (1,1)–(0,n) devient une clé étrangère dans la table côté (1,1).
- `DISTANCE` (association (0,n)–(0,n) porteuse de `km`) devient la table `distances` ; la clé étrangère composite de `tournees` vers `distances` garantit qu'on ne saisit que des couples dépôt/zone dont la distance est connue.
- `PARAMETRES_SALAIRE` n'a pas d'association : ses taux valent pour toute la coopérative.

Types : `DATE` pour les pannes et les dates d'effet, `DATETIME` pour le début et la fin des tournées, `DECIMAL` pour les montants, les km et les pourcentages. Les `CHECK` ne sont appliqués qu'à partir de MySQL 8.0.16.
