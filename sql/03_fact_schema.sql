
SET search_path TO dwh;

DROP TABLE IF EXISTS dwh.fact_consultations CASCADE;
CREATE TABLE dwh.fact_consultations (
    fact_key           SERIAL PRIMARY KEY,           -- clé technique du fait

    -- Clés étrangères vers les dimensions
    consultation_key   INTEGER REFERENCES dwh.dim_consultations(consultation_key),
    patient_key        INTEGER REFERENCES dwh.dim_patients(patient_key),
    medecin_key        INTEGER REFERENCES dwh.dim_medecins(medecin_key),
    service_key        INTEGER REFERENCES dwh.dim_services(service_key),
    medicament_key     INTEGER REFERENCES dwh.dim_medicaments(medicament_key),
    date_key           INTEGER REFERENCES dwh.dim_dates(date_key),

    -- Mesures (faits numériques analysables)
    duree_minutes      INTEGER,
    cout_consultation  INTEGER,                      -- en FCFA

    -- Indicateur
    urgence            VARCHAR(3)                     -- Oui / Non
);
COMMENT ON TABLE dwh.fact_consultations IS 'Table de faits centrale : une ligne par consultation';


CREATE INDEX idx_fact_patient    ON dwh.fact_consultations(patient_key);
CREATE INDEX idx_fact_medecin    ON dwh.fact_consultations(medecin_key);
CREATE INDEX idx_fact_service    ON dwh.fact_consultations(service_key);
CREATE INDEX idx_fact_medicament ON dwh.fact_consultations(medicament_key);
CREATE INDEX idx_fact_date       ON dwh.fact_consultations(date_key);


-- Verification de la création de la table de faits 
SELECT table_name
FROM information_schema.tables
WHERE table_schema = 'dwh' AND table_name = 'fact_consultations';