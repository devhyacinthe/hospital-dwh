
-- ----------------------------------------------------------------------------
-- Schéma dédié au staging (étape d'ingestion brute) : tables avec types simples, sans contraintes de clé étrangère.
-- ----------------------------------------------------------------------------
CREATE SCHEMA IF NOT EXISTS staging;

-- On se place dans le schéma staging pour la suite
SET search_path TO staging;

DROP TABLE IF EXISTS stg_patients CASCADE;
CREATE TABLE stg_patients (
    patient_id       VARCHAR(10)  NOT NULL,
    nom              VARCHAR(100),
    prenom           VARCHAR(100),
    sexe             CHAR(1),                 -- 'M' ou 'F'
    date_naissance   DATE,
    ville            VARCHAR(100),
    telephone        VARCHAR(20),
    groupe_sanguin   VARCHAR(5),              -- AB+, B+, O-, etc.
    date_creation    DATE,
    CONSTRAINT pk_stg_patients PRIMARY KEY (patient_id)
);
COMMENT ON TABLE stg_patients IS 'Staging brut des patients (source XML)';


DROP TABLE IF EXISTS stg_medecins CASCADE;
CREATE TABLE stg_medecins (
    medecin_id   VARCHAR(10)  NOT NULL,
    nom          VARCHAR(100),
    prenom       VARCHAR(100),
    specialite   VARCHAR(100),
    service_id   VARCHAR(10),
    telephone    VARCHAR(20),
    email        VARCHAR(150),
    CONSTRAINT pk_stg_medecins PRIMARY KEY (medecin_id)
);
COMMENT ON TABLE stg_medecins IS 'Staging brut des médecins (source XLSX)';


DROP TABLE IF EXISTS stg_services CASCADE;
CREATE TABLE stg_services (
    service_id    VARCHAR(10)  NOT NULL,
    nom_service   VARCHAR(100),
    capacite      INTEGER,
    batiment      VARCHAR(50),
    etage         INTEGER,
    CONSTRAINT pk_stg_services PRIMARY KEY (service_id)
);
COMMENT ON TABLE stg_services IS 'Staging brut des services hospitaliers (source CSV)';



DROP TABLE IF EXISTS stg_medicaments CASCADE;
CREATE TABLE stg_medicaments (
    medicament_id    VARCHAR(10)  NOT NULL,
    nom_medicament   VARCHAR(100),
    categorie        VARCHAR(50),
    prix_unitaire    INTEGER,            -- en FCFA
    stock            INTEGER,
    fournisseur      VARCHAR(100),
    CONSTRAINT pk_stg_medicaments PRIMARY KEY (medicament_id)
);
COMMENT ON TABLE stg_medicaments IS 'Staging brut du référentiel médicaments (source CSV)';


DROP TABLE IF EXISTS stg_consultations CASCADE;
CREATE TABLE stg_consultations (
    consultation_id    VARCHAR(12)  NOT NULL,
    patient_id         VARCHAR(10),
    medecin_id         VARCHAR(10),
    service_id         VARCHAR(10),
    date_consultation  DATE,
    diagnostic         VARCHAR(150),
    duree_minutes      INTEGER,
    cout_consultation  INTEGER,            -- en FCFA
    urgence            VARCHAR(3),         -- 'Oui' / 'Non'
    medicament_id      VARCHAR(10),
    CONSTRAINT pk_stg_consultations PRIMARY KEY (consultation_id)
);
COMMENT ON TABLE stg_consultations IS 'Staging brut des consultations (source TXT, séparateur pipe)';


DROP TABLE IF EXISTS stg_analyses CASCADE;
CREATE TABLE stg_analyses (
    analyse_id        VARCHAR(12)  NOT NULL,
    consultation_id   VARCHAR(12),
    patient_id        VARCHAR(10),
    type_analyse      VARCHAR(100),
    resultat          VARCHAR(50),        -- Normal, Anormal, Critique, Positif, Négatif
    valeur            NUMERIC(10,2),
    unite             VARCHAR(20),
    date_analyse      DATE,
    CONSTRAINT pk_stg_analyses PRIMARY KEY (analyse_id)
);
COMMENT ON TABLE stg_analyses IS 'Staging brut des résultats de laboratoire (source CSV)';



DROP TABLE IF EXISTS stg_urgences CASCADE;
CREATE TABLE stg_urgences (
    urgence_id       VARCHAR(12)  NOT NULL,
    patient_id       VARCHAR(10),
    service_id       VARCHAR(10),
    niveau_urgence   VARCHAR(20),        -- Faible, Moyen, Élevé, Critique
    timestamp_urg    TIMESTAMP,
    symptomes        VARCHAR(150),
    temperature      NUMERIC(4,1),
    tension          VARCHAR(10),        -- ex: '9/10'
    statut           VARCHAR(30),        -- En attente, Pris en charge, Stabilisé...
    CONSTRAINT pk_stg_urgences PRIMARY KEY (urgence_id)
);
COMMENT ON TABLE stg_urgences IS 'Staging brut des admissions urgentes (source JSON)';


--Verification : lister les tables du schéma staging
SELECT table_name
FROM information_schema.tables
WHERE table_schema = 'staging'
ORDER BY table_name;