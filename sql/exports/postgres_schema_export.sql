--
-- PostgreSQL database dump
--

\restrict w20059SC3OfbcD3N5ie6HMvblMmhcjj6Ny6Do73TaAqgL7f7euyQNkzStkRc7Sl

-- Dumped from database version 15.17 (Debian 15.17-1.pgdg13+1)
-- Dumped by pg_dump version 15.17 (Debian 15.17-1.pgdg13+1)

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

--
-- Name: dwh; Type: SCHEMA; Schema: -; Owner: hospital_admin
--

CREATE SCHEMA dwh;


ALTER SCHEMA dwh OWNER TO hospital_admin;

--
-- Name: staging; Type: SCHEMA; Schema: -; Owner: hospital_admin
--

CREATE SCHEMA staging;


ALTER SCHEMA staging OWNER TO hospital_admin;

SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: analytics_consultations; Type: TABLE; Schema: dwh; Owner: hospital_admin
--

CREATE TABLE dwh.analytics_consultations (
    fact_key integer,
    patient_id character varying(10),
    patient_nom character varying(100),
    patient_prenom character varying(100),
    sexe character(1),
    age integer,
    tranche_age character varying(20),
    ville character varying(100),
    medecin_id character varying(10),
    medecin_nom character varying(100),
    specialite character varying(100),
    service_id character varying(10),
    nom_service character varying(100),
    medicament_id character varying(10),
    nom_medicament character varying(100),
    categorie_medicament character varying(50),
    consultation_id character varying(12),
    diagnostic character varying(150),
    date_complete date,
    annee integer,
    mois integer,
    nom_mois character varying(20),
    trimestre integer,
    duree_minutes integer,
    cout_consultation integer,
    urgence character varying(3),
    rang_cout_global bigint,
    rang_cout_service bigint,
    cout_moyen_service numeric,
    duree_moy_medecin numeric,
    cout_max_service integer,
    cout_min_service integer
);


ALTER TABLE dwh.analytics_consultations OWNER TO hospital_admin;

--
-- Name: TABLE analytics_consultations; Type: COMMENT; Schema: dwh; Owner: hospital_admin
--

COMMENT ON TABLE dwh.analytics_consultations IS 'Table analytique enrichie : 1 ligne par consultation + KPI calculés';


--
-- Name: dim_consultations; Type: TABLE; Schema: dwh; Owner: hospital_admin
--

CREATE TABLE dwh.dim_consultations (
    consultation_key integer NOT NULL,
    consultation_id character varying(12),
    diagnostic character varying(150),
    urgence character varying(3),
    date_consultation date
);


ALTER TABLE dwh.dim_consultations OWNER TO hospital_admin;

--
-- Name: TABLE dim_consultations; Type: COMMENT; Schema: dwh; Owner: hospital_admin
--

COMMENT ON TABLE dwh.dim_consultations IS 'Dimension descriptive des consultations';


--
-- Name: dim_consultations_consultation_key_seq; Type: SEQUENCE; Schema: dwh; Owner: hospital_admin
--

CREATE SEQUENCE dwh.dim_consultations_consultation_key_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE dwh.dim_consultations_consultation_key_seq OWNER TO hospital_admin;

--
-- Name: dim_consultations_consultation_key_seq; Type: SEQUENCE OWNED BY; Schema: dwh; Owner: hospital_admin
--

ALTER SEQUENCE dwh.dim_consultations_consultation_key_seq OWNED BY dwh.dim_consultations.consultation_key;


--
-- Name: dim_dates; Type: TABLE; Schema: dwh; Owner: hospital_admin
--

CREATE TABLE dwh.dim_dates (
    date_key integer NOT NULL,
    date_complete date,
    jour integer,
    mois integer,
    nom_mois character varying(20),
    trimestre integer,
    annee integer,
    jour_semaine character varying(20)
);


ALTER TABLE dwh.dim_dates OWNER TO hospital_admin;

--
-- Name: TABLE dim_dates; Type: COMMENT; Schema: dwh; Owner: hospital_admin
--

COMMENT ON TABLE dwh.dim_dates IS 'Dimension temps (calendrier analytique)';


--
-- Name: dim_dates_date_key_seq; Type: SEQUENCE; Schema: dwh; Owner: hospital_admin
--

CREATE SEQUENCE dwh.dim_dates_date_key_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE dwh.dim_dates_date_key_seq OWNER TO hospital_admin;

--
-- Name: dim_dates_date_key_seq; Type: SEQUENCE OWNED BY; Schema: dwh; Owner: hospital_admin
--

ALTER SEQUENCE dwh.dim_dates_date_key_seq OWNED BY dwh.dim_dates.date_key;


--
-- Name: dim_medecins; Type: TABLE; Schema: dwh; Owner: hospital_admin
--

CREATE TABLE dwh.dim_medecins (
    medecin_key integer NOT NULL,
    medecin_id character varying(10),
    nom character varying(100),
    prenom character varying(100),
    specialite character varying(100),
    service_id character varying(10),
    telephone character varying(20),
    email character varying(150)
);


ALTER TABLE dwh.dim_medecins OWNER TO hospital_admin;

--
-- Name: TABLE dim_medecins; Type: COMMENT; Schema: dwh; Owner: hospital_admin
--

COMMENT ON TABLE dwh.dim_medecins IS 'Dimension des médecins';


--
-- Name: dim_medecins_medecin_key_seq; Type: SEQUENCE; Schema: dwh; Owner: hospital_admin
--

CREATE SEQUENCE dwh.dim_medecins_medecin_key_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE dwh.dim_medecins_medecin_key_seq OWNER TO hospital_admin;

--
-- Name: dim_medecins_medecin_key_seq; Type: SEQUENCE OWNED BY; Schema: dwh; Owner: hospital_admin
--

ALTER SEQUENCE dwh.dim_medecins_medecin_key_seq OWNED BY dwh.dim_medecins.medecin_key;


--
-- Name: dim_medicaments; Type: TABLE; Schema: dwh; Owner: hospital_admin
--

CREATE TABLE dwh.dim_medicaments (
    medicament_key integer NOT NULL,
    medicament_id character varying(10),
    nom_medicament character varying(100),
    categorie character varying(50),
    prix_unitaire integer,
    stock integer,
    fournisseur character varying(100)
);


ALTER TABLE dwh.dim_medicaments OWNER TO hospital_admin;

--
-- Name: TABLE dim_medicaments; Type: COMMENT; Schema: dwh; Owner: hospital_admin
--

COMMENT ON TABLE dwh.dim_medicaments IS 'Dimension du référentiel médicaments';


--
-- Name: dim_medicaments_medicament_key_seq; Type: SEQUENCE; Schema: dwh; Owner: hospital_admin
--

CREATE SEQUENCE dwh.dim_medicaments_medicament_key_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE dwh.dim_medicaments_medicament_key_seq OWNER TO hospital_admin;

--
-- Name: dim_medicaments_medicament_key_seq; Type: SEQUENCE OWNED BY; Schema: dwh; Owner: hospital_admin
--

ALTER SEQUENCE dwh.dim_medicaments_medicament_key_seq OWNED BY dwh.dim_medicaments.medicament_key;


--
-- Name: dim_patients; Type: TABLE; Schema: dwh; Owner: hospital_admin
--

CREATE TABLE dwh.dim_patients (
    patient_key integer NOT NULL,
    patient_id character varying(10),
    nom character varying(100),
    prenom character varying(100),
    sexe character(1),
    date_naissance date,
    age integer,
    tranche_age character varying(20),
    ville character varying(100),
    telephone character varying(20),
    groupe_sanguin character varying(5),
    date_creation date
);


ALTER TABLE dwh.dim_patients OWNER TO hospital_admin;

--
-- Name: TABLE dim_patients; Type: COMMENT; Schema: dwh; Owner: hospital_admin
--

COMMENT ON TABLE dwh.dim_patients IS 'Dimension des patients';


--
-- Name: dim_patients_patient_key_seq; Type: SEQUENCE; Schema: dwh; Owner: hospital_admin
--

CREATE SEQUENCE dwh.dim_patients_patient_key_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE dwh.dim_patients_patient_key_seq OWNER TO hospital_admin;

--
-- Name: dim_patients_patient_key_seq; Type: SEQUENCE OWNED BY; Schema: dwh; Owner: hospital_admin
--

ALTER SEQUENCE dwh.dim_patients_patient_key_seq OWNED BY dwh.dim_patients.patient_key;


--
-- Name: dim_services; Type: TABLE; Schema: dwh; Owner: hospital_admin
--

CREATE TABLE dwh.dim_services (
    service_key integer NOT NULL,
    service_id character varying(10),
    nom_service character varying(100),
    capacite integer,
    batiment character varying(50),
    etage integer
);


ALTER TABLE dwh.dim_services OWNER TO hospital_admin;

--
-- Name: TABLE dim_services; Type: COMMENT; Schema: dwh; Owner: hospital_admin
--

COMMENT ON TABLE dwh.dim_services IS 'Dimension des services hospitaliers';


--
-- Name: dim_services_service_key_seq; Type: SEQUENCE; Schema: dwh; Owner: hospital_admin
--

CREATE SEQUENCE dwh.dim_services_service_key_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE dwh.dim_services_service_key_seq OWNER TO hospital_admin;

--
-- Name: dim_services_service_key_seq; Type: SEQUENCE OWNED BY; Schema: dwh; Owner: hospital_admin
--

ALTER SEQUENCE dwh.dim_services_service_key_seq OWNED BY dwh.dim_services.service_key;


--
-- Name: fact_consultations; Type: TABLE; Schema: dwh; Owner: hospital_admin
--

CREATE TABLE dwh.fact_consultations (
    fact_key integer NOT NULL,
    consultation_key integer,
    patient_key integer,
    medecin_key integer,
    service_key integer,
    medicament_key integer,
    date_key integer,
    duree_minutes integer,
    cout_consultation integer,
    urgence character varying(3)
);


ALTER TABLE dwh.fact_consultations OWNER TO hospital_admin;

--
-- Name: TABLE fact_consultations; Type: COMMENT; Schema: dwh; Owner: hospital_admin
--

COMMENT ON TABLE dwh.fact_consultations IS 'Table de faits centrale : une ligne par consultation';


--
-- Name: fact_consultations_fact_key_seq; Type: SEQUENCE; Schema: dwh; Owner: hospital_admin
--

CREATE SEQUENCE dwh.fact_consultations_fact_key_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE dwh.fact_consultations_fact_key_seq OWNER TO hospital_admin;

--
-- Name: fact_consultations_fact_key_seq; Type: SEQUENCE OWNED BY; Schema: dwh; Owner: hospital_admin
--

ALTER SEQUENCE dwh.fact_consultations_fact_key_seq OWNED BY dwh.fact_consultations.fact_key;


--
-- Name: kpi_consultations_par_medecin; Type: VIEW; Schema: dwh; Owner: hospital_admin
--

CREATE VIEW dwh.kpi_consultations_par_medecin AS
 SELECT dm.medecin_id,
    dm.nom AS medecin_nom,
    dm.specialite,
    count(*) AS nb_consultations,
    round(avg(f.duree_minutes), 1) AS duree_moyenne,
    rank() OVER (ORDER BY (count(*)) DESC) AS rang
   FROM (dwh.fact_consultations f
     JOIN dwh.dim_medecins dm ON ((f.medecin_key = dm.medecin_key)))
  GROUP BY dm.medecin_id, dm.nom, dm.specialite
  ORDER BY (count(*)) DESC;


ALTER TABLE dwh.kpi_consultations_par_medecin OWNER TO hospital_admin;

--
-- Name: kpi_consultations_par_service; Type: VIEW; Schema: dwh; Owner: hospital_admin
--

CREATE VIEW dwh.kpi_consultations_par_service AS
 SELECT ds.nom_service,
    count(*) AS nb_consultations,
    round(avg(f.cout_consultation), 0) AS cout_moyen,
    round(avg(f.duree_minutes), 1) AS duree_moyenne,
    rank() OVER (ORDER BY (count(*)) DESC) AS rang
   FROM (dwh.fact_consultations f
     JOIN dwh.dim_services ds ON ((f.service_key = ds.service_key)))
  GROUP BY ds.nom_service
  ORDER BY (count(*)) DESC;


ALTER TABLE dwh.kpi_consultations_par_service OWNER TO hospital_admin;

--
-- Name: kpi_cout_moyen; Type: VIEW; Schema: dwh; Owner: hospital_admin
--

CREATE VIEW dwh.kpi_cout_moyen AS
 SELECT ds.nom_service,
    round(avg(f.cout_consultation), 0) AS cout_moyen,
    min(f.cout_consultation) AS cout_min,
    max(f.cout_consultation) AS cout_max,
    sum(f.cout_consultation) AS cout_total
   FROM (dwh.fact_consultations f
     JOIN dwh.dim_services ds ON ((f.service_key = ds.service_key)))
  GROUP BY ds.nom_service
  ORDER BY (round(avg(f.cout_consultation), 0)) DESC;


ALTER TABLE dwh.kpi_cout_moyen OWNER TO hospital_admin;

--
-- Name: kpi_duree_moyenne; Type: VIEW; Schema: dwh; Owner: hospital_admin
--

CREATE VIEW dwh.kpi_duree_moyenne AS
 SELECT ds.nom_service,
    round(avg(f.duree_minutes), 1) AS duree_moyenne,
    min(f.duree_minutes) AS duree_min,
    max(f.duree_minutes) AS duree_max
   FROM (dwh.fact_consultations f
     JOIN dwh.dim_services ds ON ((f.service_key = ds.service_key)))
  GROUP BY ds.nom_service
  ORDER BY (round(avg(f.duree_minutes), 1)) DESC;


ALTER TABLE dwh.kpi_duree_moyenne OWNER TO hospital_admin;

--
-- Name: kpi_medicaments_prescrits; Type: VIEW; Schema: dwh; Owner: hospital_admin
--

CREATE VIEW dwh.kpi_medicaments_prescrits AS
 SELECT dmed.nom_medicament,
    dmed.categorie,
    count(*) AS nb_prescriptions,
    row_number() OVER (ORDER BY (count(*)) DESC) AS rang
   FROM (dwh.fact_consultations f
     JOIN dwh.dim_medicaments dmed ON ((f.medicament_key = dmed.medicament_key)))
  GROUP BY dmed.nom_medicament, dmed.categorie
  ORDER BY (count(*)) DESC;


ALTER TABLE dwh.kpi_medicaments_prescrits OWNER TO hospital_admin;

--
-- Name: kpi_patients_critiques; Type: VIEW; Schema: dwh; Owner: hospital_admin
--

CREATE VIEW dwh.kpi_patients_critiques AS
 SELECT dp.patient_id,
    dp.nom AS patient_nom,
    dp.prenom AS patient_prenom,
    dp.tranche_age,
    count(*) AS nb_consultations,
    count(*) FILTER (WHERE ((f.urgence)::text = 'Oui'::text)) AS nb_urgences,
    round(avg(f.cout_consultation), 0) AS cout_moyen,
    rank() OVER (ORDER BY (count(*) FILTER (WHERE ((f.urgence)::text = 'Oui'::text))) DESC) AS rang_criticite
   FROM (dwh.fact_consultations f
     JOIN dwh.dim_patients dp ON ((f.patient_key = dp.patient_key)))
  GROUP BY dp.patient_id, dp.nom, dp.prenom, dp.tranche_age
 HAVING (count(*) FILTER (WHERE ((f.urgence)::text = 'Oui'::text)) > 0)
  ORDER BY (count(*) FILTER (WHERE ((f.urgence)::text = 'Oui'::text))) DESC, (count(*)) DESC;


ALTER TABLE dwh.kpi_patients_critiques OWNER TO hospital_admin;

--
-- Name: kpi_services_sollicites; Type: VIEW; Schema: dwh; Owner: hospital_admin
--

CREATE VIEW dwh.kpi_services_sollicites AS
 SELECT ds.nom_service,
    ds.capacite,
    count(*) AS nb_consultations,
    count(*) FILTER (WHERE ((f.urgence)::text = 'Oui'::text)) AS nb_urgences,
    round(avg(f.cout_consultation), 0) AS cout_moyen,
    round(avg(f.duree_minutes), 1) AS duree_moyenne,
    rank() OVER (ORDER BY (count(*)) DESC) AS rang_sollicitation
   FROM (dwh.fact_consultations f
     JOIN dwh.dim_services ds ON ((f.service_key = ds.service_key)))
  GROUP BY ds.nom_service, ds.capacite
  ORDER BY (count(*)) DESC;


ALTER TABLE dwh.kpi_services_sollicites OWNER TO hospital_admin;

--
-- Name: kpi_taux_urgences; Type: VIEW; Schema: dwh; Owner: hospital_admin
--

CREATE VIEW dwh.kpi_taux_urgences AS
 SELECT ds.nom_service,
    count(*) AS total,
    count(*) FILTER (WHERE ((f.urgence)::text = 'Oui'::text)) AS nb_urgences,
    round(((100.0 * (count(*) FILTER (WHERE ((f.urgence)::text = 'Oui'::text)))::numeric) / (count(*))::numeric), 1) AS taux_urgence_pct
   FROM (dwh.fact_consultations f
     JOIN dwh.dim_services ds ON ((f.service_key = ds.service_key)))
  GROUP BY ds.nom_service
  ORDER BY (round(((100.0 * (count(*) FILTER (WHERE ((f.urgence)::text = 'Oui'::text)))::numeric) / (count(*))::numeric), 1)) DESC;


ALTER TABLE dwh.kpi_taux_urgences OWNER TO hospital_admin;

--
-- Name: stg_analyses; Type: TABLE; Schema: staging; Owner: hospital_admin
--

CREATE TABLE staging.stg_analyses (
    analyse_id character varying(12) NOT NULL,
    consultation_id character varying(12),
    patient_id character varying(10),
    type_analyse character varying(100),
    resultat character varying(50),
    valeur numeric(10,2),
    unite character varying(20),
    date_analyse date
);


ALTER TABLE staging.stg_analyses OWNER TO hospital_admin;

--
-- Name: TABLE stg_analyses; Type: COMMENT; Schema: staging; Owner: hospital_admin
--

COMMENT ON TABLE staging.stg_analyses IS 'Staging brut des résultats de laboratoire (source CSV)';


--
-- Name: stg_urgences; Type: TABLE; Schema: staging; Owner: hospital_admin
--

CREATE TABLE staging.stg_urgences (
    urgence_id character varying(12) NOT NULL,
    patient_id character varying(10),
    service_id character varying(10),
    niveau_urgence character varying(20),
    timestamp_urg timestamp without time zone,
    symptomes character varying(150),
    temperature numeric(4,1),
    tension character varying(10),
    statut character varying(30)
);


ALTER TABLE staging.stg_urgences OWNER TO hospital_admin;

--
-- Name: TABLE stg_urgences; Type: COMMENT; Schema: staging; Owner: hospital_admin
--

COMMENT ON TABLE staging.stg_urgences IS 'Staging brut des admissions urgentes (source JSON)';


--
-- Name: v_dossiers_patients; Type: VIEW; Schema: dwh; Owner: hospital_admin
--

CREATE VIEW dwh.v_dossiers_patients AS
 SELECT dp.patient_id,
    dp.nom,
    dp.prenom,
    dp.sexe,
    dp.age,
    dp.tranche_age,
    dp.ville,
    dp.telephone,
    dp.groupe_sanguin,
    to_char((dp.date_naissance)::timestamp with time zone, 'YYYY-MM-DD'::text) AS date_naissance,
    COALESCE(( SELECT json_agg(json_build_object('consultation_id', sub.consultation_id, 'date', sub.date_complete_text, 'diagnostic', sub.diagnostic, 'medecin', sub.medecin_nom, 'specialite', sub.specialite, 'service', sub.nom_service, 'medicament', sub.nom_medicament, 'duree_minutes', sub.duree_minutes, 'cout', sub.cout_consultation, 'urgence', sub.urgence)) AS json_agg
           FROM ( SELECT fc.patient_key,
                    dc.consultation_id,
                    dc.diagnostic,
                    dm.nom AS medecin_nom,
                    dm.specialite,
                    ds.nom_service,
                    dmed.nom_medicament,
                    fc.duree_minutes,
                    fc.cout_consultation,
                    fc.urgence,
                    to_char((dd.date_complete)::timestamp with time zone, 'YYYY-MM-DD'::text) AS date_complete_text
                   FROM (((((dwh.fact_consultations fc
                     JOIN dwh.dim_consultations dc ON ((fc.consultation_key = dc.consultation_key)))
                     JOIN dwh.dim_medecins dm ON ((fc.medecin_key = dm.medecin_key)))
                     JOIN dwh.dim_services ds ON ((fc.service_key = ds.service_key)))
                     JOIN dwh.dim_medicaments dmed ON ((fc.medicament_key = dmed.medicament_key)))
                     JOIN dwh.dim_dates dd ON ((fc.date_key = dd.date_key)))) sub
          WHERE (sub.patient_key = dp.patient_key)), '[]'::json) AS consultations,
    COALESCE(( SELECT json_agg(json_build_object('analyse_id', a.analyse_id, 'type_analyse', a.type_analyse, 'resultat', a.resultat, 'valeur', a.valeur, 'unite', a.unite, 'date', to_char((a.date_analyse)::timestamp with time zone, 'YYYY-MM-DD'::text))) AS json_agg
           FROM staging.stg_analyses a
          WHERE ((a.patient_id)::text = (dp.patient_id)::text)), '[]'::json) AS analyses,
    COALESCE(( SELECT json_agg(json_build_object('urgence_id', u.urgence_id, 'niveau_urgence', u.niveau_urgence, 'symptomes', u.symptomes, 'temperature', u.temperature, 'tension', u.tension, 'statut', u.statut, 'timestamp', to_char(u.timestamp_urg, 'YYYY-MM-DD HH24:MI:SS'::text))) AS json_agg
           FROM staging.stg_urgences u
          WHERE ((u.patient_id)::text = (dp.patient_id)::text)), '[]'::json) AS urgences
   FROM dwh.dim_patients dp;


ALTER TABLE dwh.v_dossiers_patients OWNER TO hospital_admin;

--
-- Name: VIEW v_dossiers_patients; Type: COMMENT; Schema: dwh; Owner: hospital_admin
--

COMMENT ON VIEW dwh.v_dossiers_patients IS 'Vue prête pour export MongoDB : 1 ligne = 1 dossier patient complet';


--
-- Name: stg_consultations; Type: TABLE; Schema: staging; Owner: hospital_admin
--

CREATE TABLE staging.stg_consultations (
    consultation_id character varying(12) NOT NULL,
    patient_id character varying(10),
    medecin_id character varying(10),
    service_id character varying(10),
    date_consultation date,
    diagnostic character varying(150),
    duree_minutes integer,
    cout_consultation integer,
    urgence character varying(3),
    medicament_id character varying(10)
);


ALTER TABLE staging.stg_consultations OWNER TO hospital_admin;

--
-- Name: TABLE stg_consultations; Type: COMMENT; Schema: staging; Owner: hospital_admin
--

COMMENT ON TABLE staging.stg_consultations IS 'Staging brut des consultations (source TXT, séparateur pipe)';


--
-- Name: stg_medecins; Type: TABLE; Schema: staging; Owner: hospital_admin
--

CREATE TABLE staging.stg_medecins (
    medecin_id character varying(10) NOT NULL,
    nom character varying(100),
    prenom character varying(100),
    specialite character varying(100),
    service_id character varying(10),
    telephone character varying(20),
    email character varying(150)
);


ALTER TABLE staging.stg_medecins OWNER TO hospital_admin;

--
-- Name: TABLE stg_medecins; Type: COMMENT; Schema: staging; Owner: hospital_admin
--

COMMENT ON TABLE staging.stg_medecins IS 'Staging brut des médecins (source XLSX)';


--
-- Name: stg_medicaments; Type: TABLE; Schema: staging; Owner: hospital_admin
--

CREATE TABLE staging.stg_medicaments (
    medicament_id character varying(10) NOT NULL,
    nom_medicament character varying(100),
    categorie character varying(50),
    prix_unitaire integer,
    stock integer,
    fournisseur character varying(100)
);


ALTER TABLE staging.stg_medicaments OWNER TO hospital_admin;

--
-- Name: TABLE stg_medicaments; Type: COMMENT; Schema: staging; Owner: hospital_admin
--

COMMENT ON TABLE staging.stg_medicaments IS 'Staging brut du référentiel médicaments (source CSV)';


--
-- Name: stg_patients; Type: TABLE; Schema: staging; Owner: hospital_admin
--

CREATE TABLE staging.stg_patients (
    patient_id character varying(10) NOT NULL,
    nom character varying(100),
    prenom character varying(100),
    sexe character(1),
    date_naissance date,
    ville character varying(100),
    telephone character varying(20),
    groupe_sanguin character varying(5),
    date_creation date
);


ALTER TABLE staging.stg_patients OWNER TO hospital_admin;

--
-- Name: TABLE stg_patients; Type: COMMENT; Schema: staging; Owner: hospital_admin
--

COMMENT ON TABLE staging.stg_patients IS 'Staging brut des patients (source XML)';


--
-- Name: stg_services; Type: TABLE; Schema: staging; Owner: hospital_admin
--

CREATE TABLE staging.stg_services (
    service_id character varying(10) NOT NULL,
    nom_service character varying(100),
    capacite integer,
    batiment character varying(50),
    etage integer
);


ALTER TABLE staging.stg_services OWNER TO hospital_admin;

--
-- Name: TABLE stg_services; Type: COMMENT; Schema: staging; Owner: hospital_admin
--

COMMENT ON TABLE staging.stg_services IS 'Staging brut des services hospitaliers (source CSV)';


--
-- Name: dim_consultations consultation_key; Type: DEFAULT; Schema: dwh; Owner: hospital_admin
--

ALTER TABLE ONLY dwh.dim_consultations ALTER COLUMN consultation_key SET DEFAULT nextval('dwh.dim_consultations_consultation_key_seq'::regclass);


--
-- Name: dim_dates date_key; Type: DEFAULT; Schema: dwh; Owner: hospital_admin
--

ALTER TABLE ONLY dwh.dim_dates ALTER COLUMN date_key SET DEFAULT nextval('dwh.dim_dates_date_key_seq'::regclass);


--
-- Name: dim_medecins medecin_key; Type: DEFAULT; Schema: dwh; Owner: hospital_admin
--

ALTER TABLE ONLY dwh.dim_medecins ALTER COLUMN medecin_key SET DEFAULT nextval('dwh.dim_medecins_medecin_key_seq'::regclass);


--
-- Name: dim_medicaments medicament_key; Type: DEFAULT; Schema: dwh; Owner: hospital_admin
--

ALTER TABLE ONLY dwh.dim_medicaments ALTER COLUMN medicament_key SET DEFAULT nextval('dwh.dim_medicaments_medicament_key_seq'::regclass);


--
-- Name: dim_patients patient_key; Type: DEFAULT; Schema: dwh; Owner: hospital_admin
--

ALTER TABLE ONLY dwh.dim_patients ALTER COLUMN patient_key SET DEFAULT nextval('dwh.dim_patients_patient_key_seq'::regclass);


--
-- Name: dim_services service_key; Type: DEFAULT; Schema: dwh; Owner: hospital_admin
--

ALTER TABLE ONLY dwh.dim_services ALTER COLUMN service_key SET DEFAULT nextval('dwh.dim_services_service_key_seq'::regclass);


--
-- Name: fact_consultations fact_key; Type: DEFAULT; Schema: dwh; Owner: hospital_admin
--

ALTER TABLE ONLY dwh.fact_consultations ALTER COLUMN fact_key SET DEFAULT nextval('dwh.fact_consultations_fact_key_seq'::regclass);


--
-- Name: dim_consultations dim_consultations_consultation_id_key; Type: CONSTRAINT; Schema: dwh; Owner: hospital_admin
--

ALTER TABLE ONLY dwh.dim_consultations
    ADD CONSTRAINT dim_consultations_consultation_id_key UNIQUE (consultation_id);


--
-- Name: dim_consultations dim_consultations_pkey; Type: CONSTRAINT; Schema: dwh; Owner: hospital_admin
--

ALTER TABLE ONLY dwh.dim_consultations
    ADD CONSTRAINT dim_consultations_pkey PRIMARY KEY (consultation_key);


--
-- Name: dim_dates dim_dates_date_complete_key; Type: CONSTRAINT; Schema: dwh; Owner: hospital_admin
--

ALTER TABLE ONLY dwh.dim_dates
    ADD CONSTRAINT dim_dates_date_complete_key UNIQUE (date_complete);


--
-- Name: dim_dates dim_dates_pkey; Type: CONSTRAINT; Schema: dwh; Owner: hospital_admin
--

ALTER TABLE ONLY dwh.dim_dates
    ADD CONSTRAINT dim_dates_pkey PRIMARY KEY (date_key);


--
-- Name: dim_medecins dim_medecins_medecin_id_key; Type: CONSTRAINT; Schema: dwh; Owner: hospital_admin
--

ALTER TABLE ONLY dwh.dim_medecins
    ADD CONSTRAINT dim_medecins_medecin_id_key UNIQUE (medecin_id);


--
-- Name: dim_medecins dim_medecins_pkey; Type: CONSTRAINT; Schema: dwh; Owner: hospital_admin
--

ALTER TABLE ONLY dwh.dim_medecins
    ADD CONSTRAINT dim_medecins_pkey PRIMARY KEY (medecin_key);


--
-- Name: dim_medicaments dim_medicaments_medicament_id_key; Type: CONSTRAINT; Schema: dwh; Owner: hospital_admin
--

ALTER TABLE ONLY dwh.dim_medicaments
    ADD CONSTRAINT dim_medicaments_medicament_id_key UNIQUE (medicament_id);


--
-- Name: dim_medicaments dim_medicaments_pkey; Type: CONSTRAINT; Schema: dwh; Owner: hospital_admin
--

ALTER TABLE ONLY dwh.dim_medicaments
    ADD CONSTRAINT dim_medicaments_pkey PRIMARY KEY (medicament_key);


--
-- Name: dim_patients dim_patients_patient_id_key; Type: CONSTRAINT; Schema: dwh; Owner: hospital_admin
--

ALTER TABLE ONLY dwh.dim_patients
    ADD CONSTRAINT dim_patients_patient_id_key UNIQUE (patient_id);


--
-- Name: dim_patients dim_patients_pkey; Type: CONSTRAINT; Schema: dwh; Owner: hospital_admin
--

ALTER TABLE ONLY dwh.dim_patients
    ADD CONSTRAINT dim_patients_pkey PRIMARY KEY (patient_key);


--
-- Name: dim_services dim_services_pkey; Type: CONSTRAINT; Schema: dwh; Owner: hospital_admin
--

ALTER TABLE ONLY dwh.dim_services
    ADD CONSTRAINT dim_services_pkey PRIMARY KEY (service_key);


--
-- Name: dim_services dim_services_service_id_key; Type: CONSTRAINT; Schema: dwh; Owner: hospital_admin
--

ALTER TABLE ONLY dwh.dim_services
    ADD CONSTRAINT dim_services_service_id_key UNIQUE (service_id);


--
-- Name: fact_consultations fact_consultations_pkey; Type: CONSTRAINT; Schema: dwh; Owner: hospital_admin
--

ALTER TABLE ONLY dwh.fact_consultations
    ADD CONSTRAINT fact_consultations_pkey PRIMARY KEY (fact_key);


--
-- Name: stg_analyses pk_stg_analyses; Type: CONSTRAINT; Schema: staging; Owner: hospital_admin
--

ALTER TABLE ONLY staging.stg_analyses
    ADD CONSTRAINT pk_stg_analyses PRIMARY KEY (analyse_id);


--
-- Name: stg_consultations pk_stg_consultations; Type: CONSTRAINT; Schema: staging; Owner: hospital_admin
--

ALTER TABLE ONLY staging.stg_consultations
    ADD CONSTRAINT pk_stg_consultations PRIMARY KEY (consultation_id);


--
-- Name: stg_medecins pk_stg_medecins; Type: CONSTRAINT; Schema: staging; Owner: hospital_admin
--

ALTER TABLE ONLY staging.stg_medecins
    ADD CONSTRAINT pk_stg_medecins PRIMARY KEY (medecin_id);


--
-- Name: stg_medicaments pk_stg_medicaments; Type: CONSTRAINT; Schema: staging; Owner: hospital_admin
--

ALTER TABLE ONLY staging.stg_medicaments
    ADD CONSTRAINT pk_stg_medicaments PRIMARY KEY (medicament_id);


--
-- Name: stg_patients pk_stg_patients; Type: CONSTRAINT; Schema: staging; Owner: hospital_admin
--

ALTER TABLE ONLY staging.stg_patients
    ADD CONSTRAINT pk_stg_patients PRIMARY KEY (patient_id);


--
-- Name: stg_services pk_stg_services; Type: CONSTRAINT; Schema: staging; Owner: hospital_admin
--

ALTER TABLE ONLY staging.stg_services
    ADD CONSTRAINT pk_stg_services PRIMARY KEY (service_id);


--
-- Name: stg_urgences pk_stg_urgences; Type: CONSTRAINT; Schema: staging; Owner: hospital_admin
--

ALTER TABLE ONLY staging.stg_urgences
    ADD CONSTRAINT pk_stg_urgences PRIMARY KEY (urgence_id);


--
-- Name: idx_fact_date; Type: INDEX; Schema: dwh; Owner: hospital_admin
--

CREATE INDEX idx_fact_date ON dwh.fact_consultations USING btree (date_key);


--
-- Name: idx_fact_medecin; Type: INDEX; Schema: dwh; Owner: hospital_admin
--

CREATE INDEX idx_fact_medecin ON dwh.fact_consultations USING btree (medecin_key);


--
-- Name: idx_fact_medicament; Type: INDEX; Schema: dwh; Owner: hospital_admin
--

CREATE INDEX idx_fact_medicament ON dwh.fact_consultations USING btree (medicament_key);


--
-- Name: idx_fact_patient; Type: INDEX; Schema: dwh; Owner: hospital_admin
--

CREATE INDEX idx_fact_patient ON dwh.fact_consultations USING btree (patient_key);


--
-- Name: idx_fact_service; Type: INDEX; Schema: dwh; Owner: hospital_admin
--

CREATE INDEX idx_fact_service ON dwh.fact_consultations USING btree (service_key);


--
-- Name: fact_consultations fact_consultations_consultation_key_fkey; Type: FK CONSTRAINT; Schema: dwh; Owner: hospital_admin
--

ALTER TABLE ONLY dwh.fact_consultations
    ADD CONSTRAINT fact_consultations_consultation_key_fkey FOREIGN KEY (consultation_key) REFERENCES dwh.dim_consultations(consultation_key);


--
-- Name: fact_consultations fact_consultations_date_key_fkey; Type: FK CONSTRAINT; Schema: dwh; Owner: hospital_admin
--

ALTER TABLE ONLY dwh.fact_consultations
    ADD CONSTRAINT fact_consultations_date_key_fkey FOREIGN KEY (date_key) REFERENCES dwh.dim_dates(date_key);


--
-- Name: fact_consultations fact_consultations_medecin_key_fkey; Type: FK CONSTRAINT; Schema: dwh; Owner: hospital_admin
--

ALTER TABLE ONLY dwh.fact_consultations
    ADD CONSTRAINT fact_consultations_medecin_key_fkey FOREIGN KEY (medecin_key) REFERENCES dwh.dim_medecins(medecin_key);


--
-- Name: fact_consultations fact_consultations_medicament_key_fkey; Type: FK CONSTRAINT; Schema: dwh; Owner: hospital_admin
--

ALTER TABLE ONLY dwh.fact_consultations
    ADD CONSTRAINT fact_consultations_medicament_key_fkey FOREIGN KEY (medicament_key) REFERENCES dwh.dim_medicaments(medicament_key);


--
-- Name: fact_consultations fact_consultations_patient_key_fkey; Type: FK CONSTRAINT; Schema: dwh; Owner: hospital_admin
--

ALTER TABLE ONLY dwh.fact_consultations
    ADD CONSTRAINT fact_consultations_patient_key_fkey FOREIGN KEY (patient_key) REFERENCES dwh.dim_patients(patient_key);


--
-- Name: fact_consultations fact_consultations_service_key_fkey; Type: FK CONSTRAINT; Schema: dwh; Owner: hospital_admin
--

ALTER TABLE ONLY dwh.fact_consultations
    ADD CONSTRAINT fact_consultations_service_key_fkey FOREIGN KEY (service_key) REFERENCES dwh.dim_services(service_key);


--
-- PostgreSQL database dump complete
--

\unrestrict w20059SC3OfbcD3N5ie6HMvblMmhcjj6Ny6Do73TaAqgL7f7euyQNkzStkRc7Sl

