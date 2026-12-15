<?php
namespace App\Models;

use PDO;

class TourneeModel
{
    public function __construct(private PDO $db) {}

    public function listes(): array
    {
        return [
            'motos'    => $this->db->query('SELECT id, immatriculation FROM motos ORDER BY immatriculation')->fetchAll(),
            'livreurs' => $this->db->query('SELECT id, nom FROM livreurs ORDER BY nom')->fetchAll(),
            'depots'   => $this->db->query('SELECT id, nom FROM depots ORDER BY nom')->fetchAll(),
            'zones'    => $this->db->query('SELECT id, nom FROM zones ORDER BY nom')->fetchAll(),
        ];
    }

    public function chevauchement(int $moto, int $livreur, string $debut, string $fin): bool
    {
        $st = $this->db->prepare(
            'SELECT COUNT(*) FROM tournees
             WHERE debut < :fin AND fin > :debut
               AND ((livreur_id = :l AND moto_id <> :m) OR (moto_id = :m2 AND livreur_id <> :l2))'
        );
        $st->execute(['fin' => $fin, 'debut' => $debut, 'l' => $livreur, 'm' => $moto, 'm2' => $moto, 'l2' => $livreur]);
        return $st->fetchColumn() > 0;
    }

    public function ajouter(array $t): void
    {
        $this->db->prepare(
            'INSERT INTO tournees (moto_id, livreur_id, depot_id, zone_id, debut, fin, recette, carburant)
             VALUES (:moto, :livreur, :depot, :zone, :debut, :fin, :recette, :carburant)'
        )->execute($t);
    }
}
