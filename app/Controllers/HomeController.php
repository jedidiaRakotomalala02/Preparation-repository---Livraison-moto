<?php
namespace App\Controllers;

use App\Models\DatabaseModel;
use Flight;

class HomeController
{
    public function index(): void
    {
        try {
            $tables = (new DatabaseModel(Flight::db()))->tables();
            $erreur = null;
        } catch (\Throwable $e) {
            $tables = [];
            $erreur = $e->getMessage();
        }
        Flight::render('accueil', ['tables' => $tables, 'erreur' => $erreur]);
    }
}
