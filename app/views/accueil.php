<?php ob_start(); ?>
<h1>Coopérative de livraison à moto</h1>
<p>Antananarivo — PHP Flight MVC + MySQL.</p>
<?php if ($erreur !== null): ?>
<p class="err">Connexion à la base impossible : <?= htmlspecialchars($erreur) ?><br>
Lancer <code>php database/init.php</code> puis recharger la page.</p>
<?php elseif (empty($tables)): ?>
<p class="err">Base connectée mais vide. Lancer <code>php database/init.php</code>.</p>
<?php else: ?>
<p class="ok">Connexion à la base : OK (<?= count($tables) ?> tables)</p>
<table>
<tr><th>Table</th><th>Lignes</th></tr>
<?php foreach ($tables as $t): ?>
<tr><td><?= htmlspecialchars($t['nom']) ?></td><td><?= $t['lignes'] ?></td></tr>
<?php endforeach; ?>
</table>
<?php endif; ?>
<?php $content = ob_get_clean(); include __DIR__ . '/layout.php'; ?>
