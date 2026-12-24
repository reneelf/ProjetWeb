<?php
session_start();

//Si pas de connexion, l'utilisateur est renvoyé vers la page de connexion
if (empty($_SESSION['pseudo'])) {
    header('Location: /views/connexion.php');
    exit;
}
?>

<!DOCTYPE html>
<html lang="fr"><head><meta charset="UTF-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>Opération Big Ben</title>
<link rel="icon" type="image/png" href="/images/symbole_radioactif.webp" />
<link rel="stylesheet" href="https://unpkg.com/leaflet@1.9.4/dist/leaflet.css">
<link rel="stylesheet" href="/assets/jeu.css"></head>
<body>
<div id="app">
  <header>
    <b>Opération Big Ben</b>
    <span>⏱ {{ temps }} s</span>
    <label><input type="checkbox" v-model="triche" @change="toggleHeatmap"> Tricher (heatmap)</label>
  </header>
  <div id="map"></div>
  <aside id="inventaire">
    <h3>Inventaire</h3>
    <p v-if="!inventaire.length"><small>Vide</small></p>
    <button v-for="o in inventaire" :key="o.id" :class="{sel: selection === o.id}" @click="selection = (selection === o.id ? null : o.id)" :title="o.nom">
      <img :src="o.icone.url" width="32" height="32"> {{ o.nom }}
    </button>
  </aside>
  <div v-if="message" class="toast" @click="message = ''">{{ message }}</div>

  <!-- Fenêtres modales : intro / saisie du code / lecture du code / fin -->
  <div v-if="modal" class="modal"><div class="box">

    <template v-if="modal === 'intro'">
      <h2>Mission</h2>
      <p>Agent <?= htmlspecialchars($_SESSION['pseudo'] ?? '') ?>,<br>
        Une bombe nucléaire a été cachée à Londres. Vous devez impérativement trouver comment la désactiver! Vous devrez parcourir le monde pour le découvrir. Pour utiliser un objet de votre inventaire, cliquez dessus.</p>
      <button class="btn" @click="demarrer">Commencer</button>
    </template>

    <template v-if="modal === 'code'">
      <h2>{{ cible.nom }}</h2><p>{{ cible.indice }}</p>
      <input v-model="saisie" maxlength="4" inputmode="numeric" placeholder="0000" @keyup.enter="validerCode">
      <p v-if="erreurCode" class="err">Code incorrect.</p>
      <button class="btn" @click="validerCode">Valider</button> 
      <button class="btn" @click="modal = null">Annuler</button>
    </template>
    
    <template v-if="modal === 'lecture'">
      <h2>{{ cible.nom }}</h2>
      <p class="code">{{ cible.code }}</p>
      <button class="btn" @click="modal = null">Fermer</button>
    </template>

    <template v-if="modal === 'perdu'">
      <h2>BOOM !</h2><p>Mauvais fil. Londres est en cendres. Temps : {{ dureeJeu() }} s.</p>
      <a class="btn" href="/views/scores.php">Tableau des scores</a>
      <a class="btn" href="/views/connexion.php">Rejouer</a>
    </template>

    <template v-if="modal === 'gagne'">
      <h2>Bombe désamorcée !</h2>
      <p>Vous gagnez 100 000 000 €. Temps : {{ dureeJeu() }} s.</p>
      <button v-if="scoreFinal === null" class="btn" @click="envoyerScore">Enregistrer mon score</button>
      <div v-else>
        <p>Score : <b>{{ scoreFinal }}</b> points</p>
        <a class="btn" href="/views/scores.php">Tableau des scores</a>
      </div>
      <a class="btn" href="/views/connexion.php">Rejouer</a>
    </template>

    <template v-if="modal === 'temps'">
      <h2>BOOM !</h2>
      <p>Le temps est écoulé. Londres est en cendres.</p>
      <a class="btn" href="/views/scores.php">Tableau des scores</a>
      <a class="btn" href="/views/connexion.php">Rejouer</a>
    </template>

  </div></div>
</div>

<script src="https://unpkg.com/leaflet@1.9.4/dist/leaflet.js"></script>
<script src="https://unpkg.com/vue@3.5.13/dist/vue.global.prod.js"></script>
<script>
  const PSEUDO = <?= json_encode($_SESSION['pseudo'], JSON_HEX_TAG | JSON_HEX_AMP) ?>;
</script>
<script src="/assets/jeu.js"></script>

</body>
</html>
