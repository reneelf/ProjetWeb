<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Scores</title>
    <link rel="icon" type="image/png" href="/images/symbole_radioactif.webp" />
    <link rel="stylesheet" href="../assets/connexion.css">
</head>
<body>
    <?php
    $link = pg_connect("host=db port=5432 dbname=mydb user=postgres password=postgres");

    $result = pg_query($link, "SELECT * FROM scores");

    foreach ($results as $result) {
    echo $result;
    }
    ?>
</body>
</html>