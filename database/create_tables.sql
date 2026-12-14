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
) ENGINE=InnoDB;

CREATE TABLE livreurs (
  id INT AUTO_INCREMENT PRIMARY KEY,
  nom VARCHAR(100) NOT NULL
) ENGINE=InnoDB;

CREATE TABLE depots (
  id INT AUTO_INCREMENT PRIMARY KEY,
  nom VARCHAR(100) NOT NULL UNIQUE
) ENGINE=InnoDB;

CREATE TABLE zones (
  id INT AUTO_INCREMENT PRIMARY KEY,
  nom VARCHAR(100) NOT NULL UNIQUE
) ENGINE=InnoDB;

CREATE TABLE distances (
  depot_id INT NOT NULL,
  zone_id  INT NOT NULL,
  km DECIMAL(6,2) NOT NULL,
  PRIMARY KEY (depot_id, zone_id),
  FOREIGN KEY (depot_id) REFERENCES depots(id),
  FOREIGN KEY (zone_id)  REFERENCES zones(id),
  CHECK (km > 0)
) ENGINE=InnoDB;

.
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
) ENGINE=InnoDB;

DELIMITER $$

CREATE TRIGGER trg_tournees_jour_ins BEFORE INSERT ON tournees FOR EACH ROW
BEGIN
  IF EXISTS (
    SELECT 1 FROM tournees t
    WHERE t.debut >= DATE(NEW.debut) AND t.debut < DATE(NEW.debut) + INTERVAL 1 DAY
      AND ((t.livreur_id = NEW.livreur_id AND t.moto_id <> NEW.moto_id)
        OR (t.moto_id = NEW.moto_id AND t.livreur_id <> NEW.livreur_id))
  ) THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Un jour donné : une moto = un livreur et un livreur = une moto';
  END IF;
END$$

CREATE TRIGGER trg_tournees_jour_upd BEFORE UPDATE ON tournees FOR EACH ROW
BEGIN
  IF EXISTS (
    SELECT 1 FROM tournees t
    WHERE t.id <> NEW.id
      AND t.debut >= DATE(NEW.debut) AND t.debut < DATE(NEW.debut) + INTERVAL 1 DAY
      AND ((t.livreur_id = NEW.livreur_id AND t.moto_id <> NEW.moto_id)
        OR (t.moto_id = NEW.moto_id AND t.livreur_id <> NEW.livreur_id))
  ) THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Un jour donné : une moto = un livreur et un livreur = une moto';
  END IF;
END$$

CREATE TRIGGER trg_tournees_chevauchement_ins BEFORE INSERT ON tournees FOR EACH ROW
BEGIN
  IF EXISTS (
    SELECT 1 FROM tournees t
    WHERE (t.moto_id = NEW.moto_id OR t.livreur_id = NEW.livreur_id)
      AND NEW.debut < t.fin AND NEW.fin > t.debut
  ) THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Tournée en chevauchement avec une autre tournée de cette moto ou de ce livreur';
  END IF;
END$$

CREATE TRIGGER trg_tournees_chevauchement_upd BEFORE UPDATE ON tournees FOR EACH ROW
BEGIN
  IF EXISTS (
    SELECT 1 FROM tournees t
    WHERE t.id <> NEW.id AND (t.moto_id = NEW.moto_id OR t.livreur_id = NEW.livreur_id)
      AND NEW.debut < t.fin AND NEW.fin > t.debut
  ) THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Tournée en chevauchement avec une autre tournée de cette moto ou de ce livreur';
  END IF;
END$$

DELIMITER ;

CREATE TABLE pannes (
  id INT AUTO_INCREMENT PRIMARY KEY,
  moto_id INT NOT NULL,
  date_debut DATE NOT NULL,
  date_fin   DATE NOT NULL,
  FOREIGN KEY (moto_id) REFERENCES motos(id),
  CHECK (date_fin >= date_debut),
  INDEX idx_pannes_moto (moto_id, date_debut)
) ENGINE=InnoDB;

DELIMITER $$

CREATE TRIGGER trg_pannes_chevauchement_ins BEFORE INSERT ON pannes FOR EACH ROW
BEGIN
  IF EXISTS (
    SELECT 1 FROM pannes p
    WHERE p.moto_id = NEW.moto_id AND NEW.date_debut <= p.date_fin AND NEW.date_fin >= p.date_debut
  ) THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Cette moto a déjà une panne sur cette période';
  END IF;
END$$

CREATE TRIGGER trg_pannes_chevauchement_upd BEFORE UPDATE ON pannes FOR EACH ROW
BEGIN
  IF EXISTS (
    SELECT 1 FROM pannes p
    WHERE p.id <> NEW.id AND p.moto_id = NEW.moto_id
      AND NEW.date_debut <= p.date_fin AND NEW.date_fin >= p.date_debut
  ) THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Cette moto a déjà une panne sur cette période';
  END IF;
END$$

DELIMITER ;

CREATE TABLE versement_minimum (
  id INT AUTO_INCREMENT PRIMARY KEY,
  moto_id INT NOT NULL,
  montant DECIMAL(12,2) NOT NULL,
  date_effet DATE NOT NULL,
  FOREIGN KEY (moto_id) REFERENCES motos(id),
  UNIQUE (moto_id, date_effet),
  CHECK (montant >= 0)
) ENGINE=InnoDB;

CREATE TABLE parametres_salaire (
  id INT AUTO_INCREMENT PRIMARY KEY,
  taux_haut DECIMAL(5,2) NOT NULL,   
  taux_bas  DECIMAL(5,2) NOT NULL,  
  date_effet DATE NOT NULL UNIQUE,
  CHECK (taux_haut BETWEEN 0 AND 100),
  CHECK (taux_bas  BETWEEN 0 AND 100)
) ENGINE=InnoDB;
