# 💣 Opération Big Ben — escape game géographique

Vous êtes un agent du MI6. Le président des États-Unis a posé une bombe à Londres. Parcourez le monde, trouvez le code et la pince, puis coupez le bon fil.

## Déploiement
```sh
docker compose up -d --build          # BDD initialisée automatiquement par db/init.sql
sh geoserver/setup.sh                 # crée workspace/couche/style heatmap dans GeoServer (attendre ~1 min le démarrage)
# Windows (PowerShell) :
powershell -ExecutionPolicy Bypass -File geoserver\setup.ps1
```
`setup.sh` s'exécute sous Linux/macOS/Git Bash/WSL ; `setup.ps1` est l'équivalent pour PowerShell. Sinon, tout peut se faire à la main dans l'interface GeoServer (workspace `escape`, store PostGIS `db:5432/mydb`, couche `objet`, style importé depuis `geoserver/heatmap.sld`).
- Jeu : http://localhost:1234 (Jouer → `/jeu`) — GeoServer : http://localhost:8080/geoserver (admin/geoserver)
- Livrables : `db/backup.sql` et `geoserver-workspaces/` (voir « Sauvegarde » du starter kit, à régénérer après `setup.sh`) :
```sh
docker compose cp geoserver:/opt/geoserver/data_dir/workspaces/. ./geoserver-workspaces/
docker compose exec -t db pg_dump --inserts -U postgres -d mydb > ./db/backup.sql
```

## Solution (ordre à suivre)
| # | Objet | Lieu | Action |
|---|---|---|---|
| 1 | Dossier secret américain (récupérable) | Washington D.C. | le ramasser |
| 2 | Pince coupante (récupérable) | Kinshasa | la ramasser |
| 3 | Espion chinois (bloqué par objet) | Pékin | sélectionner le dossier, cliquer l'espion → libère la note |
| 4 | Note de l'espion (code) | Pékin (zoom ≥ 10) | affiche le code **1907** |
| 5 | Porte blindée (bloquée par code) | Londres | saisir **1907** → libère la bombe |
| 6 | Bombe (bloquée par objet) | Londres | sélectionner la pince, cliquer → libère les 4 fils |
| 7 | Fils bleu / rouge / blanc / noir (finaux) | Londres (zoom ≥ 15) | couper bleu, rouge ou blanc = victoire ; **noir = explosion** |

## Choix techniques
**Base de données** — PostgreSQL + PostGIS. Le diagramme de classes est implémenté avec : `objet` (héritage « table unique » : une colonne `type` + colonnes spécifiques, des `CHECK` garantissent la cohérence ; plus simple et plus rapide qu'une table par classe pour 5 types quasi identiques), `icone` (composition, table à part), `geom geometry(Point,4326)` (Point), `liberation` (un objet peut libérer N objets : la bombe libère 4 fils). `score` stocke le Hall of fame. Ajouter des objets = ajouter des lignes SQL, sans toucher au code.
*Écarts au modèle (assumés)* : un type `final` (objet final = les fils) avec booléen `piege`, et la table `liberation` au lieu d'un seul `idLibere`, pour pouvoir libérer plusieurs fils.

**API (FlightPHP, JSON)** — `GET /api/objets` (départ), `GET /api/objets/N` ou `?id=N`, `POST /api/objets/N/debloquer`, `GET/POST /api/scores`. PDO + requêtes préparées (anti-injection). Géométrie renvoyée en `{lat, lng}` (via `ST_Y/ST_X`) plutôt qu'en GeoJSON : Leaflet attend `[lat, lng]` alors que GeoJSON est `[lng, lat]`, source classique d'erreurs, et on n'a que des points. Nombres castés (`int`/`float`) pour éviter les chaînes. Jointures `objet`/`icone`/`objet` avec alias (`id`, `nom`) pour éviter les collisions. **La validation (code, objet requis, fil piégé) est faite côté serveur** : le code d'un objet n'est exposé que par l'objet de type `code`, et l'objet libéré n'est jamais connu du client avant validation.

**Carte : Leaflet** plutôt qu'OpenLayers : API simple et légère, suffisante pour des marqueurs, une couche de tuiles et une couche WMS ; OpenLayers est plus puissant (projections, vectoriel) mais inutilement lourd ici. Fond OpenStreetMap. La carte est créée dans `mounted`, et les marqueurs sont stockés hors de `data` (non réactifs) car Leaflet ne fonctionne pas avec les Proxy de Vue.

**Heatmap** — couche `escape:objet` (WMS GeoServer) avec style SLD `vec:Heatmap` (`geoserver/heatmap.sld`, rayon 60 px). Elle contient tous les objets, y compris les cachés. Case « Tricher » pour l'afficher.

**Score** — `10 000 − 5 × secondes − 300 × mauvais code − 2 000 si heatmap utilisée` (min 0). Calculé côté serveur à partir de la durée, des erreurs et de la triche envoyées. Le score n'est enregistré qu'en cas de victoire. Hall of fame = top 10, généré en PHP au chargement de l'accueil.

## Limites connues
Le client envoie sa durée et ses erreurs (pas de session serveur) : un joueur motivé peut tricher sur son score. Acceptable pour ce TP.
