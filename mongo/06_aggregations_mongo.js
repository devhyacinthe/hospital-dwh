
use("hospital_dwh");

print("===================================================================");
print(" ANALYSES DECISIONNELLES - HOPITAL DE TOKOIN");
print("===================================================================");
print(" Collection : dossiers_patients  (" + db.dossiers_patients.countDocuments() + " documents)");
print("===================================================================\n");


// 1 : Patients par service
//   Combien de patients distincts ont consulte dans chaque service ?

print("\n--- 1. PATIENTS PAR SERVICE ---\n");

db.dossiers_patients.aggregate([
    { $unwind: "$consultations" },
    { $group: {
        _id: "$consultations.service",
        patients_distincts: { $addToSet: "$patient_id" },
        nb_consultations: { $sum: 1 }
    }},
    { $project: {
        service: "$_id", _id: 0,
        nb_patients_distincts: { $size: "$patients_distincts" },
        nb_consultations: 1
    }},
    { $sort: { nb_consultations: -1 } }
]).forEach(printjson);



// 2 : Urgences critiques (repartition par niveau)
//   + temperature moyenne et nombre par statut

print("\n--- 2. URGENCES PAR NIVEAU DE CRITICITE ---\n");

db.dossiers_patients.aggregate([
    { $unwind: "$urgences" },
    { $group: {
        _id: "$urgences.niveau_urgence",
        nb_urgences: { $sum: 1 },
        temp_moyenne: { $avg: "$urgences.temperature" }
    }},
    { $project: {
        niveau: "$_id", _id: 0,
        nb_urgences: 1,
        temp_moyenne: { $round: ["$temp_moyenne", 1] }
    }},
    { $sort: { nb_urgences: -1 } }
]).forEach(printjson);



// 3 : Couts moyens par service
//   Cout moyen + total + nombre de consultations

print("\n--- 3. COUT MOYEN PAR SERVICE ---\n");

db.dossiers_patients.aggregate([
    { $unwind: "$consultations" },
    { $group: {
        _id: "$consultations.service",
        cout_moyen: { $avg: "$consultations.cout" },
        cout_total: { $sum: "$consultations.cout" },
        nb_consultations: { $sum: 1 }
    }},
    { $project: {
        service: "$_id", _id: 0,
        cout_moyen: { $round: ["$cout_moyen", 0] },
        cout_total: 1,
        nb_consultations: 1
    }},
    { $sort: { cout_moyen: -1 } }
]).forEach(printjson);


// 4 : Consultations par medecin (Top 10)

print("\n--- 4. TOP 10 MEDECINS PAR NOMBRE DE CONSULTATIONS ---\n");

db.dossiers_patients.aggregate([
    { $unwind: "$consultations" },
    { $group: {
        _id: {
            medecin: "$consultations.medecin",
            specialite: "$consultations.specialite"
        },
        nb_consultations: { $sum: 1 },
        duree_moy: { $avg: "$consultations.duree_minutes" },
        cout_moy:  { $avg: "$consultations.cout" }
    }},
    { $project: {
        medecin: "$_id.medecin",
        specialite: "$_id.specialite",
        _id: 0,
        nb_consultations: 1,
        duree_moy: { $round: ["$duree_moy", 1] },
        cout_moy:  { $round: ["$cout_moy", 0] }
    }},
    { $sort: { nb_consultations: -1 } },
    { $limit: 10 }
]).forEach(printjson);



// 5 : Patients les plus critiques (Top 10)
//   Critere : nombre d'urgences "Critique" puis nombre total d'urgences
print("\n--- 5. TOP 10 PATIENTS LES PLUS CRITIQUES ---\n");

db.dossiers_patients.aggregate([
    { $match: { urgences: { $ne: [] } } },
    { $project: {
        patient_id: 1, nom: 1, prenom: 1, tranche_age: 1, ville: 1, _id: 0,
        nb_urgences: { $size: "$urgences" },
        nb_urgences_critiques: {
            $size: { $filter: {
                input: "$urgences", as: "u",
                cond: { $eq: ["$$u.niveau_urgence", "Critique"] }
            }}
        },
        nb_consultations_urgentes: {
            $size: { $filter: {
                input: "$consultations", as: "c",
                cond: { $eq: ["$$c.urgence", "Oui"] }
            }}
        }
    }},
    { $sort: { nb_urgences_critiques: -1, nb_urgences: -1 } },
    { $limit: 10 }
]).forEach(printjson);



// 6. Repartition patients par tranche d'age
print("\n--- 6. REPARTITION DES PATIENTS PAR TRANCHE D'AGE ---\n");
db.dossiers_patients.aggregate([
    { $group: {
        _id: "$tranche_age",
        nb_patients: { $sum: 1 },
        age_moyen: { $avg: "$age" }
    }},
    { $project: {
        tranche_age: "$_id", _id: 0,
        nb_patients: 1,
        age_moyen: { $round: ["$age_moyen", 1] }
    }},
    { $sort: { nb_patients: -1 } }
]).forEach(printjson);

// 7. Top 10 medicaments les plus prescrits
print("\n--- 7. TOP 10 MEDICAMENTS LES PLUS PRESCRITS ---\n");
db.dossiers_patients.aggregate([
    { $unwind: "$consultations" },
    { $group: {
        _id: "$consultations.medicament",
        nb_prescriptions: { $sum: 1 }
    }},
    { $project: { medicament: "$_id", nb_prescriptions: 1, _id: 0 } },
    { $sort: { nb_prescriptions: -1 } },
    { $limit: 10 }
]).forEach(printjson);

// 8. Repartition par ville (top 10)
print("\n--- 8. TOP 10 VILLES (par nombre de patients) ---\n");
db.dossiers_patients.aggregate([
    { $group: { _id: "$ville", nb_patients: { $sum: 1 } } },
    { $project: { ville: "$_id", nb_patients: 1, _id: 0 } },
    { $sort: { nb_patients: -1 } },
    { $limit: 10 }
]).forEach(printjson);

print("\n===================================================================");
print(" FIN DES ANALYSES");
print("===================================================================\n");