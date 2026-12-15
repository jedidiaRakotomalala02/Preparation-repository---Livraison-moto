<?php
use App\Controllers\HomeController;

// Page d'accueil : vérifie la connexion à la base et liste les tables
Flight::route('GET /', [HomeController::class, 'index']);





