<?php ob_start(); ?>
<h1>Saisie d'une tournée</h1>

<?php if ($erreur): ?><p><?= htmlspecialchars($erreur) ?></p><?php endif; ?>
<?php if ($succes): ?><p><?= htmlspecialchars($succes) ?></p><?php endif; ?>

<form action="/tournees" method="post">
  <p>Moto :
    <select name="moto_id" required>
      <?php foreach ($motos as $m){?><option value="<?= $m['id'] ?>"><?= htmlspecialchars($m['immatriculation']) ?></option><?php } ?>
    </select>
  </p>
  <p>Livreur :
    <select name="livreur_id" required>
      <?php foreach ($livreurs as $l) { ?><option value="<?= $l['id'] ?>"><?= htmlspecialchars($l['nom']) ?></option><?php } ?>
    </select>
  </p>
  <p>Dépôt de départ :
    <select name="depot_id" required>
      <?php foreach ($depots as $d) { ?><option value="<?= $d['id'] ?>"><?= htmlspecialchars($d['nom']) ?></option><?php } ?>
    </select>
  </p>
  <p>Zone de livraison :
    <select name="zone_id" required>
      <?php foreach ($zones as $z) { ?><option value="<?= $z['id'] ?>"><?= htmlspecialchars($z['nom']) ?></option><?php } ?>
    </select>
  </p>
  <p>Début : <input type="datetime-local" name="debut" required></p>
  <p>Fin : <input type="datetime-local" name="fin" required></p>
  <p>Recette : <input type="number" name="recette" min="0" step="0.01" required></p>
  <p>Carburant : <input type="number" name="carburant" min="0" step="0.01" required></p>
  <p><button type="submit">Enregistrer</button></p>
</form>
<?php $content = ob_get_clean(); include __DIR__ . '/layout.php'; ?>
