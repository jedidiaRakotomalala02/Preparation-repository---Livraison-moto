USE cooperative_moto;

-- 1. Liste par jour des motos et du livreur correspondant
SELECT DATE(t.debut) AS jour, m.immatriculation AS moto, l.nom AS livreur
FROM tournees t
JOIN motos m ON m.id = t.moto_id
JOIN livreurs l ON l.id = t.livreur_id
GROUP BY jour, m.id, l.id
ORDER BY jour, m.immatriculation;

-- 1.a  kilomètres effectués
SELECT DATE(t.debut) AS jour, m.immatriculation AS moto, l.nom AS livreur,
       SUM(d.km) AS km
FROM tournees t
JOIN motos m ON m.id = t.moto_id
JOIN livreurs l ON l.id = t.livreur_id
JOIN distances d ON d.depot_id = t.depot_id AND d.zone_id = t.zone_id
GROUP BY jour, m.id, l.id
ORDER BY jour, m.immatriculation;

-- 1.b  montant recette
SELECT DATE(t.debut) AS jour, m.immatriculation AS moto, l.nom AS livreur,
       SUM(d.km) AS km, SUM(t.recette) AS recette
FROM tournees t
JOIN motos m ON m.id = t.moto_id
JOIN livreurs l ON l.id = t.livreur_id
JOIN distances d ON d.depot_id = t.depot_id AND d.zone_id = t.zone_id
GROUP BY jour, m.id, l.id
ORDER BY jour, m.immatriculation;

-- 1.c  montant carburant
SELECT DATE(t.debut) AS jour, m.immatriculation AS moto, l.nom AS livreur,
       SUM(d.km) AS km, SUM(t.recette) AS recette, SUM(t.carburant) AS carburant
FROM tournees t
JOIN motos m ON m.id = t.moto_id
JOIN livreurs l ON l.id = t.livreur_id
JOIN distances d ON d.depot_id = t.depot_id AND d.zone_id = t.zone_id
GROUP BY jour, m.id, l.id
ORDER BY jour, m.immatriculation;

-- 2. Bénéfice total par moto 
SELECT m.immatriculation AS moto, SUM(t.recette - t.carburant) AS benefice
FROM motos m
LEFT JOIN tournees t ON t.moto_id = m.id
GROUP BY m.id
ORDER BY benefice DESC;

-- 3. Bénéfice total par jour
SELECT DATE(debut) AS jour, SUM(recette - carburant) AS benefice
FROM tournees
GROUP BY jour
ORDER BY jour;

-- 4. Tournées les plus rentables par jour 
SELECT DATE(t.debut) AS jour, t.id AS tournee, m.immatriculation AS moto, l.nom AS livreur,
       t.recette - t.carburant AS benefice
FROM tournees t
JOIN motos m ON m.id = t.moto_id
JOIN livreurs l ON l.id = t.livreur_id
WHERE t.recette - t.carburant = (
    SELECT MAX(t2.recette - t2.carburant) FROM tournees t2 WHERE DATE(t2.debut) = DATE(t.debut)
)
ORDER BY jour;
