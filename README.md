# Coopérative de livraison à moto — PHP Flight MVC + MySQL

TP Préparation Examen (décembre 2026). État : parties 0 (Préparation), 1 (Conception de la base) et 2 (Jeu de données) du `TODO.md`.

## Lancer
```bash
composer install          # inutile si vendor/ est présent
# adapter app/config/config.php (hôte, utilisateur, mot de passe MySQL)
php database/init.php     # crée la base cooperative_moto à partir de database/create_tables.sql
# ou : mysql -u root -p < database/create_tables.sql puis < database/insert_data.sql
php -S localhost:8000 -t public
```
La page d'accueil (http://localhost:8000) affiche l'état de la connexion à la base et la liste des tables.

## Structure
- `public/index.php` : point d'entrée Flight (connexion PDO MySQL `Flight::db()`, vues)
- `app/config/` : `config.php` (accès MySQL, dossier des vues), `routes.php`
- `app/Controllers/`, `app/Models/`, `app/views/`, `app/Middlewares/` : MVC (namespace `App\`)
- `database/create_tables.sql` : schéma ; `insert_data.sql` : jeu de données de test ; `init.php` : recrée la base ; `requetes/` : réservé aux requêtes (partie 4)
- `docs/` : règles de gestion, MLD (`conception.md`) et MCD (`mcd.png`, `mcd.pdf`)

## Équipe
Répartition du travail, identifiants de test : à compléter (partie 8 du TODO).
