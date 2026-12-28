Opération Big Ben — escape game géographique

Vous êtes un agent du MI6, les agents secrets du Royaume-Uni. Le président des États-Unis a enclenché une bombe à Londres. Parcourez le monde, trouvez le code et la pince, puis coupez le bon fil.

-> Déploiement
docker compose up -d --build          # BDD initialisée automatiquement par db/init.sql
sh geoserver/setup.sh                 # crée workspace/couche/style heatmap dans GeoServer 
Windows (PowerShell) :
powershell -ExecutionPolicy Bypass -File geoserver\setup.ps1
'setup.sh' s'exécute sous Linux/macOS/Git Bash/WSL ; 'setup.ps1' est l'équivalent pour PowerShell. Sinon, on peut tout faire à la main dans l'interface GeoServer (workspace 'escape', store PostGIS 'db:5432/mydb', couche 'objet', style importé depuis 'geoserver/heatmap.sld').
- Jeu : http://localhost:1234 (Jouer → '/jeu') — GeoServer : http://localhost:8080/geoserver (admin/geoserver)
- Livrables : 'db/backup.sql' et 'geoserver-workspaces/' (voir « Sauvegarde » du starter kit, à régénérer après 'setup.sh') :
docker compose cp geoserver:/opt/geoserver/data_dir/workspaces/. ./geoserver-workspaces/
docker compose exec -t db pg_dump --inserts -U postgres -d mydb > ./db/backup.sql

Pour lancer le jeu: localhost:1234/connexion


-> Solution (ordre à suivre)
| # | Objet | Lieu | Action |
| 1 | Dossier secret américain (récupérable) | Washington D.C. | le ramasser |
| 2 | Pince coupante (récupérable) | Kinshasa | la ramasser |
| 3 | Espion chinois (bloqué par objet : le dossier secret américain) | Pékin | sélectionner le dossier, cliquer l'espion → libère la note |
| 4 | Note de l'espion (code) | Pékin (zoom ≥ 10) | affiche le code "1907" |
| 5 | Porte blindée (bloquée par code : note de l'espion) | Londres | saisir "1907" → libère la bombe |
| 6 | Bombe (bloquée par objet : pince coupante) | Londres | sélectionner la pince, cliquer → libère les 4 fils |
| 7 | Fils bleu / rouge / blanc / noir (finaux) | Londres (zoom ≥ 15) | couper noir = victoire ; bleu, blanc, rouge = explosion |

-> Choix techniques
La base de données — PostgreSQL + PostGIS. Le diagramme de classes est implémenté avec : 'objet' (héritage 'table unique' : une colonne 'type' + colonnes spécifiques, des 'CHECK' garantissent la cohérence ; plus simple et plus rapide qu'une table par classe pour 5 types quasi identiques), 'icone' (composition, table à part), 'geom geometry(Point,4326)' (Point), 'liberation' (un objet peut libérer N objets : la bombe libère 4 fils). 'score' stocke le Hall of fame. 
Pour ajouter des objets = ajouter des lignes SQL, sans toucher au code.
Écart au modèle : un type 'final' (objet final = les fils) avec booléen 'piege'.

L'API (FlightPHP, JSON) — 'GET /api/objets' (départ), 'GET /api/objets/N' ou '?id=N', 'POST /api/objets/N/debloquer', 'GET/POST /api/scores'. PDO + requêtes préparées (anti-injection). Géométrie renvoyée en '{lat, lng}' (via `ST_Y/ST_X`) plutôt qu'en GeoJSON : Leaflet attend '[lat, lng]' alors que GeoJSON est '[lng, lat]', source classique d'erreurs, et on n'a que des points. Nombres castés ('int'/'float') pour éviter les chaînes. Jointures 'objet'/'icone'/'objet' avec alias ('id', 'nom') pour éviter les collisions. La validation (code, objet requis, fil piégé) est faite du côté du serveur : le code d'un objet n'est exposé que par l'objet de type code, et l'objet libéré n'est jamais connu du client avant validation.

La carte : on a choisi Leaflet plutôt qu'OpenLayers car on a une API simple et légère, qui est suffisante pour des marqueurs, une couche de tuiles et une couche WMS ; même si OpenLayers est plus puissant (projections, vectoriel), c'est inutilement lourd ici. Pour le fond OpenStreetMap. La carte est créée dans 'mounted', et les marqueurs sont stockés hors de 'data' (non réactifs) car Leaflet ne fonctionne pas avec les Proxy de Vue.

La Heatmap — couche 'escape:objet' (WMS GeoServer) avec style SLD 'vec:Heatmap' ('geoserver/heatmap.sld', rayon 60 px). Elle contient tous les objets, y compris les cachés. On appuie sur la case « Tricher » pour l'afficher.

Le score — 1000 × (500 − durée) ÷ 500  (−  100 × (mauvais fils))  (−  250 si la heatmap est utilisée). Calculé côté serveur à partir de la durée, des erreurs et de la triche envoyées. Le score n'est enregistré qu'en cas de victoire. Le Hall of fame représente le top 10 des meilleurs scores, généré en PHP au chargement de l'accueil.

Les limites connues
Le client envoie sa durée et ses erreurs (pas de session serveur) : un joueur motivé peut tricher sur son score. C'est acceptable à notre niveau.
