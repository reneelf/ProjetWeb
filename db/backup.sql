--
-- PostgreSQL database dump
--

-- Dumped from database version 17.5 (Debian 17.5-1.pgdg110+1)
-- Dumped by pg_dump version 17.5 (Debian 17.5-1.pgdg110+1)

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET transaction_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

--
-- Name: tiger; Type: SCHEMA; Schema: -; Owner: postgres
--

CREATE SCHEMA tiger;


ALTER SCHEMA tiger OWNER TO postgres;

--
-- Name: tiger_data; Type: SCHEMA; Schema: -; Owner: postgres
--

CREATE SCHEMA tiger_data;


ALTER SCHEMA tiger_data OWNER TO postgres;

--
-- Name: topology; Type: SCHEMA; Schema: -; Owner: postgres
--

CREATE SCHEMA topology;


ALTER SCHEMA topology OWNER TO postgres;

--
-- Name: SCHEMA topology; Type: COMMENT; Schema: -; Owner: postgres
--

COMMENT ON SCHEMA topology IS 'PostGIS Topology schema';


--
-- Name: fuzzystrmatch; Type: EXTENSION; Schema: -; Owner: -
--

CREATE EXTENSION IF NOT EXISTS fuzzystrmatch WITH SCHEMA public;


--
-- Name: EXTENSION fuzzystrmatch; Type: COMMENT; Schema: -; Owner: 
--

COMMENT ON EXTENSION fuzzystrmatch IS 'determine similarities and distance between strings';


--
-- Name: postgis; Type: EXTENSION; Schema: -; Owner: -
--

CREATE EXTENSION IF NOT EXISTS postgis WITH SCHEMA public;


--
-- Name: EXTENSION postgis; Type: COMMENT; Schema: -; Owner: 
--

COMMENT ON EXTENSION postgis IS 'PostGIS geometry and geography spatial types and functions';


--
-- Name: postgis_tiger_geocoder; Type: EXTENSION; Schema: -; Owner: -
--

CREATE EXTENSION IF NOT EXISTS postgis_tiger_geocoder WITH SCHEMA tiger;


--
-- Name: EXTENSION postgis_tiger_geocoder; Type: COMMENT; Schema: -; Owner: 
--

COMMENT ON EXTENSION postgis_tiger_geocoder IS 'PostGIS tiger geocoder and reverse geocoder';


--
-- Name: postgis_topology; Type: EXTENSION; Schema: -; Owner: -
--

CREATE EXTENSION IF NOT EXISTS postgis_topology WITH SCHEMA topology;


--
-- Name: EXTENSION postgis_topology; Type: COMMENT; Schema: -; Owner: 
--

COMMENT ON EXTENSION postgis_topology IS 'PostGIS topology spatial types and functions';


--
-- Name: type_objet; Type: TYPE; Schema: public; Owner: postgres
--

CREATE TYPE public.type_objet AS ENUM (
    'recuperable',
    'code',
    'bloque_objet',
    'bloque_code',
    'final'
);


ALTER TYPE public.type_objet OWNER TO postgres;

SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: icone; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.icone (
    id integer NOT NULL,
    url text NOT NULL,
    largeur integer NOT NULL,
    hauteur integer NOT NULL,
    ancre_x integer NOT NULL,
    ancre_y integer NOT NULL
);


ALTER TABLE public.icone OWNER TO postgres;

--
-- Name: icone_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.icone_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.icone_id_seq OWNER TO postgres;

--
-- Name: icone_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.icone_id_seq OWNED BY public.icone.id;


--
-- Name: liberation; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.liberation (
    id_objet integer NOT NULL,
    id_libere integer NOT NULL
);


ALTER TABLE public.liberation OWNER TO postgres;

--
-- Name: objet; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.objet (
    id integer NOT NULL,
    nom text NOT NULL,
    type public.type_objet NOT NULL,
    geom public.geometry(Point,4326) NOT NULL,
    min_zoom integer DEFAULT 2 NOT NULL,
    depart boolean DEFAULT false NOT NULL,
    id_icone integer NOT NULL,
    code character(4),
    indice text,
    id_bloque integer,
    piege boolean DEFAULT false NOT NULL,
    CONSTRAINT objet_check CHECK (((type <> 'code'::public.type_objet) OR (code IS NOT NULL))),
    CONSTRAINT objet_check1 CHECK (((type <> ALL (ARRAY['bloque_objet'::public.type_objet, 'bloque_code'::public.type_objet])) OR (id_bloque IS NOT NULL)))
);


ALTER TABLE public.objet OWNER TO postgres;

--
-- Name: objet_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.objet_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.objet_id_seq OWNER TO postgres;

--
-- Name: objet_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.objet_id_seq OWNED BY public.objet.id;


--
-- Name: score; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.score (
    id integer NOT NULL,
    pseudo character varying(30) NOT NULL,
    score integer NOT NULL,
    duree integer NOT NULL,
    erreurs integer DEFAULT 0 NOT NULL,
    triche boolean DEFAULT false NOT NULL,
    date timestamp without time zone DEFAULT now() NOT NULL
);


ALTER TABLE public.score OWNER TO postgres;

--
-- Name: score_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.score_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.score_id_seq OWNER TO postgres;

--
-- Name: score_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.score_id_seq OWNED BY public.score.id;


--
-- Name: icone id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.icone ALTER COLUMN id SET DEFAULT nextval('public.icone_id_seq'::regclass);


--
-- Name: objet id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.objet ALTER COLUMN id SET DEFAULT nextval('public.objet_id_seq'::regclass);


--
-- Name: score id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.score ALTER COLUMN id SET DEFAULT nextval('public.score_id_seq'::regclass);


--
-- Data for Name: icone; Type: TABLE DATA; Schema: public; Owner: postgres
--

INSERT INTO public.icone VALUES (1, '/assets/img/porte.svg', 48, 48, 24, 24);
INSERT INTO public.icone VALUES (2, '/assets/img/bombe.svg', 48, 48, 24, 24);
INSERT INTO public.icone VALUES (3, '/assets/img/espion.svg', 44, 44, 22, 22);
INSERT INTO public.icone VALUES (4, '/assets/img/note.svg', 36, 36, 18, 18);
INSERT INTO public.icone VALUES (5, '/assets/img/dossier.svg', 40, 40, 20, 20);
INSERT INTO public.icone VALUES (7, '/assets/img/fil_bleu.svg', 36, 36, 18, 18);
INSERT INTO public.icone VALUES (8, '/assets/img/fil_rouge.svg', 36, 36, 18, 18);
INSERT INTO public.icone VALUES (9, '/assets/img/fil_blanc.svg', 36, 36, 18, 18);
INSERT INTO public.icone VALUES (10, '/assets/img/fil_noir.svg', 36, 36, 18, 18);
INSERT INTO public.icone VALUES (6, '/assets/img/pince.png', 40, 40, 20, 20);


--
-- Data for Name: liberation; Type: TABLE DATA; Schema: public; Owner: postgres
--

INSERT INTO public.liberation VALUES (1, 2);
INSERT INTO public.liberation VALUES (2, 7);
INSERT INTO public.liberation VALUES (2, 8);
INSERT INTO public.liberation VALUES (2, 9);
INSERT INTO public.liberation VALUES (2, 10);
INSERT INTO public.liberation VALUES (3, 4);


--
-- Data for Name: objet; Type: TABLE DATA; Schema: public; Owner: postgres
--

INSERT INTO public.objet VALUES (1, 'Porte blindée', 'bloque_code', '0101000020E6100000EBE2361AC05BC0BFC5FEB27BF2C04940', 2, true, 1, NULL, 'Un code à 4 chiffres est nécessaire. Un espion à Pékin le détient…', 4, false);
INSERT INTO public.objet VALUES (2, 'Bombe', 'bloque_objet', '0101000020E6100000EBE2361AC05BC0BFC5FEB27BF2C04940', 12, false, 2, NULL, 'Impossible de la désamorcer sans couper les fils : il faut une pince.', 6, false);
INSERT INTO public.objet VALUES (3, 'Espion chinois', 'bloque_objet', '0101000020E6100000FC1873D7121A5D4088855AD3BCF34340', 3, true, 3, NULL, 'Il ne parlera pas sans contrepartie : des informations sur les États-Unis.', 5, false);
INSERT INTO public.objet VALUES (4, 'Note de l''espion', 'code', '0101000020E61000001904560E2D1A5D40A4703D0AD7F34340', 10, false, 4, '1907', NULL, NULL, false);
INSERT INTO public.objet VALUES (5, 'Dossier secret américain', 'recuperable', '0101000020E61000003C4ED1915C4253C032772D211F744340', 3, true, 5, NULL, NULL, NULL, false);
INSERT INTO public.objet VALUES (6, 'Pince coupante', 'recuperable', '0101000020E61000007FD93D7958882E40DC68006F81C411C0', 4, true, 6, NULL, NULL, NULL, false);
INSERT INTO public.objet VALUES (7, 'Fil bleu', 'final', '0101000020E61000000D71AC8BDB68C0BF54742497FFC04940', 15, false, 7, NULL, NULL, NULL, true);
INSERT INTO public.objet VALUES (8, 'Fil rouge', 'final', '0101000020E6100000CA54C1A8A44EC0BF54742497FFC04940', 15, false, 8, NULL, NULL, NULL, true);
INSERT INTO public.objet VALUES (9, 'Fil blanc', 'final', '0101000020E61000000D71AC8BDB68C0BF37894160E5C04940', 15, false, 9, NULL, NULL, NULL, true);
INSERT INTO public.objet VALUES (10, 'Fil noir', 'final', '0101000020E6100000CA54C1A8A44EC0BF37894160E5C04940', 15, false, 10, NULL, NULL, NULL, false);


--
-- Data for Name: score; Type: TABLE DATA; Schema: public; Owner: postgres
--

INSERT INTO public.score VALUES (11, 'Rhum', 714, 18, 0, true, '2026-12-26 13:45:33.181715');


--
-- Data for Name: spatial_ref_sys; Type: TABLE DATA; Schema: public; Owner: postgres
--



--
-- Data for Name: geocode_settings; Type: TABLE DATA; Schema: tiger; Owner: postgres
--



--
-- Data for Name: pagc_gaz; Type: TABLE DATA; Schema: tiger; Owner: postgres
--



--
-- Data for Name: pagc_lex; Type: TABLE DATA; Schema: tiger; Owner: postgres
--



--
-- Data for Name: pagc_rules; Type: TABLE DATA; Schema: tiger; Owner: postgres
--



--
-- Data for Name: topology; Type: TABLE DATA; Schema: topology; Owner: postgres
--



--
-- Data for Name: layer; Type: TABLE DATA; Schema: topology; Owner: postgres
--



--
-- Name: icone_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.icone_id_seq', 10, true);


--
-- Name: objet_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.objet_id_seq', 10, true);


--
-- Name: score_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.score_id_seq', 11, true);


--
-- Name: topology_id_seq; Type: SEQUENCE SET; Schema: topology; Owner: postgres
--

SELECT pg_catalog.setval('topology.topology_id_seq', 1, false);


--
-- Name: icone icone_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.icone
    ADD CONSTRAINT icone_pkey PRIMARY KEY (id);


--
-- Name: liberation liberation_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.liberation
    ADD CONSTRAINT liberation_pkey PRIMARY KEY (id_objet, id_libere);


--
-- Name: objet objet_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.objet
    ADD CONSTRAINT objet_pkey PRIMARY KEY (id);


--
-- Name: score score_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.score
    ADD CONSTRAINT score_pkey PRIMARY KEY (id);


--
-- Name: objet_geom_idx; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX objet_geom_idx ON public.objet USING gist (geom);


--
-- Name: liberation liberation_id_libere_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.liberation
    ADD CONSTRAINT liberation_id_libere_fkey FOREIGN KEY (id_libere) REFERENCES public.objet(id);


--
-- Name: liberation liberation_id_objet_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.liberation
    ADD CONSTRAINT liberation_id_objet_fkey FOREIGN KEY (id_objet) REFERENCES public.objet(id);


--
-- Name: objet objet_id_bloque_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.objet
    ADD CONSTRAINT objet_id_bloque_fkey FOREIGN KEY (id_bloque) REFERENCES public.objet(id);


--
-- Name: objet objet_id_icone_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.objet
    ADD CONSTRAINT objet_id_icone_fkey FOREIGN KEY (id_icone) REFERENCES public.icone(id);


--
-- PostgreSQL database dump complete
--

