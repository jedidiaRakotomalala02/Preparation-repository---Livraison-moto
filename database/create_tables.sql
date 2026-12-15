
CREATE DATABASE IF NOT EXISTS cooperative_moto CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE cooperative_moto;

DROP TABLE IF EXISTS parametres_salaire;
DROP TABLE IF EXISTS versement_minimum;
DROP TABLE IF EXISTS pannes;
DROP TABLE IF EXISTS tournees;
DROP TABLE IF EXISTS distances;
DROP TABLE IF EXISTS zones;
DROP TABLE IF EXISTS depots;
DROP TABLE IF EXISTS livreurs;
DROP TABLE IF EXISTS motos;

CREATE TABLE motos (
  id INT AUTO_INCREMENT PRIMARY KEY,
  immatriculation VARCHAR(20) NOT NULL UNIQUE
);

CREATE TABLE livreurs (
  id INT AUTO_INCREMENT PRIMARY KEY,
  nom VARCHAR(100) NOT NULL
);

CREATE TABLE depots (
  id INT AUTO_INCREMENT PRIMARY KEY,
  nom VARCHAR(100) NOT NULL UNIQUE
);

CREATE TABLE zones (
  id INT AUTO_INCREMENT PRIMARY KEY,
  nom VARCHAR(100) NOT NULL UNIQUE
);


CREATE TABLE distances (
  depot_id INT NOT NULL,
  zone_id  INT NOT NULL,
  km DECIMAL(6,2) NOT NULL,
  PRIMARY KEY (depot_id, zone_id),
  FOREIGN KEY (depot_id) REFERENCES depots(id),
  FOREIGN KEY (zone_id)  REFERENCES zones(id),
  CHECK (km > 0)
);

CREATE TABLE tournees (
  id INT AUTO_INCREMENT PRIMARY KEY,
  moto_id    INT NOT NULL,
  livreur_id INT NOT NULL,
  depot_id   INT NOT NULL,
  zone_id    INT NOT NULL,
  debut DATETIME NOT NULL,
  fin   DATETIME NOT NULL,
  recette   DECIMAL(12,2) NOT NULL,   
  carburant DECIMAL(12,2) NOT NULL,
  FOREIGN KEY (moto_id)    REFERENCES motos(id),
  FOREIGN KEY (livreur_id) REFERENCES livreurs(id),
  FOREIGN KEY (depot_id, zone_id) REFERENCES distances(depot_id, zone_id),
  CHECK (fin > debut),
  CHECK (recette >= 0),
  CHECK (carburant >= 0),
  INDEX idx_tournees_debut (debut),
  INDEX idx_tournees_moto (moto_id, debut),
  INDEX idx_tournees_livreur (livreur_id, debut)
);

CREATE TABLE pannes (
  id INT AUTO_INCREMENT PRIMARY KEY,
  moto_id INT NOT NULL,
  date_debut DATE NOT NULL,
  date_fin   DATE NOT NULL,
  FOREIGN KEY (moto_id) REFERENCES motos(id),
  CHECK (date_fin >= date_debut),
  INDEX idx_pannes_moto (moto_id, date_debut)
);

CREATE TABLE versement_minimum (
  id INT AUTO_INCREMENT PRIMARY KEY,
  moto_id INT NOT NULL,
  montant DECIMAL(12,2) NOT NULL,
  date_effet DATE NOT NULL,
  FOREIGN KEY (moto_id) REFERENCES motos(id),
  UNIQUE (moto_id, date_effet),
  CHECK (montant >= 0)
);

CREATE TABLE parametres_salaire (
  id INT AUTO_INCREMENT PRIMARY KEY,
  taux_haut DECIMAL(5,2) NOT NULL,   -- % si versement >= minimum (25)
  taux_bas  DECIMAL(5,2) NOT NULL,   -- % si versement <  minimum (8)
  date_effet DATE NOT NULL UNIQUE,
  CHECK (taux_haut BETWEEN 0 AND 100),
  CHECK (taux_bas  BETWEEN 0 AND 100)
);
