# 🛴 EcoRide — Application de Location de Trottinettes Électriques

> **Move green. Move free.**  
> Plateforme complète de location de trottinettes électriques pour la mobilité urbaine éco-responsable.

---

## 📁 Structure du Projet

```
ecoride/
├── backend/              # Spring Boot + MySQL (API REST + JWT)
├── frontend-admin/       # React + Vite (Tableau de bord Admin)
├── mobile/               # Flutter (Application Mobile iOS/Android)
├── SKILL.md              # Guide technique du projet
└── README.md             # Ce fichier
```

---

## 🚀 Démarrage Rapide

### Prérequis

| Outil | Version minimale |
|-------|-----------------|
| Java (JDK) | 17+ |
| Maven | 3.8+ |
| MySQL | 8.0+ |
| Node.js | 18+ |
| Flutter SDK | 3.10+ |
| Dart SDK | 3.0+ |

---

## ⚙️ Backend — Spring Boot

```bash
cd backend

# 1. Créer la base de données MySQL
mysql -u root -p
CREATE DATABASE ecoride_db CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
EXIT;

# 2. Configurer les variables d'environnement
cp src/main/resources/application.properties.example \
   src/main/resources/application.properties
# Éditer avec vos identifiants MySQL

# 3. Lancer le backend
./mvnw spring-boot:run
# Disponible sur http://localhost:8080
```

### Variables d'environnement backend

```properties
spring.datasource.url=jdbc:mysql://localhost:3306/ecoride_db
spring.datasource.username=root
spring.datasource.password=YOUR_PASSWORD
jwt.secret=YOUR_JWT_SECRET_KEY_MIN_256_BITS
jwt.expiration=86400000
```

---

## 🖥️ Frontend Admin — React

```bash
cd frontend-admin

npm install
npm run dev
# Disponible sur http://localhost:5173
```

### Variables d'environnement React

```env
VITE_API_URL=http://localhost:8080/api
```

---

## 📱 Mobile — Flutter

```bash
cd mobile

flutter pub get
flutter run
```

### Configuration API (mobile/lib/core/constants/app_constants.dart)

```dart
static const String baseUrl = 'http://10.0.2.2:8080/api'; // Android Emulator
// static const String baseUrl = 'http://localhost:8080/api'; // iOS Simulator
// static const String baseUrl = 'http://YOUR_IP:8080/api'; // Physical Device
```

---

## 🔐 Authentification

L'API utilise **JWT (JSON Web Tokens)**. Tous les endpoints protégés nécessitent le header :

```
Authorization: Bearer <token>
```

### Comptes de test

| Rôle | Email | Mot de passe |
|------|-------|--------------|
| Admin | admin@ecoride.ma | Admin123! |
| User | user@ecoride.ma | User123! |

---

## 📡 Endpoints API Principaux

| Méthode | Endpoint | Description |
|---------|----------|-------------|
| POST | `/api/auth/register` | Inscription |
| POST | `/api/auth/login` | Connexion |
| GET | `/api/scooters` | Liste des scooters |
| GET | `/api/scooters/nearby?lat=&lng=&radius=` | Scooters proches |
| POST | `/api/rentals` | Créer une location |
| GET | `/api/rentals/my` | Mes locations |
| GET | `/api/users/profile` | Mon profil |
| GET | `/api/admin/dashboard` | KPIs admin |
| GET | `/api/admin/fleet` | Gestion flotte |
| GET | `/api/admin/users` | Gestion utilisateurs |
| GET | `/api/admin/analytics` | Analytiques |

---

## 🎨 Design System

| Token | Valeur | Usage |
|-------|--------|-------|
| `primary` | `#3B6D11` | Boutons, nav active, hero sections |
| `primary-medium` | `#639922` | Accents |
| `primary-light` | `#97C459` | Highlights, bordures |
| `primary-surface` | `#EAF3DE` | Fonds de cartes |
| `background` | `#FFFFFF` | Fond global |
| `text-dark` | `#1D2B1A` | Texte principal |
| `danger` | `#E24B4A` | Erreurs, alertes |

---

## 🗄️ Schéma Base de Données

Tables principales : `users`, `scooters`, `rentals`, `payments`, `alerts`, `zones`

---

## 📦 Technologies

### Backend
- Spring Boot 3.2 · Spring Security · Spring Data JPA
- JWT (jjwt 0.12) · MySQL 8 · Lombok · MapStruct

### Frontend Admin
- React 18 · Vite · React Router v6
- Axios · Recharts · Leaflet · Tailwind CSS

### Mobile
- Flutter 3.10 · Dart 3
- flutter_map (OpenStreetMap) · Dio · Provider
- shared_preferences · fl_chart

---

## 🏗️ Architecture

```
Client Mobile / Web Admin
        │
        ▼
  REST API (Port 8080)
  Spring Boot + JWT
        │
        ▼
  MySQL Database
  ecoride_db
```

---

## 📝 Licence

Projet académique — Faculté des Sciences Ben M'Sick (FSBM)  
Université Hassan II de Casablanca — Culture de l'Entrepreneuriat 2025

