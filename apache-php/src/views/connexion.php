<?php
session_start();

if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    $pseudo = trim($_POST['nom_utilisateur'] ?? '');

    if ($pseudo !== '' && mb_strlen($pseudo) <= 30) {
        $_SESSION['pseudo'] = $pseudo;
        $_SESSION['debut'] = time();   //chronométrer la partie
        header('Location: /views/jeu.php');
        exit;
    }
    $erreur = "Veuillez entrer un nom d'utilisateur valide.";
}
?>

<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Connexion | Opération Big Ben</title>
    <link rel="icon" type="image/png" href="/images/symbole_radioactif.webp" />
    <link rel="stylesheet" href="../assets/connexion.css">
    <link rel="stylesheet" href="../assets/jeu.css">
    <script src="../assets/connexion.js" defer></script>
</head>
<body>
    <div id=central>
        <h1>Opération Big Ben</h1>
        <img id='london' src="/images/london_black_buildings_transparent.png" alt="london_black_buildings_transparent" width=200>
        <form id="form_connexion" method="POST" action="">
            <input id="nom_utilisateur" type="text" name="nom_utilisateur" placeholder="Nom d'utilisateur">
            <p id="message_erreur" style="color:red;" hidden></p>
            <button id="bouton_jouer" class="btn" type="submit">Jouer</button>
            <a class="btn" href="/views/scores.php">Tableau des scores</a>
        </form>

    </div>
</body>
</html>