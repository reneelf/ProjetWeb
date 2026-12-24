<?php
$link = pg_connect("host=db port=5432 dbname=mydb user=postgres password=postgres");
if (!$link) {
    die("Connexion à la base impossible.");
}

$result = pg_query(
    $link,
    "SELECT pseudo, score, duree, erreurs
     FROM score
     WHERE triche = FALSE
     ORDER BY score DESC
     LIMIT 10"
);
if (!$result) {
    die("Erreur de requête : " . htmlspecialchars(pg_last_error($link)));
}

$rows = pg_fetch_all($result, PGSQL_ASSOC) ?: [];   // pg_fetch_all renvoie false si vide
?>
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Scores</title>
    <link rel="icon" type="image/webp" href="/images/symbole_radioactif.webp">
    <link rel="stylesheet" href="/assets/scores.css">
</head>
<body>
    <h1><img src="/images/london_black_buildings_transparent.png" alt="london_black_buildings_transparent" width="200">Tableau des scores</h1>

    <?php if (empty($rows)): ?>
        <p>Aucun score enregistré pour le moment.</p>
    <?php else: ?>
        <table>
            <thead>
                <tr><th>#</th><th>Pseudo</th><th>Score</th><th>Durée (s)</th><th>Erreurs</th></tr>
            </thead>
            <tbody>
                <?php foreach ($rows as $i => $row): ?>
                    <tr>
                        <td><?= $i + 1 ?></td>
                        <td><?= htmlspecialchars($row['pseudo']) ?></td>
                        <td><?= (int) $row['score'] ?></td>
                        <td><?= (int) $row['duree'] ?></td>
                        <td><?= (int) $row['erreurs'] ?></td>
                    </tr>
                <?php endforeach; ?>
            </tbody>
        </table>
    <?php endif; ?>

    <p id="zone_centrale">
        <a class="btn" href="/views/connexion.php">Rejouer</a>
    </p>

</body>
</html>
<?php pg_close($link); ?>