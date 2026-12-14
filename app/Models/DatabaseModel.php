<?php
namespace App\Models;

use PDO;

/** Test de connexion MySQL : liste les tables de la base avec leur nombre de lignes. */
class DatabaseModel
{
    public function __construct(private PDO $db) {}

    public function tables(): array
    {
        $noms = $this->db->query(
            "SELECT table_name FROM information_schema.tables
             WHERE table_schema = DATABASE() AND table_type = 'BASE TABLE' ORDER BY table_name"
        )->fetchAll(PDO::FETCH_COLUMN);

        $res = [];
        foreach ($noms as $nom) {
            $res[] = [
                'nom'    => $nom,
                'lignes' => (int) $this->db->query('SELECT COUNT(*) FROM `' . $nom . '`')->fetchColumn(),
            ];
        }
        return $res;
    }
}
