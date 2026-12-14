<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Connexion | Opération Big Ben</title>
    <link rel="icon" type="image/png" href="/images/symbole_radioactif.webp" />
    <link rel="stylesheet" href="../assets/connexion.css">
    <script src="../assets/connexion.js" defer></script>
</head>
<body>
    <div id=central>
        <h1>Opération Big Ben</h1>
        <img src="/images/london_black_buildings.jpg" alt="london_black_buildings" width=200>
        <form id="form_connexion" method="POST" action="/views/jeu.php">
            <input id="nom_utilisateur" type="text" name="nom_utilisateur" placeholder="Nom d'utilisateur">
            <p id="message_erreur" style="color:red;" hidden></p>
            <button id="bouton_jouer" type="submit">Jouer</button>
        </form>

    </div>
</body>
</html>