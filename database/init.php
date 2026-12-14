<?php
// Recrée la base MySQL : php database/init.php
// Exécute create_tables.sql, puis insert_data.sql s'il existe (partie 2 du TODO).
$config = require __DIR__ . '/../app/config/config.php';

$pdo = new PDO(
    'mysql:host=' . $config['db_host'] . ';port=' . $config['db_port'] . ';charset=utf8mb4',
    $config['db_user'], $config['db_pass']
);
$pdo->setAttribute(PDO::ATTR_ERRMODE, PDO::ERRMODE_EXCEPTION);

// Exécute un script SQL en gérant DELIMITER comme le client mysql (nécessaire pour les triggers).
function executerScript(PDO $pdo, string $fichier): void
{
    $delim = ';';
    $buf = '';
    $lignes = preg_split('/\R/', file_get_contents($fichier));
    for ($i = 0; $i < count($lignes); $i++) {
        $ligne = $lignes[$i];
        if (preg_match('/^\s*DELIMITER\s+(\S+)\s*$/i', $ligne, $m)) { $delim = $m[1]; continue; }
        if (trim($buf) === '' && (trim($ligne) === '' || strpos(ltrim($ligne), '--') === 0)) { continue; }
        $buf .= $ligne . "\n";
        $fin = rtrim($buf);
        if (substr($fin, -strlen($delim)) === $delim) {
            $pdo->exec(substr($fin, 0, -strlen($delim)));
            $buf = '';
        }
    }
    if (trim($buf) !== '') { $pdo->exec($buf); }
}

executerScript($pdo, __DIR__ . '/create_tables.sql');
if (file_exists(__DIR__ . '/insert_data.sql')) {
    executerScript($pdo, __DIR__ . '/insert_data.sql');
}
echo "Base créée : " . $config['db_name'] . "\n";
