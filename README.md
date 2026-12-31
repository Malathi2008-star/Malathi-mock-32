# PetReady

> **Platform:** Android & Web (Flutter, Material 3)  
> **Architecture:** Offline-first local persistence (`SharedPreferences`)  
> **Status:** Integrated Prototype (`v1.0.0`)

---

## Description

**PetReady** is a modern, offline-first Flutter application that helps pet owners prepare for emergencies, manage daily pet health records, and keep vital safety guidance accessible in one place.

Built with Material 3 light and dark themes, PetReady guides users from a warm, pet-themed authentication flow into a personalized 4-tab dashboard connecting pet profiles, medical history, disaster safety guides, emergency directories, reminders, interactive learning modules, and a live readiness progress tracker.

---

## Integrated Features

### Authentication & Profile
- **Modern Login Page** (`login_screen.dart`) with email/password validation, password visibility toggle, live rule chips, frosted-glass UI, and custom pet-themed illustration (`assets/images/petready_bg.jpg`)
- **User Registration** (`register_screen.dart`) with full name, email, mobile number, password, and confirm password validation
- **Persistent Local Auth** (`auth_service.dart`) with salted digest verification, duplicate checks, session restore, and inline error banners
- **3-Step Forgot Password Flow** (`forgot_password_screen.dart`) with time-limited 6-digit OTP verification, attempt lockout, and password rotation
- **Profile Editing** (`profile_screen.dart`) with automatic email migration across all user records
- **Secure Logout & Smooth Navigation** (`app.dart`) with confirmation dialog, optional "forget this device" email clearing, OTP cleanup, route stack reset, and `AnimatedSwitcher` transitions

### Pet Management & Health
- **Personalized 4-Tab Dashboard** (`dashboard_screen.dart`) with live metrics, Quick Access strip, disaster alerts banner, and readiness tracker card
- **Dedicated Pet Registration & Editing** (`pet_registration_screen.dart`) with species, breed, gender, age, weight, color, microchip ID, vaccination status, and care notes
- **Multi-Pet Management** with primary pet switching, search, species filter chips, sorting, vaccination toggle pills, full detail sheet, and confirmation + Undo removal
- **Pet Medical Records** (`medical_records_screen.dart`) supporting vaccinations, checkups, medications, surgeries, allergies, lab results, date pickers, filters, and a shareable Medical Summary card
- **Vaccination & Safety Reminders** (`reminders_screen.dart`) with starter reminders, overdue detection, repeat frequencies, CRUD, search, and status/category filters

### Emergency Preparedness & Safety
- **Emergency Preparation Checklist** (`emergency_prep_checklist_screen.dart`) with custom items, search, status/category filters, delete with Undo, Mark All Ready, and Reset
- **Pet Evacuation Planner** (`evacuation_planner_screen.dart`) with shelters, meeting point, contacts, exit route, carrier location, readiness meter, and copyable shareable card
- **Disaster-Specific Safety Guides** with interactive **Before / During / After** guidance:
  - Flood Safety (`flood_safety_screen.dart`)
  - Fire Emergency Safety (`fire_safety_screen.dart`)
  - Earthquake Safety (`earthquake_safety_screen.dart`)
- **Veterinary Hospitals Directory** (`vet_hospitals_screen.dart`) with offline sample listings, custom clinic CRUD, 24/7 filtering, copyable phone/address, and primary pinning
- **Pet-Friendly Emergency Shelters** (`emergency_shelters_screen.dart`) with species/24-7 filtering, custom shelters, primary pinning, and one-tap **Use in Evacuation Plan**
- **Emergency Contacts Directory** (`emergency_contacts_screen.dart`) with custom contacts, category filtering, copyable numbers, primary pinning, and shareable Emergency Contact Card
- **Disaster Alerts & Warnings** (`disaster_alerts_screen.dart`) with severity/hazard filters, persistent review states, and direct guide links
- **Pet Safety Learning Modules** (`learning_modules_screen.dart`) with 5 modules, lessons, key takeaways, completion tracking, and quick quizzes with best-score persistence
- **Emergency Preparation Progress Tracker** (`preparation_progress_screen.dart`) aggregating 7 readiness pillars into a live 0–100% score with tier badges and Recommended Next Steps
- **Global Search Bar** (`global_search_screen.dart` & `global_search.dart`) searching across pets, guides, safety updates, alerts, vets, shelters, contacts, medical records, reminders, and learning modules

---

## Getting Started

```bash
cd Source-Code
flutter pub get
flutter analyze
flutter test
flutter run -d chrome --web-port=8080
```

---

## Project Structure

```text
.
├── Source-Code/
│   ├── assets/images/petready_bg.jpg
│   ├── lib/
│   │   ├── models/       # UserAccount, PetProfile, MedicalRecord, EvacuationPlan, etc.
│   │   ├── services/     # AuthService & PetService (SharedPreferences persistence)
│   │   ├── screens/      # All 13 PetReady screens
│   │   ├── theme/        # Material 3 light & dark themes
│   │   ├── utils/        # Validators & GlobalSearchEngine
│   │   └── widgets/      # PetThemedBackground
│   └── test/             # Unit & widget test suite
├── CHANGELOG.md          # Commit-by-commit progression log
└── README.md
```

---

## Changelog

Every milestone is tracked with a two-commit progression workflow in [CHANGELOG.md](CHANGELOG.md).
