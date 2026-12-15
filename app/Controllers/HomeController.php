<?php
namespace App\Controllers;

use App\Models\TourneeModel;
use Flight;

class HomeController
{
    public function index(): void
    {
        $this->afficher(null, isset($_GET['ok']) ? 'Tournée enregistrée.' : null);
    }

    public function save(): void
    {
        $d = Flight::request()->data;
        $moto    = (int) $d['moto_id'];
        $livreur = (int) $d['livreur_id'];
        $debut   = (string) $d['debut'];
        $fin     = (string) $d['fin'];
        $recette = $d['recette'];
        $carb    = $d['carburant'];

        $erreur = null;
        if (!$moto || !$livreur || !(int) $d['depot_id'] || !(int) $d['zone_id'] || $debut === '' || $fin === '') {
            $erreur = 'Tous les champs sont obligatoires.';
        } elseif (!is_numeric($recette) || !is_numeric($carb) || $recette < 0 || $carb < 0) {
            $erreur = 'Recette et carburant doivent être des montants positifs.';
        } elseif (strtotime($fin) <= strtotime($debut)) {
            $erreur = 'La fin doit être postérieure au début.';
        } else {
            $model = new TourneeModel(Flight::db());
            if ($model->chevauchement($moto, $livreur, $debut, $fin)) {
                $erreur = 'Un livreur ne peut pas changer de moto en cours de tournée.';
            } else {
                try {
                    $model->ajouter([
                        'moto' => $moto, 'livreur' => $livreur,
                        'depot' => (int) $d['depot_id'], 'zone' => (int) $d['zone_id'],
                        'debut' => $debut, 'fin' => $fin,
                        'recette' => $recette, 'carburant' => $carb,
                    ]);
                    Flight::redirect('/?ok=1');
                    return;
                } catch (\PDOException $e) {
                    $erreur = 'Enregistrement impossible : couple dépôt/zone sans distance définie.';
                }
            }
        }
        $this->afficher($erreur, null);
    }

    private function afficher(?string $erreur, ?string $succes): void
    {
        $listes = (new TourneeModel(Flight::db()))->listes();
        Flight::render('accueil', $listes + ['erreur' => $erreur, 'succes' => $succes]);
    }
}
