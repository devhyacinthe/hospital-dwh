
SET search_path TO dwh;

-- ============================================================================
--  TABLE ANALYTIQUE ENRICHIE
-- ============================================================================
DROP TABLE IF EXISTS dwh.analytics_consultations CASCADE;

CREATE TABLE dwh.analytics_consultations AS
SELECT
    f.fact_key,
    -- Attributs patient
    dp.patient_id, dp.nom AS patient_nom, dp.prenom AS patient_prenom,
    dp.sexe, dp.age, dp.tranche_age, dp.ville,
    -- Attributs médecin
    dm.medecin_id, dm.nom AS medecin_nom, dm.specialite,
    -- Attributs service
    ds.service_id, ds.nom_service,
    -- Attributs médicament
    dmed.medicament_id, dmed.nom_medicament, dmed.categorie AS categorie_medicament,
    -- Attributs consultation / date
    dc.consultation_id, dc.diagnostic,
    dd.date_complete, dd.annee, dd.mois, dd.nom_mois, dd.trimestre,
    -- Mesures
    f.duree_minutes, f.cout_consultation, f.urgence,
    -- ---- FONCTIONS ANALYTIQUES ----
    ROW_NUMBER() OVER (ORDER BY f.cout_consultation DESC)                              AS rang_cout_global,
    RANK()       OVER (PARTITION BY ds.service_key ORDER BY f.cout_consultation DESC)  AS rang_cout_service,
    ROUND(AVG(f.cout_consultation) OVER (PARTITION BY ds.service_key), 0)              AS cout_moyen_service,
    ROUND(AVG(f.duree_minutes)     OVER (PARTITION BY dm.medecin_key), 1)              AS duree_moy_medecin,
    MAX(f.cout_consultation)       OVER (PARTITION BY ds.service_key)                  AS cout_max_service,
    MIN(f.cout_consultation)       OVER (PARTITION BY ds.service_key)                  AS cout_min_service
FROM dwh.fact_consultations f
JOIN dwh.dim_patients      dp   ON f.patient_key      = dp.patient_key
JOIN dwh.dim_medecins      dm   ON f.medecin_key      = dm.medecin_key
JOIN dwh.dim_services      ds   ON f.service_key      = ds.service_key
JOIN dwh.dim_medicaments   dmed ON f.medicament_key   = dmed.medicament_key
JOIN dwh.dim_consultations dc   ON f.consultation_key = dc.consultation_key
JOIN dwh.dim_dates         dd   ON f.date_key         = dd.date_key;

COMMENT ON TABLE dwh.analytics_consultations IS 'Table analytique enrichie : 1 ligne par consultation + KPI calculés';

-- ============================================================================
-- VUES KPI (les 8 indicateurs demandés)
-- ============================================================================

-- KPI 1 : Consultations par service ------------------------------------------
DROP VIEW IF EXISTS dwh.kpi_consultations_par_service CASCADE;
CREATE VIEW dwh.kpi_consultations_par_service AS
SELECT
    ds.nom_service,
    COUNT(*)                                   AS nb_consultations,
    ROUND(AVG(f.cout_consultation), 0)         AS cout_moyen,
    ROUND(AVG(f.duree_minutes), 1)             AS duree_moyenne,
    RANK() OVER (ORDER BY COUNT(*) DESC)       AS rang
FROM dwh.fact_consultations f
JOIN dwh.dim_services ds ON f.service_key = ds.service_key
GROUP BY ds.nom_service
ORDER BY nb_consultations DESC;

-- KPI 2 : Consultations par médecin ------------------------------------------
DROP VIEW IF EXISTS dwh.kpi_consultations_par_medecin CASCADE;
CREATE VIEW dwh.kpi_consultations_par_medecin AS
SELECT
    dm.medecin_id,
    dm.nom AS medecin_nom,
    dm.specialite,
    COUNT(*)                              AS nb_consultations,
    ROUND(AVG(f.duree_minutes), 1)        AS duree_moyenne,
    RANK() OVER (ORDER BY COUNT(*) DESC)  AS rang
FROM dwh.fact_consultations f
JOIN dwh.dim_medecins dm ON f.medecin_key = dm.medecin_key
GROUP BY dm.medecin_id, dm.nom, dm.specialite
ORDER BY nb_consultations DESC;

-- KPI 3 : Durée moyenne de consultation (global + par service) ---------------
DROP VIEW IF EXISTS dwh.kpi_duree_moyenne CASCADE;
CREATE VIEW dwh.kpi_duree_moyenne AS
SELECT
    ds.nom_service,
    ROUND(AVG(f.duree_minutes), 1) AS duree_moyenne,
    MIN(f.duree_minutes)           AS duree_min,
    MAX(f.duree_minutes)           AS duree_max
FROM dwh.fact_consultations f
JOIN dwh.dim_services ds ON f.service_key = ds.service_key
GROUP BY ds.nom_service
ORDER BY duree_moyenne DESC;

-- KPI 4 : Taux d'urgences (par service) --------------------------------------
DROP VIEW IF EXISTS dwh.kpi_taux_urgences CASCADE;
CREATE VIEW dwh.kpi_taux_urgences AS
SELECT
    ds.nom_service,
    COUNT(*)                                                          AS total,
    COUNT(*) FILTER (WHERE f.urgence = 'Oui')                         AS nb_urgences,
    ROUND(100.0 * COUNT(*) FILTER (WHERE f.urgence = 'Oui') / COUNT(*), 1) AS taux_urgence_pct
FROM dwh.fact_consultations f
JOIN dwh.dim_services ds ON f.service_key = ds.service_key
GROUP BY ds.nom_service
ORDER BY taux_urgence_pct DESC;

-- KPI 5 : Coût moyen de traitement (par service et global) -------------------
DROP VIEW IF EXISTS dwh.kpi_cout_moyen CASCADE;
CREATE VIEW dwh.kpi_cout_moyen AS
SELECT
    ds.nom_service,
    ROUND(AVG(f.cout_consultation), 0) AS cout_moyen,
    MIN(f.cout_consultation)           AS cout_min,
    MAX(f.cout_consultation)           AS cout_max,
    SUM(f.cout_consultation)           AS cout_total
FROM dwh.fact_consultations f
JOIN dwh.dim_services ds ON f.service_key = ds.service_key
GROUP BY ds.nom_service
ORDER BY cout_moyen DESC;

-- KPI 6 : Médicaments les plus prescrits -------------------------------------
DROP VIEW IF EXISTS dwh.kpi_medicaments_prescrits CASCADE;
CREATE VIEW dwh.kpi_medicaments_prescrits AS
SELECT
    dmed.nom_medicament,
    dmed.categorie,
    COUNT(*)                                AS nb_prescriptions,
    ROW_NUMBER() OVER (ORDER BY COUNT(*) DESC) AS rang
FROM dwh.fact_consultations f
JOIN dwh.dim_medicaments dmed ON f.medicament_key = dmed.medicament_key
GROUP BY dmed.nom_medicament, dmed.categorie
ORDER BY nb_prescriptions DESC;

-- KPI 7 : Patients critiques --------------------------------------------------
--   Définition : patients avec le plus de consultations en urgence
DROP VIEW IF EXISTS dwh.kpi_patients_critiques CASCADE;
CREATE VIEW dwh.kpi_patients_critiques AS
SELECT
    dp.patient_id,
    dp.nom AS patient_nom,
    dp.prenom AS patient_prenom,
    dp.tranche_age,
    COUNT(*)                                                          AS nb_consultations,
    COUNT(*) FILTER (WHERE f.urgence = 'Oui')                         AS nb_urgences,
    ROUND(AVG(f.cout_consultation), 0)                               AS cout_moyen,
    RANK() OVER (ORDER BY COUNT(*) FILTER (WHERE f.urgence = 'Oui') DESC) AS rang_criticite
FROM dwh.fact_consultations f
JOIN dwh.dim_patients dp ON f.patient_key = dp.patient_key
GROUP BY dp.patient_id, dp.nom, dp.prenom, dp.tranche_age
HAVING COUNT(*) FILTER (WHERE f.urgence = 'Oui') > 0
ORDER BY nb_urgences DESC, nb_consultations DESC;

-- KPI 8 : Services les plus sollicités ---------------------------------------
--   (vue synthétique combinant volume, coût et urgences)
DROP VIEW IF EXISTS dwh.kpi_services_sollicites CASCADE;
CREATE VIEW dwh.kpi_services_sollicites AS
SELECT
    ds.nom_service,
    ds.capacite,
    COUNT(*)                                          AS nb_consultations,
    COUNT(*) FILTER (WHERE f.urgence = 'Oui')         AS nb_urgences,
    ROUND(AVG(f.cout_consultation), 0)                AS cout_moyen,
    ROUND(AVG(f.duree_minutes), 1)                    AS duree_moyenne,
    RANK() OVER (ORDER BY COUNT(*) DESC)              AS rang_sollicitation
FROM dwh.fact_consultations f
JOIN dwh.dim_services ds ON f.service_key = ds.service_key
GROUP BY ds.nom_service, ds.capacite
ORDER BY nb_consultations DESC;


-- VERIFICATION : lister la table analytique et les vues créées
SELECT 'TABLE' AS type, table_name AS objet
FROM information_schema.tables
WHERE table_schema = 'dwh' AND table_name = 'analytics_consultations'
UNION ALL
SELECT 'VIEW', table_name
FROM information_schema.views
WHERE table_schema = 'dwh' AND table_name LIKE 'kpi_%'
ORDER BY type, objet;