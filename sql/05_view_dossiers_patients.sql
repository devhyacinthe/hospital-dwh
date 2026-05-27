
DROP VIEW IF EXISTS dwh.v_dossiers_patients CASCADE;

CREATE VIEW dwh.v_dossiers_patients AS
SELECT
    -- Informations patient (niveau racine du document)
    dp.patient_id,
    dp.nom,
    dp.prenom,
    dp.sexe,
    dp.age,
    dp.tranche_age,
    dp.ville,
    dp.telephone,
    dp.groupe_sanguin,
    TO_CHAR(dp.date_naissance, 'YYYY-MM-DD') AS date_naissance,

    -- Tableau imbriqué : consultations
    COALESCE(
      (SELECT json_agg(json_build_object(
            'consultation_id', sub.consultation_id,
            'date',           sub.date_complete_text,
            'diagnostic',     sub.diagnostic,
            'medecin',        sub.medecin_nom,
            'specialite',     sub.specialite,
            'service',        sub.nom_service,
            'medicament',     sub.nom_medicament,
            'duree_minutes',  sub.duree_minutes,
            'cout',           sub.cout_consultation,
            'urgence',        sub.urgence))
       FROM (
            SELECT fc.patient_key,
                   dc.consultation_id, dc.diagnostic,
                   dm.nom AS medecin_nom, dm.specialite,
                   ds.nom_service, dmed.nom_medicament,
                   fc.duree_minutes, fc.cout_consultation, fc.urgence,
                   TO_CHAR(dd.date_complete, 'YYYY-MM-DD') AS date_complete_text
            FROM dwh.fact_consultations fc
            JOIN dwh.dim_consultations dc ON fc.consultation_key = dc.consultation_key
            JOIN dwh.dim_medecins      dm ON fc.medecin_key      = dm.medecin_key
            JOIN dwh.dim_services      ds ON fc.service_key      = ds.service_key
            JOIN dwh.dim_medicaments dmed ON fc.medicament_key   = dmed.medicament_key
            JOIN dwh.dim_dates         dd ON fc.date_key         = dd.date_key
       ) sub
       WHERE sub.patient_key = dp.patient_key
      ), '[]'::json
    ) AS consultations,

    -- Tableau imbriqué : analyses
    COALESCE(
      (SELECT json_agg(json_build_object(
            'analyse_id',   a.analyse_id,
            'type_analyse', a.type_analyse,
            'resultat',     a.resultat,
            'valeur',       a.valeur,
            'unite',        a.unite,
            'date',         TO_CHAR(a.date_analyse, 'YYYY-MM-DD')))
       FROM staging.stg_analyses a
       WHERE a.patient_id = dp.patient_id
      ), '[]'::json
    ) AS analyses,

    -- Tableau imbriqué : urgences
    COALESCE(
      (SELECT json_agg(json_build_object(
            'urgence_id',     u.urgence_id,
            'niveau_urgence', u.niveau_urgence,
            'symptomes',      u.symptomes,
            'temperature',    u.temperature,
            'tension',        u.tension,
            'statut',         u.statut,
            'timestamp',      TO_CHAR(u.timestamp_urg, 'YYYY-MM-DD HH24:MI:SS')))
       FROM staging.stg_urgences u
       WHERE u.patient_id = dp.patient_id
      ), '[]'::json
    ) AS urgences

FROM dwh.dim_patients dp;

COMMENT ON VIEW dwh.v_dossiers_patients IS 'Vue prête pour export MongoDB : 1 ligne = 1 dossier patient complet';

-- Vérification
SELECT COUNT(*) AS nb_dossiers FROM dwh.v_dossiers_patients;