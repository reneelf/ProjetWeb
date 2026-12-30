Opération Big Ben — escape game géographique

Vous êtes un agent du MI6, les agents secrets du Royaume-Uni. Le président des États-Unis a enclenché une bombe à Londres. Parcourez le monde, trouvez le code et la pince, puis coupez le bon fil.


----Installation et déploiement----

1. Lancer docker : docker compose up -d --build
2. Lancer le géoserveur :  
	- Pour Windows : powershell -ExecutionPolicy Bypass -File geoserver\setup.ps1
	- Pour Linux et Mac : sh geoserver/setup.sh
3. Lancer le jeux avec l'URL suivante : "http://localhost:1234/connexion"


----Solution----

Dans l'ordre, il faut :
- Cliquer sur la porte qui se situe à Londres.
- Interagir avec l'espion chinois à Pékin : il vous demande des informations confidentielles sur les Etats-Unis en échange de ses informations
- Aller chercher un dossier secret à Washington (l'ajouter à l'inventaire)
- Retourner voir l'espion à Pékin. Cliquer sur le dossier dans l'inventaire puis sur l'espion sur la carte pour lui donner. Il nous donne une note.
- La note de l'espion est un objet sur la carte qui apparaît quand il s'en va. Elle comporte un code à quatre chiffres.
- Retourner à Londres pour entrer le code à quatre chiffres. Cela débloque la porte.
- La bombe apparaît. Pour la désamorcer il faut une pince coupante spéciale.
- Récupérer la pince à Kinshasa en RDC.
- Cliquer sur la pince dans l'inventaire puis sur la bombe sur la carte pour tenter de la désamorcer.
- Vous devez cliquer sur un fil parmi les quatre qui apparaissent. Seul un fil désamorce la bombe (le noir), les autres la lancent.

Pour résumer, voici tous nos objets :
| # | Objet | Lieu | Action |
| 1 | Dossier secret américain (récupérable) | Washington D.C. | le ramasser |
| 2 | Pince coupante (récupérable) | Kinshasa | la ramasser |
| 3 | Espion chinois (bloqué par objet : le dossier secret américain) | Pékin | sélectionner le dossier, cliquer l'espion → libère la note |
| 4 | Note de l'espion (code) | Pékin (zoom ≥ 10) | affiche le code "1907" |
| 5 | Porte blindée (bloquée par code : note de l'espion) | Londres | saisir "1907" → libère la bombe |
| 6 | Bombe (bloquée par objet : pince coupante) | Londres | sélectionner la pince, cliquer → libère les 4 fils |
| 7 | Fils bleu / rouge / blanc / noir (finaux) | Londres (zoom ≥ 15) | couper noir = victoire ; bleu, blanc, rouge = explosion |


----Choix techniques---- 

Toutes les données du jeu sont stockées dans une base PostgreSQL/PostGIS, dans une table « objet » (contenant le type d'objet, sa position sur la carte et son zoom minimum), dans « icone » (contenant les images), dans « liberation » (indiquant qui a libéré quoi) et dans « score ». Pour créer un nouvel objet, il suffit donc d'insérer une ligne dans la table, sans modifier le code. 

Une API en FlightPHP sert d'interface avec la base: elle fournit des données JSON (objets, libérations, scores) et utilise des requêtes préparées pour empêcher les injections SQL. Elle délivre la position sous la forme {lat, lng} (l'ordre qu'attend Leaflet, et mieux que le format GeoJSON pour des points), et non en GeoJSON. Le serveur, et non le navigateur, contrôle le code, l'objet et la bande utilisés, afin d'empêcher un joueur de tricher.


La carte : on a choisi Leaflet plutôt qu'OpenLayers car on voulait une API simple et légère qui soit suffisante pour des marqueurs. Bien que OpenLayers soit plus puissant, c'est inutilement lourd ici. On utilise un fond de carte OpenStreetMap. La carte est créée dans 'mounted', et les marqueurs sont stockés hors de 'data' (non réactifs) car Leaflet ne fonctionne pas avec les Proxy de Vue.

La Heatmap — couche 'escape:objet' (WMS GeoServer) avec style SLD 'vec:Heatmap' ('geoserver/heatmap.sld', rayon 60 px). Elle contient tous les objets, dont les cachés. On appuie sur la case « Tricher » pour l'afficher.

Le score — 1000 × (500 − durée) ÷ 500  (−  100 × (mauvais fils))  (−  250 si la heatmap est utilisée). Calculé côté serveur à partir de la durée, des erreurs et de la triche envoyées. Le score n'est enregistré qu'en cas de victoire. Le Hall of fame représente le top 10 des meilleurs scores, généré en PHP au chargement de l'accueil.


----Limites connues----
Le client envoie sa durée et ses erreurs (pas de session serveur) : un joueur motivé peut tricher sur son score. C'est acceptable à notre niveau.
