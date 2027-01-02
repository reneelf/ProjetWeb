<?php
declare(strict_types=1);
require_once 'flight/Flight.php';

/** Connexion PDO unique (PDO plutôt que pg_*: requêtes préparées => pas d'injection SQL). */
function db(): PDO {
    static $pdo = null;
    if (!$pdo) {
        $pdo = new PDO('pgsql:host=db;port=5432;dbname=mydb', 'postgres', 'postgres', [
            PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION,
            PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,
        ]);
    }
    return $pdo;
}

/**
 * Requête de base : objet + icône. Les champs homonymes (id) sont aliasés.
 * La géométrie est extraite en lat/lng (ST_Y / ST_X) : plus simple pour Leaflet
 * que du GeoJSON (ordre [lng,lat], piège classique).
 */
const SQL_OBJET = "SELECT o.id, o.nom, o.type, o.min_zoom, o.depart, o.code, o.indice, o.id_bloque,
        ST_Y(o.geom) AS lat, ST_X(o.geom) AS lng,
        i.id AS id_icone, i.url, i.largeur, i.hauteur, i.ancre_x, i.ancre_y,
        b.nom AS nom_bloque
    FROM objet o
    JOIN icone i ON i.id = o.id_icone
    LEFT JOIN objet b ON b.id = o.id_bloque";

/** Transforme une ligne SQL en JSON. Cast explicites : PDO renvoie parfois des chaînes. */
function formatObjet(array $r): array {
    $o = [
        'id'       => (int)$r['id'],
        'nom'      => $r['nom'],
        'type'     => $r['type'],
        'position' => ['lat' => (float)$r['lat'], 'lng' => (float)$r['lng']],
        'min_zoom' => (int)$r['min_zoom'],
        'icone'    => [
            'url'    => $r['url'],
            'taille' => [(int)$r['largeur'], (int)$r['hauteur']],
            'ancre'  => [(int)$r['ancre_x'], (int)$r['ancre_y']],
        ],
    ];
    if ($r['type'] === 'code') $o['code'] = $r['code'];                 // jamais pour les autres types
    if ($r['indice'] !== null) $o['indice'] = $r['indice'];
    if ($r['type'] === 'bloque_objet' || $r['type'] === 'bloque_code') {
        $o['id_bloque'] = (int)$r['id_bloque'];
        if ($r['type'] === 'bloque_objet') $o['nom_bloque'] = $r['nom_bloque'];
    }
    return $o;
}

function jsonBody(): array { return json_decode(file_get_contents('php://input'), true) ?? []; }

function getObjet(int $id): ?array {
    $st = db()->prepare(SQL_OBJET . " WHERE o.id = ?");
    $st->execute([$id]);
    $r = $st->fetch();
    return $r ?: null;
}

// ---------- Pages ----------

//Connexion du joueur
Flight::route('/connexion', function() {
    Flight::render('connexion');
});


//Fin du jeu et tableau des scores
Flight::route('/scores', function() {
    Flight::render('scores');
});



// ---------- API objets ----------
// GET api/objets            -> objets de départ
// GET api/objets?id=N       -> un objet
Flight::route('GET /api/objets', function () {
    $id = Flight::request()->query['id'] ?? null;
    if ($id !== null) return Flight::redirect('/api/objets/' . (int)$id);
    $rows = db()->query(SQL_OBJET . " WHERE o.depart ORDER BY o.id")->fetchAll();
    Flight::json(array_map('formatObjet', $rows));
});
// GET api/objets/N
Flight::route('GET /api/objets/@id:[0-9]+', function ($id) {
    $r = getObjet((int)$id);
    if (!$r) return Flight::json(['erreur' => 'Objet introuvable'], 404);
    Flight::json(formatObjet($r));
});

/**
 * POST api/objets/N/debloquer
 *  - bloque_objet : {"valeur": <id de l'objet sélectionné>}
 *  - bloque_code  : {"valeur": "1907"}
 *  - final        : aucune valeur ; renvoie si c'est le piège
 * La vérification est faite SERVEUR : le client ne connaît jamais l'objet libéré à l'avance.
 */
Flight::route('POST /api/objets/@id:[0-9]+/debloquer', function ($id) {
    $id = (int)$id;
    $o = getObjet($id);
    if (!$o) return Flight::json(['erreur' => 'Objet introuvable'], 404);
    $valeur = jsonBody()['valeur'] ?? null;

    if ($o['type'] === 'final') {
        $p = db()->prepare("SELECT piege FROM objet WHERE id = ?");
        $p->execute([$id]);
        return Flight::json(['ok' => true, 'piege' => (bool)$p->fetchColumn()]);
    }
    if ($o['type'] === 'bloque_objet') {
        $ok = $valeur !== null && (int)$valeur === (int)$o['id_bloque'];
    } elseif ($o['type'] === 'bloque_code') {
        $c = db()->prepare("SELECT code FROM objet WHERE id = ?");
        $c->execute([$o['id_bloque']]);
        $ok = is_string($valeur) && preg_match('/^\d{4}$/', $valeur) && hash_equals((string)$c->fetchColumn(), $valeur);
    } else {
        return Flight::json(['erreur' => 'Cet objet ne se débloque pas'], 400);
    }
    if (!$ok) return Flight::json(['ok' => false]);

    $st = db()->prepare(SQL_OBJET . " WHERE o.id IN (SELECT id_libere FROM liberation WHERE id_objet = ?) ORDER BY o.id");
    $st->execute([$id]);
    Flight::json(['ok' => true, 'objets' => array_map('formatObjet', $st->fetchAll())]);
});

// ---------- API scores ----------
Flight::route('GET /api/scores', function () {
    $rows = db()->query("SELECT pseudo, score, duree FROM scores ORDER BY score DESC, duree ASC LIMIT 10")->fetchAll();
    Flight::json(array_map(fn($r) => ['pseudo' => $r['pseudo'], 'score' => (int)$r['score'], 'duree' => (int)$r['duree']], $rows));
});
/**
 * POST api/scores {pseudo, duree, mauvais_fils} : le score est CALCULÉ ici, pas envoyé par le client.
 * Score sur 1000, proportionnel au temps restant : plus on résout vite, plus il est élevé.
 *   score = 1000 x (DUREE_MAX - duree) / DUREE_MAX  -  100 x (mauvais fils coupés)  -  250 si la heatmap a été activée
 *   (minimum 0)
 */
Flight::route('POST /api/scores', function () {
    $DUREE_MAX = 500;   // secondes : même valeur que DUREE_MAX dans jeu.js
    $b = jsonBody();
    $pseudo = trim((string)($b['pseudo'] ?? ''));
    if ($pseudo === '' || mb_strlen($pseudo) > 30) return Flight::json(['erreur' => 'Pseudo invalide'], 400);
    $duree = min($DUREE_MAX, max(0, (int)($b['duree'] ?? 0)));
    $mauvaisFils = max(0, (int)($b['mauvais_fils'] ?? 0));
    $triche = !empty($b['triche']);
    $score = max(0, (int)round(1000 * ($DUREE_MAX - $duree) / $DUREE_MAX) - 100 * $mauvaisFils - ($triche ? 250 : 0));
    // La colonne "erreurs" stocke le nombre de mauvais fils coupés
    $st = db()->prepare("INSERT INTO scores (pseudo, score, duree, erreurs, triche) VALUES (?,?,?,?,?)");
    $st->execute([$pseudo, $score, $duree, $mauvaisFils, $triche ? 't' : 'f']);
    Flight::json(['score' => $score]);
});

Flight::start();
