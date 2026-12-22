-- Opération Big Ben : schéma + données
CREATE EXTENSION IF NOT EXISTS postgis;

CREATE TYPE type_objet AS ENUM ('recuperable','code','bloque_objet','bloque_code','final');

-- Classe Icone (composition d'Objet)
CREATE TABLE icone (
    id       SERIAL PRIMARY KEY,
    url      TEXT NOT NULL,
    largeur  INT  NOT NULL,
    hauteur  INT  NOT NULL,
    ancre_x  INT  NOT NULL,
    ancre_y  INT  NOT NULL
);

-- Classe abstraite Objet + ses 4 sous-classes (héritage "table unique")
CREATE TABLE objet (
    id         SERIAL PRIMARY KEY,
    nom        TEXT NOT NULL,
    type       type_objet NOT NULL,
    geom       geometry(Point, 4326) NOT NULL,   -- Classe Point
    min_zoom   INT  NOT NULL DEFAULT 2,
    depart     BOOLEAN NOT NULL DEFAULT FALSE,
    id_icone   INT  NOT NULL REFERENCES icone(id),
    code       CHAR(4),                          -- ObjetCode
    indice     TEXT,                             -- objets bloqués
    id_bloque  INT REFERENCES objet(id),         -- objet qui débloque (objet ou objet code)
    piege      BOOLEAN NOT NULL DEFAULT FALSE,   -- objet final : mauvais fil
    CHECK (type <> 'code' OR code IS NOT NULL),
    CHECK (type NOT IN ('bloque_objet','bloque_code') OR id_bloque IS NOT NULL)
);
CREATE INDEX objet_geom_idx ON objet USING GIST (geom);

-- Objets libérés quand un objet est débloqué (1 -> N)
CREATE TABLE liberation (
    id_objet  INT NOT NULL REFERENCES objet(id),
    id_libere INT NOT NULL REFERENCES objet(id),
    PRIMARY KEY (id_objet, id_libere)
);

CREATE TABLE scores (
    id      SERIAL PRIMARY KEY,
    pseudo  VARCHAR(30) NOT NULL,
    score   INT NOT NULL,
    duree   INT NOT NULL,       -- secondes
    erreurs INT NOT NULL DEFAULT 0,
    triche  BOOLEAN NOT NULL DEFAULT FALSE,
    date    TIMESTAMP NOT NULL DEFAULT now()
);

INSERT INTO icone (id,url,largeur,hauteur,ancre_x,ancre_y) VALUES
 (1,'/assets/img/porte.svg',48,48,24,24),
 (2,'/assets/img/bombe.svg',48,48,24,24),
 (3,'/assets/img/espion.svg',44,44,22,22),
 (4,'/assets/img/note.svg',36,36,18,18),
 (5,'/assets/img/dossier.svg',40,40,20,20),
 (6,'/assets/img/pince.png',40,40,20,20),
 (7,'/assets/img/fil_bleu.svg',36,36,18,18),
 (8,'/assets/img/fil_rouge.svg',36,36,18,18),
 (9,'/assets/img/fil_blanc.svg',36,36,18,18),
 (10,'/assets/img/fil_noir.svg',36,36,18,18);

INSERT INTO objet (id,nom,type,geom,min_zoom,depart,id_icone,code,indice,id_bloque,piege) VALUES
 (1,'Porte blindée','bloque_code',ST_SetSRID(ST_MakePoint(-0.1278,51.5074),4326),2,TRUE,1,NULL,
    "Un code à 4 chiffres est nécessaire. Un espion affecté sur la place Tiananmen le détient…",4,FALSE),
 (2,'Bombe','bloque_objet',ST_SetSRID(ST_MakePoint(-0.1278,51.5074),4326),12,FALSE,2,NULL,
    'Impossible de la désamorcer sans couper les fils : allez chercher la pince coupante conçue par votre allié à Kinshasa.',6,FALSE),
 (3,'Espion chinois','bloque_objet',ST_SetSRID(ST_MakePoint(116.4074,39.9042),4326),6,TRUE,3,NULL,
    'Il ne parlera pas sans contrepartie : infiltrez le bureau oval pour récupérer des informations confidentielles.',5,FALSE),
 (4,'Note de l''espion','code',ST_SetSRID(ST_MakePoint(116.4090,39.9050),4326),6,FALSE,4,'1907',NULL,NULL,FALSE),
 (5,'Dossier secret américain','recuperable',ST_SetSRID(ST_MakePoint(-77.0369,38.9072),4326),6,TRUE,5,NULL,NULL,NULL,FALSE),
 (6,'Pince coupante','recuperable',ST_SetSRID(ST_MakePoint(15.2663,-4.4419),4326),6,TRUE,6,NULL,NULL,NULL,FALSE),
 (7,'Fil bleu','final',ST_SetSRID(ST_MakePoint(-0.12820,51.50780),4326),15,FALSE,7,NULL,NULL,NULL,FALSE),
 (8,'Fil rouge','final',ST_SetSRID(ST_MakePoint(-0.12740,51.50780),4326),15,FALSE,8,NULL,NULL,NULL,FALSE),
 (9,'Fil blanc','final',ST_SetSRID(ST_MakePoint(-0.12820,51.50700),4326),15,FALSE,9,NULL,NULL,NULL,FALSE),
 (10,'Fil noir','final',ST_SetSRID(ST_MakePoint(-0.12740,51.50700),4326),15,FALSE,10,NULL,NULL,NULL,TRUE);
SELECT setval('objet_id_seq',10); SELECT setval('icone_id_seq',10);

INSERT INTO liberation VALUES (1,2),(2,7),(2,8),(2,9),(2,10),(3,4);

INSERT INTO scores (pseudo,score,duree,erreurs,triche) VALUES
 ('James',9400,120,0,FALSE),('Q',8200,300,1,FALSE),('Moneypenny',6000,500,2,TRUE);
