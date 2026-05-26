# 🏥 Projet Hospital-DWH — Hôpital de Tokoin (Lomé, Togo)

Architecture Big Data hospitalière — Master IA & BD, UL/EPL — INF2223 (2025-2026)

---

## 📦 Services déployés

| Service                      | Port hôte (Windows) | URL/Accès                             |
| ---------------------------- | ------------------- | ------------------------------------- |
| PostgreSQL                   | `5432`              | `localhost:5432` (DB: `hospital_dwh`) |
| **Adminer** (UI PostgreSQL)  | `8080`              | http://localhost:8080                 |
| MongoDB                      | `27017`             | `localhost:27017`                     |
| **Mongo Express** (UI Mongo) | `8081`              | http://localhost:8081                 |
| Zookeeper                    | `2181`              | `localhost:2181`                      |
| Kafka                        | `9092`              | `localhost:9092`                      |
| Kafka-UI                     | `8085`              | http://localhost:8085                 |
| Metabase                     | `3000`              | http://localhost:3000                 |

---

## 🚀 Démarrage (Windows / PowerShell)

### 1. Prérequis

- **Docker Desktop** installé et démarré (WSL2 activé)
- Au moins **8 Go de RAM** allouée à Docker

### 2. Cloner / placer le projet

```powershell
cd C:\projets\hospital-dwh
```

### 3. Démarrer toute la pile

```powershell
docker compose up -d
```

### 4. Vérifier l'état des conteneurs

```powershell
docker compose ps
```

Tous les services doivent être à l'état **`running`** ou **`healthy`**.

### 5. Voir les logs (optionnel)

```powershell
docker compose logs -f postgres
docker compose logs -f kafka
```

### 6. Arrêter

```powershell
docker compose down          # Arrêt simple (données conservées)
docker compose down -v       # Arrêt + suppression des volumes (RESET total)
```

---

## ✅ Tests de connectivité

### PostgreSQL

```powershell
docker exec -it hospital_postgres psql -U hospital_admin -d hospital_dwh -c "SELECT version();"
```

### MongoDB

```powershell
docker exec -it hospital_mongodb mongosh -u hospital_admin -p tokoin2026 --authenticationDatabase admin --eval "db.runCommand({ ping: 1 })"
```

### Kafka — créer un topic test

```powershell
docker exec -it hospital_kafka kafka-topics --bootstrap-server kafka:29092 --create --topic test-urgences --partitions 1 --replication-factor 1
docker exec -it hospital_kafka kafka-topics --bootstrap-server kafka:29092 --list
```

### Metabase

Ouvrir le navigateur : http://localhost:3000
(Au premier lancement : créer un compte admin)

### Adminer (UI PostgreSQL)

Ouvrir : http://localhost:8080

| Champ           | Valeur           |
| --------------- | ---------------- |
| Système         | PostgreSQL       |
| Serveur         | `postgres`       |
| Utilisateur     | `hospital_admin` |
| Mot de passe    | `tokoin2026`     |
| Base de données | `hospital_dwh`   |

### Mongo Express (UI MongoDB)

Ouvrir : http://localhost:8081

- **Basic Auth** : `hospital_admin` / `tokoin2026`

### Kafka UI

Ouvrir : http://localhost:8085

---

## 🔌 Connexion depuis Talend Open Studio (Windows hôte)

Talend tourne **hors** de Docker. Il se connecte à PostgreSQL via le port exposé :

| Paramètre | Valeur           |
| --------- | ---------------- |
| Host      | `localhost`      |
| Port      | `5432`           |
| Database  | `hospital_dwh`   |
| Schema    | `public`         |
| Username  | `hospital_admin` |
| Password  | `tokoin2026`     |

---

## 📁 Structure du projet

```
hospital-dwh/
├── docker-compose.yml      ← Configuration des services
├── .env                    ← Credentials (à ne pas commiter)
├── README.md
├── data/                   ← Fichiers sources hospitaliers
├── sql/                    ← Scripts SQL (init, dim, fact, KPI)
├── talend/                 ← Jobs Talend exportés
├── mongo/                  ← Scripts MongoDB
└── captures/               ← Captures pour le rapport PDF
```
