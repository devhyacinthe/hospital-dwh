
CREATE SCHEMA IF NOT EXISTS dwh; -- Schéma dédié au Data Warehouse

SET search_path TO dwh;

DROP TABLE IF EXISTS dwh.dim_services CASCADE;
CREATE TABLE dwh.dim_services (
    service_key   SERIAL PRIMARY KEY,       -- clé technique auto-incrémentée
    service_id    VARCHAR(10) UNIQUE,       -- clé métier d'origine
    nom_service   VARCHAR(100),
    capacite      INTEGER,
    batiment      VARCHAR(50),
    etage         INTEGER
);
COMMENT ON TABLE dwh.dim_services IS 'Dimension des services hospitaliers';


DROP TABLE IF EXISTS dwh.dim_patients CASCADE;
CREATE TABLE dwh.dim_patients (
    patient_key      SERIAL PRIMARY KEY,
    patient_id       VARCHAR(10) UNIQUE,
    nom              VARCHAR(100),
    prenom           VARCHAR(100),
    sexe             CHAR(1),
    date_naissance   DATE,
    age              INTEGER,
    tranche_age      VARCHAR(20),           -- Enfant / Adulte / Senior
    ville            VARCHAR(100),
    telephone        VARCHAR(20),
    groupe_sanguin   VARCHAR(5),
    date_creation    DATE
);
COMMENT ON TABLE dwh.dim_patients IS 'Dimension des patients';

DROP TABLE IF EXISTS dwh.dim_medecins CASCADE;
CREATE TABLE dwh.dim_medecins (
    medecin_key   SERIAL PRIMARY KEY,
    medecin_id    VARCHAR(10) UNIQUE,
    nom           VARCHAR(100),
    prenom        VARCHAR(100),
    specialite    VARCHAR(100),
    service_id    VARCHAR(10),
    telephone     VARCHAR(20),
    email         VARCHAR(150)
);
COMMENT ON TABLE dwh.dim_medecins IS 'Dimension des médecins';


DROP TABLE IF EXISTS dwh.dim_medicaments CASCADE;
CREATE TABLE dwh.dim_medicaments (
    medicament_key   SERIAL PRIMARY KEY,
    medicament_id    VARCHAR(10) UNIQUE,
    nom_medicament   VARCHAR(100),
    categorie        VARCHAR(50),
    prix_unitaire    INTEGER,
    stock            INTEGER,
    fournisseur      VARCHAR(100)
);
COMMENT ON TABLE dwh.dim_medicaments IS 'Dimension du référentiel médicaments';


DROP TABLE IF EXISTS dwh.dim_dates CASCADE;
CREATE TABLE dwh.dim_dates (
    date_key       SERIAL PRIMARY KEY,
    date_complete  DATE UNIQUE,
    jour           INTEGER,
    mois           INTEGER,
    nom_mois       VARCHAR(20),
    trimestre      INTEGER,
    annee          INTEGER,
    jour_semaine   VARCHAR(20)
);
COMMENT ON TABLE dwh.dim_dates IS 'Dimension temps (calendrier analytique)';


DROP TABLE IF EXISTS dwh.dim_consultations CASCADE;
CREATE TABLE dwh.dim_consultations (
    consultation_key   SERIAL PRIMARY KEY,
    consultation_id    VARCHAR(12) UNIQUE,
    diagnostic         VARCHAR(150),
    urgence            VARCHAR(3),          -- Oui / Non
    date_consultation  DATE
);
COMMENT ON TABLE dwh.dim_consultations IS 'Dimension descriptive des consultations';


-- Verification de la création des tables de dimensions
SELECT table_name
FROM information_schema.tables
WHERE table_schema = 'dwh'
  AND table_name LIKE 'dim_%'
ORDER BY table_name;