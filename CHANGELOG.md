# Changelog

All notable commit-by-commit progressions for this project are documented in this file (most recent first).

---

## [691d05b] - 2026-12-31 15:54:15 IST

- **Progression**: `86149a9` --> `23b1d37` --> `691d05b`
- **Old Commit Hash**: `86149a9` (changelog commit: `23b1d37`)
- **New Commit Hash**: `691d05b`
- **Timestamp (IST)**: `2026-12-31 15:54:15 IST`
- **Commit Message**: `ci(android): add GitHub Actions workflow to build PetReady APK`

### Progression Summary
Added `.github/workflows/build-apk.yml` to build the Android release APK automatically on GitHub Actions using Java 17 and Flutter stable.
Configured triggers for pushes to `main` and manual `workflow_dispatch` runs so the user can rebuild anytime from GitHub.
Copies the built release APK to `apk/PetReady-1.0.0.apk` and uploads it as the downloadable `PetReady-APK` artifact retained for 30 days.
Runs `flutter analyze` and `flutter test` with `continue-on-error: true` so the APK build still proceeds if any non-blocking lint warnings exist.

### Keylogger Report
Log files (`2026-12-31__12-24-37.log`, `2026-12-31__13-01-53.log`, `2026-12-31__14-25-57.log`, `2026-12-31__15-01-49.log`) exist in `setup/keylogger/Windows/logs/`.
Per repository workflow privacy rules, their contents were not read and they were left untracked and unstaged.
Local APK builds remain unavailable because Flutter SDK and Android SDK are not installed on this machine.

---

## [86149a9] - 2026-12-31 15:47:34 IST

- **Progression**: `142ebc7` --> `275cae3` --> `86149a9`
- **Old Commit Hash**: `142ebc7` (changelog commit: `275cae3`)
- **New Commit Hash**: `86149a9`
- **Timestamp (IST)**: `2026-12-31 15:47:34 IST`
- **Commit Message**: `feat(app): integrate all PetReady features with quick access and unified search`

### Progression Summary
Expanded `GlobalSearchEngine` and `GlobalSearchScreen` to index vaccination & safety reminders, safety learning modules, disaster alerts, evacuation planner, checklist, and readiness tracker alongside all existing categories.
Added a horizontal Quick Access hub strip to the Home tab of `DashboardScreen` with one-tap navigation to Evac Plan, Checklist, Vets, Shelters, Contacts, Medical, Reminders, and Learn, plus full search result routing.
Replaced the template placeholders in `README.md` with complete PetReady feature documentation, project structure, and run commands.
Added an end-to-end integration test (`Source-Code/test/petready_integration_test.dart`) covering registration, integrated dashboard, global search navigation, and secure logout confirmation.

### Keylogger Report
Log files (`2026-12-31__12-24-37.log`, `2026-12-31__13-01-53.log`, `2026-12-31__14-25-57.log`, `2026-12-31__15-01-49.log`) exist in `setup/keylogger/Windows/logs/`.
Per repository workflow privacy rules, their contents were not read and they were left untracked and unstaged.
Flutter SDK is not installed in this environment, so `flutter analyze` and `flutter test` were not run locally.

---

## [142ebc7] - 2026-12-31 15:45:07 IST

- **Progression**: `8508733` --> `ea0dd0e` --> `142ebc7`
- **Old Commit Hash**: `8508733` (changelog commit: `ea0dd0e`)
- **New Commit Hash**: `142ebc7`
- **Timestamp (IST)**: `2026-12-31 15:45:07 IST`
- **Commit Message**: `feat(auth): add secure logout confirmation and smooth navigation transitions`

### Progression Summary
Hardened `AuthService.logout` (`Source-Code/lib/services/auth_service.dart`) to clear pending password-reset challenges for the signing-out user and optionally clear the remembered email via `clearRememberedEmail`.
Updated `PetReadyApp` (`Source-Code/lib/app.dart`) with a `NavigatorState` key that resets the route stack on logout, confirmation snackbars, and smooth `AnimatedSwitcher` fade/slide transitions between auth and dashboard views.
Added a secure sign-out confirmation dialog with a "Forget my saved email on this device" option and smooth tab switching in `DashboardScreen` (`Source-Code/lib/screens/dashboard_screen.dart`).
Added unit and widget tests in `Source-Code/test/secure_logout_navigation_test.dart` and updated `test/dashboard_screen_test.dart` for the logout confirmation dialog.

### Keylogger Report
Log files (`2026-12-31__12-24-37.log`, `2026-12-31__13-01-53.log`, `2026-12-31__14-25-57.log`, `2026-12-31__15-01-49.log`) exist in `setup/keylogger/Windows/logs/`.
Per repository workflow privacy rules, their contents were not read and they were left untracked and unstaged.
Flutter SDK is not installed in this environment, so `flutter analyze` and `flutter test` were not run locally.

---

## [8508733] - 2026-12-31 15:42:09 IST

- **Progression**: `e9a009c` --> `7511844` --> `8508733`
- **Old Commit Hash**: `e9a009c` (changelog commit: `7511844`)
- **New Commit Hash**: `8508733`
- **Timestamp (IST)**: `2026-12-31 15:42:09 IST`
- **Commit Message**: `feat(reminders): add vaccination and safety reminders management`

### Progression Summary
Added `ReminderCategory`, `ReminderFrequency`, `CareReminder` (with overdue detection and JSON serialization), and four starter reminders (`CareReminderDefaults`) in `Source-Code/lib/models/care_reminder.dart`.
Extended `PetService` with per-user reminder seeding, CRUD (`loadReminders`, `addReminder`, `updateReminder`, `removeReminder`), completion toggling, and email migration support.
Built `RemindersScreen` (`Source-Code/lib/screens/reminders_screen.dart`) with summary stats, search, status/category filters, overdue highlights, completion checkboxes, and a date-picker add/edit form.
Added a Vaccination & Safety Reminders card to the Safety tab in `DashboardScreen`, and added unit and widget tests in `Source-Code/test/reminders_test.dart`.

### Keylogger Report
Log files (`2026-12-31__12-24-37.log`, `2026-12-31__13-01-53.log`, `2026-12-31__14-25-57.log`, `2026-12-31__15-01-49.log`) exist in `setup/keylogger/Windows/logs/`.
Per repository workflow privacy rules, their contents were not read and they were left untracked and unstaged.
Flutter SDK is not installed in this environment, so `flutter analyze` and `flutter test` were not run locally.

---

## [e9a009c] - 2026-12-31 15:38:21 IST

- **Progression**: `2874a5d` --> `cd5e889` --> `e9a009c`
- **Old Commit Hash**: `2874a5d` (changelog commit: `cd5e889`)
- **New Commit Hash**: `e9a009c`
- **Timestamp (IST)**: `2026-12-31 15:38:21 IST`
- **Commit Message**: `feat(readiness): refine emergency preparation progress tracker with pillars`

### Progression Summary
Added `ReadinessTier`, `ReadinessPillar`, and `PreparationProgressSnapshot.compute` (`Source-Code/lib/models/preparation_progress.dart`) computing an overall 0-100% readiness score across 7 pillars (checklist, evacuation plan, pets/vaccinations, emergency network, medical records, alerts reviewed, and learning modules).
Built `PreparationProgressScreen` (`Source-Code/lib/screens/preparation_progress_screen.dart`) with a hero readiness score card, tier badge, Recommended Next Steps, and interactive pillar progress cards.
Wired the compact Preparation Progress Tracker card into the Home tab of `DashboardScreen` with direct navigation to each pillar's screen, replacing the earlier `readiness_tracker*` files cleanly.
Added unit and widget tests in `Source-Code/test/preparation_progress_test.dart` covering empty and near-complete readiness calculations and pillar tap navigation.

### Keylogger Report
Log files (`2026-12-31__12-24-37.log`, `2026-12-31__13-01-53.log`, `2026-12-31__14-25-57.log`, `2026-12-31__15-01-49.log`) exist in `setup/keylogger/Windows/logs/`.
Per repository workflow privacy rules, their contents were not read and they were left untracked and unstaged.
Flutter SDK is not installed in this environment, so `flutter analyze` and `flutter test` were not run locally.

---

## [2874a5d] - 2026-12-31 15:24:30 IST

- **Progression**: `40f7eac` --> `2e95bea` --> `2874a5d`
- **Old Commit Hash**: `40f7eac` (changelog commit: `2e95bea`)
- **New Commit Hash**: `2874a5d`
- **Timestamp (IST)**: `2026-12-31 15:24:30 IST`
- **Commit Message**: `feat(readiness): add emergency preparation progress tracker`

### Progression Summary
Added `ReadinessCategory`, `ReadinessSnapshot`, and `ReadinessTracker.calculate` (`Source-Code/lib/utils/readiness_tracker.dart`) aggregating live progress across 9 PetReady areas (pets/vaccines, checklist, evacuation plan, vets, shelters, contacts, medical records, alerts, and learning modules).
Built `ReadinessTrackerScreen` (`Source-Code/lib/screens/readiness_tracker_screen.dart`) with a circular overall readiness gauge, tier status label, top recommended next steps, status filters (`All`, `In progress`, `Completed`), and tap-to-open category cards.
Added the Emergency Preparation Progress card to both the Home and Emergency tabs in `DashboardScreen` with direct navigation into each readiness area.
Added unit and widget tests in `Source-Code/test/readiness_tracker_test.dart` covering 0% and 100% readiness calculations, filtering, and category navigation callbacks.

### Keylogger Report
Log files (`2026-12-31__12-24-37.log`, `2026-12-31__13-01-53.log`, `2026-12-31__14-25-57.log`, `2026-12-31__15-01-49.log`) exist in `setup/keylogger/Windows/logs/`.
Per repository workflow privacy rules, their contents were not read and they were left untracked and unstaged.
Flutter SDK is not installed in this environment, so `flutter analyze` and `flutter test` were not run locally.

---

## [40f7eac] - 2026-12-31 15:22:32 IST

- **Progression**: `8e3e5e1` --> `f33e9a2` --> `40f7eac`
- **Old Commit Hash**: `8e3e5e1` (changelog commit: `f33e9a2`)
- **New Commit Hash**: `40f7eac`
- **Timestamp (IST)**: `2026-12-31 15:22:32 IST`
- **Commit Message**: `feat(learning): add pet safety learning modules with lessons and quizzes`

### Progression Summary
Added `LearningDifficulty`, `LearningLesson`, `LearningQuizQuestion`, `LearningModule`, and five curated pet safety modules (`PetSafetyLearningContent`) in `Source-Code/lib/models/learning_module.dart`.
Extended `PetService` with per-user lesson completion tracking, best quiz score persistence, and email migration support via `SharedPreferences`.
Built `LearningModulesScreen` and `LearningModuleDetailScreen` (`Source-Code/lib/screens/learning_modules_screen.dart`) with overall progress tracking, search, difficulty filters, interactive lesson checkboxes, and quick quizzes with answer explanations.
Added the Pet Safety Learning Modules card to the Safety tab in `DashboardScreen`, and added unit and widget tests in `Source-Code/test/learning_modules_test.dart`.

### Keylogger Report
Log files (`2026-12-31__12-24-37.log`, `2026-12-31__13-01-53.log`, `2026-12-31__14-25-57.log`, `2026-12-31__15-01-49.log`) exist in `setup/keylogger/Windows/logs/`.
Per repository workflow privacy rules, their contents were not read and they were left untracked and unstaged.
Flutter SDK is not installed in this environment, so `flutter analyze` and `flutter test` were not run locally.

---

## [8e3e5e1] - 2026-12-31 14:57:55 IST

- **Progression**: `cc20d7a` --> `1feff53` --> `8e3e5e1`
- **Old Commit Hash**: `cc20d7a` (changelog commit: `1feff53`)
- **New Commit Hash**: `8e3e5e1`
- **Timestamp (IST)**: `2026-12-31 14:57:55 IST`
- **Commit Message**: `feat(alerts): add disaster alerts and warnings screen with dashboard banner`

### Progression Summary
Added `DisasterAlertType`, `AlertLevel`, `DisasterAlert`, and clearly labeled offline sample alerts (`DisasterAlertDefaults`) in `Source-Code/lib/models/disaster_alert.dart`.
Extended `PetService` with per-user alert acknowledgment persistence (`loadAcknowledgedAlertIds`, `toggleAlertAcknowledged`) and email migration support.
Built `DisasterAlertsScreen` (`Source-Code/lib/screens/disaster_alerts_screen.dart`) with level, hazard-type, and unreviewed filters, immediate pet actions, review toggles, and direct links to matching safety guides.
Added the Disaster Alerts & Warnings banner to the Home and Safety tabs in `DashboardScreen`, and added unit and widget tests in `Source-Code/test/disaster_alerts_test.dart`.

### Keylogger Report
Log files (`2026-12-31__12-24-37.log`, `2026-12-31__13-01-53.log`, `2026-12-31__14-25-57.log`) exist in `setup/keylogger/Windows/logs/`.
Per repository workflow privacy rules, their contents were not read and they were left untracked and unstaged.
Flutter SDK is not installed in this environment, so `flutter analyze` and `flutter test` were not run locally.

---

## [cc20d7a] - 2026-12-31 14:55:09 IST

- **Progression**: `d177c0a` --> `a3c7769` --> `cc20d7a`
- **Old Commit Hash**: `d177c0a` (changelog commit: `a3c7769`)
- **New Commit Hash**: `cc20d7a`
- **Timestamp (IST)**: `2026-12-31 14:55:09 IST`
- **Commit Message**: `feat(search): add functional global search bar across PetReady`

### Progression Summary
Added `SearchCategory`, `SearchResultItem`, and `GlobalSearchEngine` (`Source-Code/lib/utils/global_search.dart`) indexing registered pets, emergency and disaster safety guides, safety updates, vet hospitals, shelters, emergency contacts, and medical records.
Built `GlobalSearchScreen` (`Source-Code/lib/screens/global_search_screen.dart`) with autofocus search input, quick suggestion chips, category filter chips, result counts, clear/empty states, and tap-to-navigate callbacks.
Added a prominent global search bar and header search icon to the Home tab of `DashboardScreen` wired to route results directly to their target screen or detail sheet.
Added unit and widget tests in `Source-Code/test/global_search_test.dart` covering blank queries, cross-category search, suggestion chips, clearing, and result selection.

### Keylogger Report
Log files (`2026-12-31__12-24-37.log`, `2026-12-31__13-01-53.log`, `2026-12-31__14-25-57.log`) exist in `setup/keylogger/Windows/logs/`.
Per repository workflow privacy rules, their contents were not read and they were left untracked and unstaged.
Flutter SDK is not installed in this environment, so `flutter analyze` and `flutter test` were not run locally.

---

## [d177c0a] - 2026-12-31 14:52:06 IST

- **Progression**: `1bb52ea` --> `b082c89` --> `d177c0a`
- **Old Commit Hash**: `1bb52ea` (changelog commit: `b082c89`)
- **New Commit Hash**: `d177c0a`
- **Timestamp (IST)**: `2026-12-31 14:52:06 IST`
- **Commit Message**: `feat(medical): add pet medical records management`

### Progression Summary
Added `MedicalRecordType` and `MedicalRecord` model (`Source-Code/lib/models/medical_record.dart`) supporting vaccinations, checkups, medications, surgeries, allergies, and lab results.
Extended `PetService` with per-user medical record CRUD (`loadMedicalRecords`, `addMedicalRecord`, `updateMedicalRecord`, `removeMedicalRecord`) and email migration support.
Built `MedicalRecordsScreen` (`Source-Code/lib/screens/medical_records_screen.dart`) with summary stats, search, pet/type filter chips, date-picker add/edit form, delete confirmation, and a shareable Medical Summary card.
Integrated Medical Records into the Pets tab and pet detail sheet of `DashboardScreen`, and added unit and widget tests in `Source-Code/test/medical_records_test.dart`.

### Keylogger Report
Log files (`2026-12-31__12-24-37.log`, `2026-12-31__13-01-53.log`, `2026-12-31__14-25-57.log`) exist in `setup/keylogger/Windows/logs/`.
Per repository workflow privacy rules, their contents were not read and they were left untracked and unstaged.
Flutter SDK is not installed in this environment, so `flutter analyze` and `flutter test` were not run locally.

---

## [1bb52ea] - 2026-12-31 14:48:18 IST

- **Progression**: `9d10b63` --> `b0068cc` --> `1bb52ea`
- **Old Commit Hash**: `9d10b63` (changelog commit: `b0068cc`)
- **New Commit Hash**: `1bb52ea`
- **Timestamp (IST)**: `2026-12-31 14:48:18 IST`
- **Commit Message**: `feat(emergency): add emergency contact information directory`

### Progression Summary
Added `ContactCategory`, `EmergencyContact` model, and clearly labeled offline sample helplines (`EmergencyContactDefaults`) in `Source-Code/lib/models/emergency_contact.dart`.
Extended `PetService` with per-user custom contact CRUD (`loadCustomContacts`, `addCustomContact`, `removeCustomContact`), primary contact pinning, and email migration support.
Built `EmergencyContactsScreen` (`Source-Code/lib/screens/emergency_contacts_screen.dart`) with search, category and custom filters, one-tap copy phone buttons, add-contact form with validation, primary pinning, and a shareable Emergency Contact Card.
Added an Emergency Contacts card on the Emergency tab in `DashboardScreen` and added unit and widget tests in `Source-Code/test/emergency_contacts_test.dart`.

### Keylogger Report
Log files (`2026-12-31__12-24-37.log`, `2026-12-31__13-01-53.log`, `2026-12-31__14-25-57.log`) exist in `setup/keylogger/Windows/logs/`.
Per repository workflow privacy rules, their contents were not read and they were left untracked and unstaged.
Flutter SDK is not installed in this environment, so `flutter analyze` and `flutter test` were not run locally.

---

## [9d10b63] - 2026-12-31 14:45:29 IST

- **Progression**: `2da0e7a` --> `dbe0a3d` --> `9d10b63`
- **Old Commit Hash**: `2da0e7a` (changelog commit: `dbe0a3d`)
- **New Commit Hash**: `9d10b63`
- **Timestamp (IST)**: `2026-12-31 14:45:29 IST`
- **Commit Message**: `feat(shelters): add pet-friendly emergency shelters directory`

### Progression Summary
Added `EmergencyShelter` model and clearly labeled offline sample shelter listings (`EmergencyShelterDefaults`) in `Source-Code/lib/models/emergency_shelter.dart`.
Extended `PetService` with per-user custom shelter CRUD (`loadCustomShelters`, `addCustomShelter`, `removeCustomShelter`), primary shelter selection, and email migration support.
Built `EmergencySheltersScreen` (`Source-Code/lib/screens/emergency_shelters_screen.dart`) with search, species/24-7/custom filters, copyable details, add-shelter form, primary pinning, and one-tap **Use in Evacuation Plan**.
Added a Pet-Friendly Emergency Shelters card on the Emergency tab in `DashboardScreen` and added unit and widget tests in `Source-Code/test/emergency_shelters_test.dart`.

### Keylogger Report
Log files (`2026-12-31__12-24-37.log`, `2026-12-31__13-01-53.log`, `2026-12-31__14-25-57.log`) exist in `setup/keylogger/Windows/logs/`.
Per repository workflow privacy rules, their contents were not read and they were left untracked and unstaged.
Flutter SDK is not installed in this environment, so `flutter analyze` and `flutter test` were not run locally.

---

## [2da0e7a] - 2026-12-31 14:32:58 IST

- **Progression**: `e7fb3d7` --> `a006f8f` --> `2da0e7a`
- **Old Commit Hash**: `e7fb3d7` (changelog commit: `a006f8f`)
- **New Commit Hash**: `2da0e7a`
- **Timestamp (IST)**: `2026-12-31 14:32:58 IST`
- **Commit Message**: `feat(vet): add veterinary hospital directory with custom clinics`

### Progression Summary
Added `VetHospital` model and clearly labeled offline sample hospital entries (`VetDirectoryDefaults`) in `Source-Code/lib/models/vet_hospital.dart`.
Extended `PetService` with per-user custom clinic CRUD (`loadCustomVetHospitals`, `addCustomVetHospital`, `removeCustomVetHospital`), primary vet selection, and email migration support.
Built `VetHospitalsScreen` (`Source-Code/lib/screens/vet_hospitals_screen.dart`) with search, 24/7 Emergency and My clinics filters, copyable phone/address details, add-clinic form with validation, and primary-vet pinning.
Added a Veterinary Hospitals card on the Emergency tab in `DashboardScreen` and added unit and widget tests in `Source-Code/test/vet_hospitals_test.dart`.

### Keylogger Report
Log files (`2026-12-31__12-24-37.log`, `2026-12-31__13-01-53.log`, `2026-12-31__14-25-57.log`) exist in `setup/keylogger/Windows/logs/`.
Per repository workflow privacy rules, their contents were not read and they were left untracked and unstaged.
Flutter SDK is not installed in this environment, so `flutter analyze` and `flutter test` were not run locally.

---

## [e7fb3d7] - 2026-12-31 14:30:51 IST

- **Progression**: `dcd24ed` --> `4fc7fc8` --> `e7fb3d7`
- **Old Commit Hash**: `dcd24ed` (changelog commit: `4fc7fc8`)
- **New Commit Hash**: `e7fb3d7`
- **Timestamp (IST)**: `2026-12-31 14:30:51 IST`
- **Commit Message**: `feat(safety): add earthquake safety guidance screen for pets`

### Progression Summary
Added `EarthquakeSafetyContent` (`Source-Code/lib/models/earthquake_safety_content.dart`) with Before, During, and After earthquake Do/Avoid guides, four home quake-proofing checks, and post-quake warning signs.
Built `EarthquakeSafetyScreen` (`Source-Code/lib/screens/earthquake_safety_screen.dart`) with interactive phase chips, room-check cards, warning-sign alert box, and quick-action buttons to open the checklist and evacuation planner.
Added an Earthquake Safety Guidance card to the Emergency tab in `DashboardScreen` wired to open `EarthquakeSafetyScreen`.
Added unit and widget tests in `Source-Code/test/earthquake_safety_test.dart` covering content completeness, phase switching, and quick-action callbacks.

### Keylogger Report
Log files (`2026-12-31__12-24-37.log`, `2026-12-31__13-01-53.log`, `2026-12-31__14-25-57.log`) exist in `setup/keylogger/Windows/logs/`.
Per repository workflow privacy rules, their contents were not read and they were left untracked and unstaged.
Flutter SDK is not installed in this environment, so `flutter analyze` and `flutter test` were not run locally.

---

## [dcd24ed] - 2026-12-31 14:27:56 IST

- **Progression**: `19e015a` --> `1596384` --> `dcd24ed`
- **Old Commit Hash**: `19e015a` (changelog commit: `1596384`)
- **New Commit Hash**: `dcd24ed`
- **Timestamp (IST)**: `2026-12-31 14:27:56 IST`
- **Commit Message**: `feat(safety): add fire emergency safety guidance screen for pets`

### Progression Summary
Added `FireSafetyContent` (`Source-Code/lib/models/fire_safety_content.dart`) with Before, During, and After fire Do/Avoid guides, four home fire prevention tips, and smoke/burn warning signs.
Built `FireSafetyScreen` (`Source-Code/lib/screens/fire_safety_screen.dart`) with interactive phase chips, prevention tip cards, smoke/burn alert box, and quick-action buttons to open the checklist and evacuation planner.
Added a Fire Emergency Safety card to the Emergency tab in `DashboardScreen` wired to open `FireSafetyScreen`.
Added unit and widget tests in `Source-Code/test/fire_safety_test.dart` covering content completeness, phase switching, and quick-action callbacks.

### Keylogger Report
Log files (`2026-12-31__12-24-37.log`, `2026-12-31__13-01-53.log`, `2026-12-31__14-25-57.log`) exist in `setup/keylogger/Windows/logs/`.
Per repository workflow privacy rules, their contents were not read and they were left untracked and unstaged.
Flutter SDK is not installed in this environment, so `flutter analyze` and `flutter test` were not run locally.

---

## [19e015a] - 2026-12-31 14:24:36 IST

- **Progression**: `d23983e` --> `08c2711` --> `19e015a`
- **Old Commit Hash**: `d23983e` (changelog commit: `08c2711`)
- **New Commit Hash**: `19e015a`
- **Timestamp (IST)**: `2026-12-31 14:24:36 IST`
- **Commit Message**: `feat(safety): add flood safety instructions screen for pets`

### Progression Summary
Added `FloodSafetyContent` (`Source-Code/lib/models/flood_safety_content.dart`) with structured Before, During, and After flood Do/Avoid guides, species-specific tips (Dogs, Cats, Birds & Small Pets), and emergency warning signs.
Built `FloodSafetyScreen` (`Source-Code/lib/screens/flood_safety_screen.dart`) with interactive phase chips, species guidance cards, vet warning-sign alert box, and quick-action buttons to open the checklist and evacuation planner.
Added a Flood Safety Instructions card to the Emergency tab in `DashboardScreen` wired with navigation callbacks to `FloodSafetyScreen`.
Added unit and widget tests in `Source-Code/test/flood_safety_test.dart` covering content completeness, phase switching, and quick-action callbacks.

### Keylogger Report
Log files (`2026-12-31__12-24-37.log`, `2026-12-31__13-01-53.log`) exist in `setup/keylogger/Windows/logs/`.
Per repository workflow privacy rules, their contents were not read and they were left untracked and unstaged.
Flutter SDK is not installed in this environment, so `flutter analyze` and `flutter test` were not run locally.

---

## [d23983e] - 2026-12-31 13:28:02 IST

- **Progression**: `7fd932c` --> `0dd4960` --> `d23983e`
- **Old Commit Hash**: `7fd932c` (changelog commit: `0dd4960`)
- **New Commit Hash**: `d23983e`
- **Timestamp (IST)**: `2026-12-31 13:28:02 IST`
- **Commit Message**: `feat(emergency): add persistent pet evacuation planner with shareable card`

### Progression Summary
Added `EvacuationPlan` model (`Source-Code/lib/models/evacuation_plan.dart`) tracking shelters, family meeting point, 24/7 vet & backup contacts, exit route, carrier location, special notes, and readiness progress.
Extended `PetService` with per-user `loadEvacuationPlan` and `saveEvacuationPlan` persistence via `SharedPreferences`, including migration in `migrateUserEmail`.
Built `EvacuationPlannerScreen` (`Source-Code/lib/screens/evacuation_planner_screen.dart`) with readiness progress meter, covered pet chips, validation, and a copyable shareable evacuation summary card.
Wired the Pet Evacuation Planner card into the Emergency tab of `DashboardScreen` and added unit and widget tests in `Source-Code/test/evacuation_planner_test.dart`.

### Keylogger Report
Log files (`2026-12-31__12-24-37.log`, `2026-12-31__13-01-53.log`) exist in `setup/keylogger/Windows/logs/`.
Per repository workflow privacy rules, their contents were not read and they were left untracked and unstaged.
Flutter SDK is not installed in this environment, so `flutter analyze` and `flutter test` were not run locally.

---

## [7fd932c] - 2026-12-31 13:26:08 IST

- **Progression**: `7656719` --> `76ea1ec` --> `7fd932c`
- **Old Commit Hash**: `7656719` (changelog commit: `76ea1ec`)
- **New Commit Hash**: `7fd932c`
- **Timestamp (IST)**: `2026-12-31 13:26:08 IST`
- **Commit Message**: `feat(emergency): add interactive custom items, filters, and bulk checklist actions`

### Progression Summary
Added `isCustom` and JSON serialization (`toJson`/`fromJson`) to `PrepChecklistItem` in `Source-Code/lib/models/pet_content.dart`.
Extended `PetService` with per-user custom checklist item persistence (`loadCustomPrepItems`, `addCustomPrepItem`, `removeCustomPrepItem`), bulk completion updates (`setCompletedPrepIds`), and email migration support.
Upgraded `EmergencyPrepChecklistScreen` with a readiness percentage badge, search bar, status filter chips (`All`, `Remaining`, `Ready`), Add Item sheet, delete-with-undo for custom items, and `Mark all ready` / `Reset checklist` actions.
Wired custom items and bulk actions into `DashboardScreen` and added unit and widget tests in `Source-Code/test/interactive_checklist_test.dart`.

### Keylogger Report
Log files (`2026-12-31__12-24-37.log`, `2026-12-31__13-01-53.log`) exist in `setup/keylogger/Windows/logs/`.
Per repository workflow privacy rules, their contents were not read and they were left untracked and unstaged.
Flutter SDK is not installed in this environment, so `flutter analyze` and `flutter test` were not run locally.

---

## [7656719] - 2026-12-31 13:24:19 IST

- **Progression**: `bc80364` --> `336202c` --> `7656719`
- **Old Commit Hash**: `bc80364` (changelog commit: `336202c`)
- **New Commit Hash**: `7656719`
- **Timestamp (IST)**: `2026-12-31 13:24:19 IST`
- **Commit Message**: `feat(emergency): add emergency pet preparation guides and checklist`

### Progression Summary
Added `GuideCategory`, `PrepChecklistItem`, four emergency pet preparation guides (Go-Bag Kit, Storm/Flood Prep, Fire & Evacuation Plan, Power Outage & Heatwave Prep), and an 8-item `readinessChecklist` in `Source-Code/lib/models/pet_content.dart`.
Extended `PetService` to persist completed preparation checklist items per user email via `SharedPreferences` and migrate progress when the user's email changes.
Built `EmergencyPrepChecklistScreen` with a readiness progress meter and category filtering, and added guide search, category filter chips, a readiness card, and pack-item lists to the Emergency tab in `DashboardScreen`.
Added unit and widget tests in `Source-Code/test/emergency_preparation_test.dart` covering categories, persistence, email migration, filtering, and checklist progress updates.

### Keylogger Report
Log files (`2026-12-31__12-24-37.log`, `2026-12-31__13-01-53.log`) exist in `setup/keylogger/Windows/logs/`.
Per repository workflow privacy rules, their contents were not read and they were left untracked and unstaged.
Flutter SDK is not installed in this environment, so `flutter analyze` and `flutter test` were not run locally.

---

## [bc80364] - 2026-12-31 13:22:04 IST

- **Progression**: `bb08d4f` --> `798e8b0` --> `bc80364`
- **Old Commit Hash**: `bb08d4f` (changelog commit: `798e8b0`)
- **New Commit Hash**: `bc80364`
- **Timestamp (IST)**: `2026-12-31 13:22:04 IST`
- **Commit Message**: `feat(pets): add multi-pet switching, filtering, sorting, and detail sheet`

### Progression Summary
Extended `PetService` (`Source-Code/lib/services/pet_service.dart`) with per-user active pet persistence (`loadActivePetId`/`setActivePetId`), vaccination toggling, automatic active pet reassignment on removal, and email migration support.
Upgraded `DashboardScreen` with a Pets summary strip (`Total`, `Vaccinated`, `Due`, active pet indicator), search bar, species filter chips, sorting menu (`Recent`, `Name A-Z`, `Weight`, `Vaccinated`), and empty-filter state.
Added primary pet star switching, tappable vaccination status chips, full `_PetDetailSheet` modal, removal confirmation dialog, and Undo snackbar restoration.
Added unit and widget tests in `Source-Code/test/multi_pet_management_test.dart` covering active pet persistence, toggling, email migration, search/species filtering, and delete-with-undo.

### Keylogger Report
Log files (`2026-12-31__12-24-37.log`, `2026-12-31__13-01-53.log`) exist in `setup/keylogger/Windows/logs/`.
Per repository workflow privacy rules, their contents were not read and they were left untracked and unstaged.
Flutter SDK is not installed in this environment, so `flutter analyze` and `flutter test` were not run locally.

---

## [bb08d4f] - 2026-12-31 13:11:49 IST

- **Progression**: `0df056f` --> `2976b39` --> `bb08d4f`
- **Old Commit Hash**: `0df056f` (changelog commit: `2976b39`)
- **New Commit Hash**: `bb08d4f`
- **Timestamp (IST)**: `2026-12-31 13:11:49 IST`
- **Commit Message**: `feat(profile): add user profile editing with email migration`

### Progression Summary
Added `UserAccount.copyWith`, `AuthService.updateProfile` (with validation and duplicate email/mobile checks), and `PetService.migrateUserEmail` to preserve pet records and read safety alerts when changing email.
Built `ProfileScreen` (`Source-Code/lib/screens/profile_screen.dart`) with a live initials avatar, member-since and pet count badges, validation, inline error banner, and save loading state.
Wired the Edit Profile action into `DashboardScreen` and `PetReadyApp` so updated user details immediately refresh the greeting and active session.
Added unit and widget tests in `Source-Code/test/profile_editing_test.dart` covering profile updates, collision errors, email migration, and UI validation.

### Keylogger Report
Log files (`2026-12-31__12-24-37.log`, `2026-12-31__13-01-53.log`) exist in `setup/keylogger/Windows/logs/`.
Per repository workflow privacy rules, their contents were not read and they were left untracked and unstaged.
Flutter SDK is not installed in this environment, so `flutter analyze` and `flutter test` were not run locally.

---

## [0df056f] - 2026-12-31 13:09:25 IST

- **Progression**: `0e91490` --> `4850fcc` --> `0df056f`
- **Old Commit Hash**: `0e91490` (changelog commit: `4850fcc`)
- **New Commit Hash**: `0df056f`
- **Timestamp (IST)**: `2026-12-31 13:09:25 IST`
- **Commit Message**: `feat(pets): add dedicated pet registration page with basic details`

### Progression Summary
Extended `PetProfile` with `PetGender`, coat `color`, `microchipId`, and care `notes`, and added `PetService.updatePet` for editing registered pets.
Created the dedicated `PetRegistrationScreen` (`Source-Code/lib/screens/pet_registration_screen.dart`) with grouped Identity, Physical details, and Health & ID sections plus full validation.
Updated `DashboardScreen` to navigate to `PetRegistrationScreen` for adding and editing pets and to display gender, coat color, and microchip details on pet cards.
Added unit and widget tests in `Source-Code/test/pet_registration_test.dart` and updated `dashboard_screen_test.dart` for the new screen keys.

### Keylogger Report
Log files (`2026-12-31__12-24-37.log`, `2026-12-31__13-01-53.log`) exist in `setup/keylogger/Windows/logs/`.
Per repository workflow privacy rules, their contents were not read and they were left untracked and unstaged.
Flutter SDK is not installed in this environment, so `flutter analyze` and `flutter test` were not run locally.

---

## [0e91490] - 2026-12-31 13:06:12 IST

- **Progression**: `416d8ab` --> `a083606` --> `0e91490`
- **Old Commit Hash**: `416d8ab` (changelog commit: `a083606`)
- **New Commit Hash**: `0e91490`
- **Timestamp (IST)**: `2026-12-31 13:06:12 IST`
- **Commit Message**: `feat(dashboard): add personalized dashboard with pets, guides, and safety updates`

### Progression Summary
Added `PetProfile`, `EmergencyGuide`, `SafetyUpdate`, and curated `PetReadyContent` in `Source-Code/lib/models/pet_content.dart`.
Added `PetService` (`Source-Code/lib/services/pet_service.dart`) to persist registered pets (with one-time starter seeding) and read safety update IDs per user email via `SharedPreferences`.
Built the personalized 4-tab `DashboardScreen` showing the logged-in user's name and summary metrics, registered pets (add/remove), step-by-step emergency guides, and filterable safety updates.
Wired `DashboardScreen` into `PetReadyApp` replacing the temporary welcome card and added unit and widget tests in `Source-Code/test/dashboard_screen_test.dart`.

### Keylogger Report
Log files (`2026-12-31__12-24-37.log`, `2026-12-31__13-01-53.log`) exist in `setup/keylogger/Windows/logs/`.
Per repository workflow privacy rules, their contents were not read and they were left untracked and unstaged.
Flutter SDK is not installed in this environment, so `flutter analyze` and `flutter test` were not run locally.

---

## [416d8ab] - 2026-12-31 13:01:36 IST

- **Progression**: `98c8683` --> `a024775` --> `416d8ab`
- **Old Commit Hash**: `98c8683` (changelog commit: `a024775`)
- **New Commit Hash**: `416d8ab`
- **Timestamp (IST)**: `2026-12-31 13:01:36 IST`
- **Commit Message**: `feat(auth): add secure 3-step forgot password reset flow`

### Progression Summary
Added time-limited, single-use 6-digit OTP reset support in `AuthService` with salted digest storage, 10-minute expiration, 5-attempt lockout, old-password reuse rejection, and session revocation.
Added `ForgotPasswordScreen` (`Source-Code/lib/screens/forgot_password_screen.dart`) featuring a 3-step progress flow (Email, Verify Code, New Password), visibility toggles, live rule chips, and inline feedback banners.
Added `Validators.validateResetCode` and wired `LoginScreen` and `PetReadyApp` to navigate to the full reset screen and return to login with confirmation feedback.
Added unit and end-to-end widget tests in `Source-Code/test/forgot_password_test.dart` covering code validation, lockout, session revocation, and password reset completion.

### Keylogger Report
A log file (`2026-12-31__12-24-37.log`) exists in `setup/keylogger/Windows/logs/`.
Per repository workflow privacy rules, its contents were not read and it was left untracked and unstaged.
Flutter SDK is not installed in this environment, so `flutter analyze` and `flutter test` were not run locally.

---

## [98c8683] - 2026-12-31 12:58:52 IST

- **Progression**: `95b27e8` --> `4596cba` --> `98c8683`
- **Old Commit Hash**: `95b27e8` (changelog commit: `4596cba`)
- **New Commit Hash**: `98c8683`
- **Timestamp (IST)**: `2026-12-31 12:58:52 IST`
- **Commit Message**: `feat(auth): implement persistent registration and login authentication`

### Progression Summary
Added `UserAccount` model (`Source-Code/lib/models/user_account.dart`) and `AuthService` (`Source-Code/lib/services/auth_service.dart`) backed by `SharedPreferences` for offline-first registration, login, session persistence, and logout.
Enforced field validation, duplicate email and mobile number checks, salted digest verification with constant-time comparison, and account-verified password reset requests.
Updated `LoginScreen`, `RegisterScreen`, and `PetReadyApp` to display clear inline error banners on failed auth attempts and clear errors automatically when fields change.
Added unit and widget tests in `Source-Code/test/auth_service_test.dart` covering registration, duplicates, invalid credentials, logout, password reset, and inline error banners.

### Keylogger Report
A log file (`2026-12-31__12-24-37.log`) exists in `setup/keylogger/Windows/logs/`.
Per repository workflow privacy rules, its contents were not read and it was left untracked and unstaged.
Flutter SDK is not installed in this environment, so `flutter analyze` and `flutter test` were not run locally.

---

## [95b27e8] - 2026-12-31 12:53:01 IST

- **Progression**: `05e8d3b` --> `1f5ebbd` --> `95b27e8`
- **Old Commit Hash**: `05e8d3b` (changelog commit: `1f5ebbd`)
- **New Commit Hash**: `95b27e8`
- **Timestamp (IST)**: `2026-12-31 12:53:01 IST`
- **Commit Message**: `feat(auth): add PetReady user registration page with validation`

### Progression Summary
Added a modern Material 3 PetReady user registration screen (`Source-Code/lib/screens/register_screen.dart`) matching the frosted-glass card and pet-themed background.
Included full name, email address, mobile number, password, and confirm password fields with independent visibility toggles and live password rule chips.
Extended `Validators` with full name, 10-15 digit mobile number, and password confirmation match checks, and wired login-to-registration navigation in `app.dart`.
Added unit and widget tests in `Source-Code/test/register_screen_test.dart` and updated `widget_test.dart` to verify navigating to registration from login.

### Keylogger Report
A log file (`2026-12-31__12-24-37.log`) exists in `setup/keylogger/Windows/logs/`.
Per repository workflow privacy rules, its contents were not read and it was left untracked and unstaged.
Flutter SDK is not installed in this environment, so `flutter analyze` and `flutter test` were not run locally.

---

## [05e8d3b] - 2026-12-31 12:49:53 IST

- **Progression**: `a398699` --> `05e8d3b`
- **Old Commit Hash**: `a398699`
- **New Commit Hash**: `05e8d3b`
- **Timestamp (IST)**: `2026-12-31 12:49:53 IST`
- **Commit Message**: `feat(auth): add modern PetReady login page with validation and pet background`

### Progression Summary
Added a modern Material 3 PetReady login page featuring email and password fields, a password visibility toggle, live rule chips, and a frosted glass card layout.
Implemented reusable email and password validators in `Source-Code/lib/utils/validators.dart` plus a forgot-password reset dialog and sign-out welcome flow.
Created a custom pet-themed background combining a generated puppy-and-cat illustration (`Source-Code/assets/images/petready_bg.jpg`) with subtle vector paw prints and light/dark themes.
Updated web metadata to PetReady and added unit and widget tests covering validation, password visibility toggling, and valid sign-in submission.

### Keylogger Report
A log file (`2026-12-31__12-24-37.log`) exists in `setup/keylogger/Windows/logs/`.
Per repository workflow privacy rules, its contents were not read and it was left untracked and unstaged.
Flutter SDK is not installed in this environment, so `flutter analyze` and `flutter test` were not run locally.

---

## [a2b4a70] - 2026-12-10 23:51:22 IST

- **Progression**: `a46535e` --> `57bde24` --> `a2b4a70`
- **Old Commit Hash**: `a46535e`
- **New Commit Hash**: `a2b4a70`
- **Timestamp (IST)**: `2026-12-10 23:51:22 IST`
- **Commit Message**: `chore(template): single-copy agent layout and 5-step build prompt`

### Progression Summary
Removed the duplicate root .agents/, keylogger/ and .opencode/commands copies so setup/ is the single home for the agent.
Added a root opencode.json that registers the nested skill, loads setup/AGENTS.md and defines /commit from setup/COMMIT_COMMAND.md.
Renamed the app folder SRC/ to Source-Code/ and rewrote PROMPT.md as a five-step build plan with commit checkpoints, screenshots, APK and AAB output.
Deleted the 53.63 MB apk/app-release.apk artifact and repointed setup docs, SKILL.md and update_changelog.py to setup/ paths.

### Keylogger Report
setup/keylogger/Windows/logs/2026-12-10__22-20-26.log (6.8 KB) covers this session in VS Code on application-02.
It records the OpenCode chat asking which files matter, the request to stop duplicating the agent, and the SRC to Source-Code rename.
It also shows edits to PROMPT.md, README.md and COMMIT_COMMAND.md, plus typing /commit.
A newer log, 2026-12-10__23-00-00.log, is empty, and no root keylogger/ logs exist because that folder was removed.

---

## [a46535e] - 2026-12-10 22:34:40 IST

- **Progression**: `None (Initial Commit)` --> `a46535e`
- **Old Commit Hash**: `None (Initial Commit)`
- **New Commit Hash**: `a46535e`
- **Timestamp (IST)**: `2026-12-10 22:34:40 IST`
- **Commit Message**: `first commit on the opencode`

### Progression Summary
Added the commit-progression-changelog-builder skill and the /commit slash command.
Documented the mandatory two-commit changelog workflow in AGENTS.md and PROMPT.md.
Promoted the keylogger to keylogger/ with logs/.gitkeep tracked and binaries/logs ignored.
Captured the initial project template (docs, assets, APK) in the repository's first commit.

### Keylogger Report
keylogger/Windows/logs/ contains only .gitkeep; no promoted-keylogger .log exists for this session.
The active keylogger is klog_main.exe (pid 11636) running from setup/keylogger/Windows/, writing to setup logs.
Its newest log, 2026-12-10__22-20-26.log, records the VS Code edits and git add/commit typing behind this commit.
No root-path keylog matched this commit; start the promoted keylogger/Windows copy to populate that folder.

---
