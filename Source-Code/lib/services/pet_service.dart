import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/care_reminder.dart';
import '../models/emergency_contact.dart';
import '../models/emergency_shelter.dart';
import '../models/evacuation_plan.dart';
import '../models/medical_record.dart';
import '../models/pet_content.dart';
import '../models/vet_hospital.dart';

/// Persists registered pets and read safety update IDs per user email locally.
class PetService {
  static const String _petsPrefix = 'petready_pets_v1_';
  static const String _seededPrefix = 'petready_pets_seeded_v1_';
  static const String _readUpdatesPrefix = 'petready_read_updates_v1_';
  static const String _activePetPrefix = 'petready_active_pet_v1_';
  static const String _prepDonePrefix = 'petready_prep_done_v1_';
  static const String _customPrepPrefix = 'petready_custom_prep_v1_';
  static const String _evacPlanPrefix = 'petready_evac_plan_v1_';
  static const String _vetHospitalsPrefix = 'petready_vet_hospitals_v1_';
  static const String _preferredVetPrefix = 'petready_preferred_vet_v1_';
  static const String _sheltersPrefix = 'petready_shelters_v1_';
  static const String _preferredShelterPrefix = 'petready_preferred_shelter_v1_';
  static const String _contactsPrefix = 'petready_emergency_contacts_v1_';
  static const String _primaryContactPrefix = 'petready_primary_contact_v1_';
  static const String _medicalRecordsPrefix = 'petready_medical_records_v1_';
  static const String _ackAlertsPrefix = 'petready_ack_alerts_v1_';
  static const String _completedLessonsPrefix = 'petready_completed_lessons_v1_';
  static const String _quizScoresPrefix = 'petready_quiz_scores_v1_';
  static const String _remindersPrefix = 'petready_reminders_v1_';
  static const String _remindersSeededPrefix = 'petready_reminders_seeded_v1_';

  Future<SharedPreferences> _prefs() => SharedPreferences.getInstance();

  String _userKey(String prefix, String email) {
    return '$prefix${email.trim().toLowerCase()}';
  }

  Future<List<PetProfile>> loadPets(String email) async {
    final prefs = await _prefs();
    final petsKey = _userKey(_petsPrefix, email);
    final seededKey = _userKey(_seededPrefix, email);

    final alreadySeeded = prefs.getBool(seededKey) ?? false;
    if (!alreadySeeded) {
      final starterPets = _defaultStarterPets();
      await _savePets(prefs, petsKey, starterPets);
      await prefs.setBool(seededKey, true);
      return starterPets;
    }

    final raw = prefs.getString(petsKey);
    if (raw == null || raw.isEmpty) {
      return <PetProfile>[];
    }

    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded
          .whereType<Map<String, dynamic>>()
          .map(PetProfile.fromJson)
          .toList();
    } catch (_) {
      return <PetProfile>[];
    }
  }

  Future<List<PetProfile>> addPet({
    required String email,
    required PetProfile pet,
  }) async {
    final prefs = await _prefs();
    final pets = await loadPets(email);
    final updated = <PetProfile>[pet, ...pets];
    await _savePets(prefs, _userKey(_petsPrefix, email), updated);
    return updated;
  }

  Future<List<PetProfile>> updatePet({
    required String email,
    required PetProfile pet,
  }) async {
    final prefs = await _prefs();
    final pets = await loadPets(email);
    final updated = pets
        .map((existing) => existing.id == pet.id ? pet : existing)
        .toList();
    await _savePets(prefs, _userKey(_petsPrefix, email), updated);
    return updated;
  }

  Future<List<PetProfile>> removePet({
    required String email,
    required String petId,
  }) async {
    final prefs = await _prefs();
    final pets = await loadPets(email);
    final updated = pets.where((pet) => pet.id != petId).toList();
    await _savePets(prefs, _userKey(_petsPrefix, email), updated);

    final activeKey = _userKey(_activePetPrefix, email);
    if (prefs.getString(activeKey) == petId) {
      if (updated.isNotEmpty) {
        await prefs.setString(activeKey, updated.first.id);
      } else {
        await prefs.remove(activeKey);
      }
    }
    return updated;
  }

  Future<List<PetProfile>> togglePetVaccination({
    required String email,
    required String petId,
  }) async {
    final prefs = await _prefs();
    final pets = await loadPets(email);
    final updated = pets.map((pet) {
      if (pet.id != petId) {
        return pet;
      }
      return PetProfile(
        id: pet.id,
        name: pet.name,
        species: pet.species,
        breed: pet.breed,
        ageLabel: pet.ageLabel,
        weightKg: pet.weightKg,
        isVaccinated: !pet.isVaccinated,
        gender: pet.gender,
        color: pet.color,
        microchipId: pet.microchipId,
        notes: pet.notes,
      );
    }).toList();
    await _savePets(prefs, _userKey(_petsPrefix, email), updated);
    return updated;
  }

  Future<String?> loadActivePetId(String email) async {
    final prefs = await _prefs();
    return prefs.getString(_userKey(_activePetPrefix, email));
  }

  Future<void> setActivePetId({
    required String email,
    required String? petId,
  }) async {
    final prefs = await _prefs();
    final key = _userKey(_activePetPrefix, email);
    if (petId == null || petId.trim().isEmpty) {
      await prefs.remove(key);
    } else {
      await prefs.setString(key, petId.trim());
    }
  }

  Future<Set<String>> loadCompletedPrepIds(String email) async {
    final prefs = await _prefs();
    final list = prefs.getStringList(_userKey(_prepDonePrefix, email));
    return list?.toSet() ?? <String>{};
  }

  Future<Set<String>> togglePrepItem({
    required String email,
    required String itemId,
  }) async {
    final prefs = await _prefs();
    final key = _userKey(_prepDonePrefix, email);
    final current = prefs.getStringList(key)?.toSet() ?? <String>{};
    if (current.contains(itemId)) {
      current.remove(itemId);
    } else {
      current.add(itemId);
    }
    await prefs.setStringList(key, current.toList());
    return current;
  }

  Future<Set<String>> setCompletedPrepIds({
    required String email,
    required Set<String> itemIds,
  }) async {
    final prefs = await _prefs();
    final key = _userKey(_prepDonePrefix, email);
    await prefs.setStringList(key, itemIds.toList());
    return Set<String>.from(itemIds);
  }

  Future<List<PrepChecklistItem>> loadCustomPrepItems(String email) async {
    final prefs = await _prefs();
    final raw = prefs.getString(_userKey(_customPrepPrefix, email));
    if (raw == null || raw.isEmpty) {
      return <PrepChecklistItem>[];
    }
    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded
          .whereType<Map<String, dynamic>>()
          .map(PrepChecklistItem.fromJson)
          .toList();
    } catch (_) {
      return <PrepChecklistItem>[];
    }
  }

  Future<List<PrepChecklistItem>> addCustomPrepItem({
    required String email,
    required PrepChecklistItem item,
  }) async {
    final prefs = await _prefs();
    final current = await loadCustomPrepItems(email);
    final updated = <PrepChecklistItem>[item, ...current];
    final encoded = jsonEncode(updated.map((entry) => entry.toJson()).toList());
    await prefs.setString(_userKey(_customPrepPrefix, email), encoded);
    return updated;
  }

  Future<List<PrepChecklistItem>> removeCustomPrepItem({
    required String email,
    required String itemId,
  }) async {
    final prefs = await _prefs();
    final current = await loadCustomPrepItems(email);
    final updated = current.where((entry) => entry.id != itemId).toList();
    final encoded = jsonEncode(updated.map((entry) => entry.toJson()).toList());
    await prefs.setString(_userKey(_customPrepPrefix, email), encoded);

    final doneKey = _userKey(_prepDonePrefix, email);
    final doneIds = prefs.getStringList(doneKey)?.toSet() ?? <String>{};
    if (doneIds.remove(itemId)) {
      await prefs.setStringList(doneKey, doneIds.toList());
    }
    return updated;
  }

  Future<EvacuationPlan?> loadEvacuationPlan(String email) async {
    final prefs = await _prefs();
    final raw = prefs.getString(_userKey(_evacPlanPrefix, email));
    if (raw == null || raw.isEmpty) {
      return null;
    }
    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      return EvacuationPlan.fromJson(decoded);
    } catch (_) {
      return null;
    }
  }

  Future<EvacuationPlan> saveEvacuationPlan({
    required String email,
    required EvacuationPlan plan,
  }) async {
    final prefs = await _prefs();
    final stamped = plan.copyWith(
      updatedAtIso: DateTime.now().toUtc().toIso8601String(),
    );
    await prefs.setString(
      _userKey(_evacPlanPrefix, email),
      jsonEncode(stamped.toJson()),
    );
    return stamped;
  }

  Future<List<VetHospital>> loadCustomVetHospitals(String email) async {
    final prefs = await _prefs();
    final raw = prefs.getString(_userKey(_vetHospitalsPrefix, email));
    if (raw == null || raw.isEmpty) {
      return <VetHospital>[];
    }
    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded
          .whereType<Map<String, dynamic>>()
          .map(VetHospital.fromJson)
          .toList();
    } catch (_) {
      return <VetHospital>[];
    }
  }

  Future<List<VetHospital>> addCustomVetHospital({
    required String email,
    required VetHospital hospital,
  }) async {
    final prefs = await _prefs();
    final current = await loadCustomVetHospitals(email);
    final updated = <VetHospital>[hospital, ...current];
    final encoded = jsonEncode(updated.map((entry) => entry.toJson()).toList());
    await prefs.setString(_userKey(_vetHospitalsPrefix, email), encoded);
    return updated;
  }

  Future<List<VetHospital>> removeCustomVetHospital({
    required String email,
    required String hospitalId,
  }) async {
    final prefs = await _prefs();
    final current = await loadCustomVetHospitals(email);
    final updated = current.where((entry) => entry.id != hospitalId).toList();
    final encoded = jsonEncode(updated.map((entry) => entry.toJson()).toList());
    await prefs.setString(_userKey(_vetHospitalsPrefix, email), encoded);

    final prefKey = _userKey(_preferredVetPrefix, email);
    if (prefs.getString(prefKey) == hospitalId) {
      await prefs.remove(prefKey);
    }
    return updated;
  }

  Future<String?> loadPreferredVetId(String email) async {
    final prefs = await _prefs();
    return prefs.getString(_userKey(_preferredVetPrefix, email));
  }

  Future<void> setPreferredVetId({
    required String email,
    required String? hospitalId,
  }) async {
    final prefs = await _prefs();
    final key = _userKey(_preferredVetPrefix, email);
    if (hospitalId == null || hospitalId.trim().isEmpty) {
      await prefs.remove(key);
    } else {
      await prefs.setString(key, hospitalId.trim());
    }
  }

  Future<List<EmergencyShelter>> loadCustomShelters(String email) async {
    final prefs = await _prefs();
    final raw = prefs.getString(_userKey(_sheltersPrefix, email));
    if (raw == null || raw.isEmpty) {
      return <EmergencyShelter>[];
    }
    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded
          .whereType<Map<String, dynamic>>()
          .map(EmergencyShelter.fromJson)
          .toList();
    } catch (_) {
      return <EmergencyShelter>[];
    }
  }

  Future<List<EmergencyShelter>> addCustomShelter({
    required String email,
    required EmergencyShelter shelter,
  }) async {
    final prefs = await _prefs();
    final current = await loadCustomShelters(email);
    final updated = <EmergencyShelter>[shelter, ...current];
    final encoded = jsonEncode(updated.map((entry) => entry.toJson()).toList());
    await prefs.setString(_userKey(_sheltersPrefix, email), encoded);
    return updated;
  }

  Future<List<EmergencyShelter>> removeCustomShelter({
    required String email,
    required String shelterId,
  }) async {
    final prefs = await _prefs();
    final current = await loadCustomShelters(email);
    final updated = current.where((entry) => entry.id != shelterId).toList();
    final encoded = jsonEncode(updated.map((entry) => entry.toJson()).toList());
    await prefs.setString(_userKey(_sheltersPrefix, email), encoded);

    final prefKey = _userKey(_preferredShelterPrefix, email);
    if (prefs.getString(prefKey) == shelterId) {
      await prefs.remove(prefKey);
    }
    return updated;
  }

  Future<String?> loadPreferredShelterId(String email) async {
    final prefs = await _prefs();
    return prefs.getString(_userKey(_preferredShelterPrefix, email));
  }

  Future<void> setPreferredShelterId({
    required String email,
    required String? shelterId,
  }) async {
    final prefs = await _prefs();
    final key = _userKey(_preferredShelterPrefix, email);
    if (shelterId == null || shelterId.trim().isEmpty) {
      await prefs.remove(key);
    } else {
      await prefs.setString(key, shelterId.trim());
    }
  }

  Future<List<EmergencyContact>> loadCustomContacts(String email) async {
    final prefs = await _prefs();
    final raw = prefs.getString(_userKey(_contactsPrefix, email));
    if (raw == null || raw.isEmpty) {
      return <EmergencyContact>[];
    }
    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded
          .whereType<Map<String, dynamic>>()
          .map(EmergencyContact.fromJson)
          .toList();
    } catch (_) {
      return <EmergencyContact>[];
    }
  }

  Future<List<EmergencyContact>> addCustomContact({
    required String email,
    required EmergencyContact contact,
  }) async {
    final prefs = await _prefs();
    final current = await loadCustomContacts(email);
    final updated = <EmergencyContact>[contact, ...current];
    final encoded = jsonEncode(updated.map((entry) => entry.toJson()).toList());
    await prefs.setString(_userKey(_contactsPrefix, email), encoded);
    return updated;
  }

  Future<List<EmergencyContact>> removeCustomContact({
    required String email,
    required String contactId,
  }) async {
    final prefs = await _prefs();
    final current = await loadCustomContacts(email);
    final updated = current.where((entry) => entry.id != contactId).toList();
    final encoded = jsonEncode(updated.map((entry) => entry.toJson()).toList());
    await prefs.setString(_userKey(_contactsPrefix, email), encoded);

    final primaryKey = _userKey(_primaryContactPrefix, email);
    if (prefs.getString(primaryKey) == contactId) {
      await prefs.remove(primaryKey);
    }
    return updated;
  }

  Future<String?> loadPrimaryContactId(String email) async {
    final prefs = await _prefs();
    return prefs.getString(_userKey(_primaryContactPrefix, email));
  }

  Future<void> setPrimaryContactId({
    required String email,
    required String? contactId,
  }) async {
    final prefs = await _prefs();
    final key = _userKey(_primaryContactPrefix, email);
    if (contactId == null || contactId.trim().isEmpty) {
      await prefs.remove(key);
    } else {
      await prefs.setString(key, contactId.trim());
    }
  }

  Future<List<MedicalRecord>> loadMedicalRecords(String email) async {
    final prefs = await _prefs();
    final raw = prefs.getString(_userKey(_medicalRecordsPrefix, email));
    if (raw == null || raw.isEmpty) {
      return <MedicalRecord>[];
    }
    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded
          .whereType<Map<String, dynamic>>()
          .map(MedicalRecord.fromJson)
          .toList();
    } catch (_) {
      return <MedicalRecord>[];
    }
  }

  Future<List<MedicalRecord>> addMedicalRecord({
    required String email,
    required MedicalRecord record,
  }) async {
    final prefs = await _prefs();
    final current = await loadMedicalRecords(email);
    final updated = <MedicalRecord>[record, ...current];
    final encoded = jsonEncode(updated.map((entry) => entry.toJson()).toList());
    await prefs.setString(_userKey(_medicalRecordsPrefix, email), encoded);
    return updated;
  }

  Future<List<MedicalRecord>> updateMedicalRecord({
    required String email,
    required MedicalRecord record,
  }) async {
    final prefs = await _prefs();
    final current = await loadMedicalRecords(email);
    final updated = current
        .map((existing) => existing.id == record.id ? record : existing)
        .toList();
    final encoded = jsonEncode(updated.map((entry) => entry.toJson()).toList());
    await prefs.setString(_userKey(_medicalRecordsPrefix, email), encoded);
    return updated;
  }

  Future<List<MedicalRecord>> removeMedicalRecord({
    required String email,
    required String recordId,
  }) async {
    final prefs = await _prefs();
    final current = await loadMedicalRecords(email);
    final updated = current.where((entry) => entry.id != recordId).toList();
    final encoded = jsonEncode(updated.map((entry) => entry.toJson()).toList());
    await prefs.setString(_userKey(_medicalRecordsPrefix, email), encoded);
    return updated;
  }

  Future<Set<String>> loadAcknowledgedAlertIds(String email) async {
    final prefs = await _prefs();
    final list = prefs.getStringList(_userKey(_ackAlertsPrefix, email));
    return list?.toSet() ?? <String>{};
  }

  Future<Set<String>> toggleAlertAcknowledged({
    required String email,
    required String alertId,
  }) async {
    final prefs = await _prefs();
    final key = _userKey(_ackAlertsPrefix, email);
    final current = prefs.getStringList(key)?.toSet() ?? <String>{};
    if (current.contains(alertId)) {
      current.remove(alertId);
    } else {
      current.add(alertId);
    }
    await prefs.setStringList(key, current.toList());
    return current;
  }

  Future<Set<String>> loadCompletedLessonIds(String email) async {
    final prefs = await _prefs();
    final list = prefs.getStringList(_userKey(_completedLessonsPrefix, email));
    return list?.toSet() ?? <String>{};
  }

  Future<Set<String>> toggleLessonCompleted({
    required String email,
    required String lessonId,
  }) async {
    final prefs = await _prefs();
    final key = _userKey(_completedLessonsPrefix, email);
    final current = prefs.getStringList(key)?.toSet() ?? <String>{};
    if (current.contains(lessonId)) {
      current.remove(lessonId);
    } else {
      current.add(lessonId);
    }
    await prefs.setStringList(key, current.toList());
    return current;
  }

  Future<Map<String, int>> loadModuleQuizScores(String email) async {
    final prefs = await _prefs();
    final raw = prefs.getString(_userKey(_quizScoresPrefix, email));
    if (raw == null || raw.isEmpty) {
      return <String, int>{};
    }
    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      final scores = <String, int>{};
      decoded.forEach((key, value) {
        if (value is num) {
          scores[key] = value.toInt();
        }
      });
      return scores;
    } catch (_) {
      return <String, int>{};
    }
  }

  Future<Map<String, int>> saveModuleQuizScore({
    required String email,
    required String moduleId,
    required int score,
  }) async {
    final prefs = await _prefs();
    final current = await loadModuleQuizScores(email);
    final previous = current[moduleId];
    if (previous == null || score > previous) {
      current[moduleId] = score;
      await prefs.setString(
        _userKey(_quizScoresPrefix, email),
        jsonEncode(current),
      );
    }
    return current;
  }

  Future<List<CareReminder>> loadReminders(String email) async {
    final prefs = await _prefs();
    final key = _userKey(_remindersPrefix, email);
    final seededKey = _userKey(_remindersSeededPrefix, email);

    final alreadySeeded = prefs.getBool(seededKey) ?? false;
    if (!alreadySeeded) {
      final starters = CareReminderDefaults.starterReminders();
      final encoded =
          jsonEncode(starters.map((entry) => entry.toJson()).toList());
      await prefs.setString(key, encoded);
      await prefs.setBool(seededKey, true);
      return starters;
    }

    final raw = prefs.getString(key);
    if (raw == null || raw.isEmpty) {
      return <CareReminder>[];
    }
    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded
          .whereType<Map<String, dynamic>>()
          .map(CareReminder.fromJson)
          .toList();
    } catch (_) {
      return <CareReminder>[];
    }
  }

  Future<List<CareReminder>> addReminder({
    required String email,
    required CareReminder reminder,
  }) async {
    final prefs = await _prefs();
    final current = await loadReminders(email);
    final updated = <CareReminder>[reminder, ...current];
    await _saveReminders(prefs, email, updated);
    return updated;
  }

  Future<List<CareReminder>> updateReminder({
    required String email,
    required CareReminder reminder,
  }) async {
    final prefs = await _prefs();
    final current = await loadReminders(email);
    final updated = current
        .map((existing) => existing.id == reminder.id ? reminder : existing)
        .toList();
    await _saveReminders(prefs, email, updated);
    return updated;
  }

  Future<List<CareReminder>> toggleReminderCompleted({
    required String email,
    required String reminderId,
  }) async {
    final prefs = await _prefs();
    final current = await loadReminders(email);
    final updated = current.map((existing) {
      if (existing.id != reminderId) {
        return existing;
      }
      return existing.copyWith(isCompleted: !existing.isCompleted);
    }).toList();
    await _saveReminders(prefs, email, updated);
    return updated;
  }

  Future<List<CareReminder>> removeReminder({
    required String email,
    required String reminderId,
  }) async {
    final prefs = await _prefs();
    final current = await loadReminders(email);
    final updated =
        current.where((existing) => existing.id != reminderId).toList();
    await _saveReminders(prefs, email, updated);
    return updated;
  }

  Future<void> _saveReminders(
    SharedPreferences prefs,
    String email,
    List<CareReminder> reminders,
  ) async {
    final encoded =
        jsonEncode(reminders.map((entry) => entry.toJson()).toList());
    await prefs.setString(_userKey(_remindersPrefix, email), encoded);
  }

  Future<Set<String>> loadReadUpdateIds(String email) async {
    final prefs = await _prefs();
    final list = prefs.getStringList(_userKey(_readUpdatesPrefix, email));
    return list?.toSet() ?? <String>{};
  }

  Future<Set<String>> markUpdateRead({
    required String email,
    required String updateId,
  }) async {
    final prefs = await _prefs();
    final key = _userKey(_readUpdatesPrefix, email);
    final current = prefs.getStringList(key)?.toSet() ?? <String>{};
    current.add(updateId);
    await prefs.setStringList(key, current.toList());
    return current;
  }

  Future<void> migrateUserEmail({
    required String oldEmail,
    required String newEmail,
  }) async {
    final oldNorm = oldEmail.trim().toLowerCase();
    final newNorm = newEmail.trim().toLowerCase();
    if (oldNorm == newNorm) {
      return;
    }

    final prefs = await _prefs();
    final oldPetsKey = _userKey(_petsPrefix, oldNorm);
    final newPetsKey = _userKey(_petsPrefix, newNorm);
    final oldSeededKey = _userKey(_seededPrefix, oldNorm);
    final newSeededKey = _userKey(_seededPrefix, newNorm);
    final oldReadKey = _userKey(_readUpdatesPrefix, oldNorm);
    final newReadKey = _userKey(_readUpdatesPrefix, newNorm);
    final oldActivePetKey = _userKey(_activePetPrefix, oldNorm);
    final newActivePetKey = _userKey(_activePetPrefix, newNorm);
    final oldPrepKey = _userKey(_prepDonePrefix, oldNorm);
    final newPrepKey = _userKey(_prepDonePrefix, newNorm);
    final oldCustomPrepKey = _userKey(_customPrepPrefix, oldNorm);
    final newCustomPrepKey = _userKey(_customPrepPrefix, newNorm);
    final oldEvacKey = _userKey(_evacPlanPrefix, oldNorm);
    final newEvacKey = _userKey(_evacPlanPrefix, newNorm);
    final oldVetKey = _userKey(_vetHospitalsPrefix, oldNorm);
    final newVetKey = _userKey(_vetHospitalsPrefix, newNorm);
    final oldPrefVetKey = _userKey(_preferredVetPrefix, oldNorm);
    final newPrefVetKey = _userKey(_preferredVetPrefix, newNorm);
    final oldShelterKey = _userKey(_sheltersPrefix, oldNorm);
    final newShelterKey = _userKey(_sheltersPrefix, newNorm);
    final oldPrefShelterKey = _userKey(_preferredShelterPrefix, oldNorm);
    final newPrefShelterKey = _userKey(_preferredShelterPrefix, newNorm);
    final oldContactsKey = _userKey(_contactsPrefix, oldNorm);
    final newContactsKey = _userKey(_contactsPrefix, newNorm);
    final oldPrimaryContactKey = _userKey(_primaryContactPrefix, oldNorm);
    final newPrimaryContactKey = _userKey(_primaryContactPrefix, newNorm);
    final oldMedicalKey = _userKey(_medicalRecordsPrefix, oldNorm);
    final newMedicalKey = _userKey(_medicalRecordsPrefix, newNorm);
    final oldAckKey = _userKey(_ackAlertsPrefix, oldNorm);
    final newAckKey = _userKey(_ackAlertsPrefix, newNorm);
    final oldLessonsKey = _userKey(_completedLessonsPrefix, oldNorm);
    final newLessonsKey = _userKey(_completedLessonsPrefix, newNorm);
    final oldQuizKey = _userKey(_quizScoresPrefix, oldNorm);
    final newQuizKey = _userKey(_quizScoresPrefix, newNorm);
    final oldRemindersKey = _userKey(_remindersPrefix, oldNorm);
    final newRemindersKey = _userKey(_remindersPrefix, newNorm);
    final oldRemSeededKey = _userKey(_remindersSeededPrefix, oldNorm);
    final newRemSeededKey = _userKey(_remindersSeededPrefix, newNorm);

    final petsJson = prefs.getString(oldPetsKey);
    if (petsJson != null) {
      await prefs.setString(newPetsKey, petsJson);
      await prefs.remove(oldPetsKey);
    }

    final seeded = prefs.getBool(oldSeededKey);
    if (seeded != null) {
      await prefs.setBool(newSeededKey, seeded);
      await prefs.remove(oldSeededKey);
    }

    final readIds = prefs.getStringList(oldReadKey);
    if (readIds != null) {
      await prefs.setStringList(newReadKey, readIds);
      await prefs.remove(oldReadKey);
    }

    final activePetId = prefs.getString(oldActivePetKey);
    if (activePetId != null) {
      await prefs.setString(newActivePetKey, activePetId);
      await prefs.remove(oldActivePetKey);
    }

    final prepIds = prefs.getStringList(oldPrepKey);
    if (prepIds != null) {
      await prefs.setStringList(newPrepKey, prepIds);
      await prefs.remove(oldPrepKey);
    }

    final customPrepJson = prefs.getString(oldCustomPrepKey);
    if (customPrepJson != null) {
      await prefs.setString(newCustomPrepKey, customPrepJson);
      await prefs.remove(oldCustomPrepKey);
    }

    final evacJson = prefs.getString(oldEvacKey);
    if (evacJson != null) {
      await prefs.setString(newEvacKey, evacJson);
      await prefs.remove(oldEvacKey);
    }

    final vetJson = prefs.getString(oldVetKey);
    if (vetJson != null) {
      await prefs.setString(newVetKey, vetJson);
      await prefs.remove(oldVetKey);
    }

    final prefVet = prefs.getString(oldPrefVetKey);
    if (prefVet != null) {
      await prefs.setString(newPrefVetKey, prefVet);
      await prefs.remove(oldPrefVetKey);
    }

    final shelterJson = prefs.getString(oldShelterKey);
    if (shelterJson != null) {
      await prefs.setString(newShelterKey, shelterJson);
      await prefs.remove(oldShelterKey);
    }

    final prefShelter = prefs.getString(oldPrefShelterKey);
    if (prefShelter != null) {
      await prefs.setString(newPrefShelterKey, prefShelter);
      await prefs.remove(oldPrefShelterKey);
    }

    final contactsJson = prefs.getString(oldContactsKey);
    if (contactsJson != null) {
      await prefs.setString(newContactsKey, contactsJson);
      await prefs.remove(oldContactsKey);
    }

    final primaryContact = prefs.getString(oldPrimaryContactKey);
    if (primaryContact != null) {
      await prefs.setString(newPrimaryContactKey, primaryContact);
      await prefs.remove(oldPrimaryContactKey);
    }

    final medicalJson = prefs.getString(oldMedicalKey);
    if (medicalJson != null) {
      await prefs.setString(newMedicalKey, medicalJson);
      await prefs.remove(oldMedicalKey);
    }

    final ackIds = prefs.getStringList(oldAckKey);
    if (ackIds != null) {
      await prefs.setStringList(newAckKey, ackIds);
      await prefs.remove(oldAckKey);
    }

    final lessonIds = prefs.getStringList(oldLessonsKey);
    if (lessonIds != null) {
      await prefs.setStringList(newLessonsKey, lessonIds);
      await prefs.remove(oldLessonsKey);
    }

    final quizJson = prefs.getString(oldQuizKey);
    if (quizJson != null) {
      await prefs.setString(newQuizKey, quizJson);
      await prefs.remove(oldQuizKey);
    }

    final remindersJson = prefs.getString(oldRemindersKey);
    if (remindersJson != null) {
      await prefs.setString(newRemindersKey, remindersJson);
      await prefs.remove(oldRemindersKey);
    }

    final remSeeded = prefs.getBool(oldRemSeededKey);
    if (remSeeded != null) {
      await prefs.setBool(newRemSeededKey, remSeeded);
      await prefs.remove(oldRemSeededKey);
    }
  }

  Future<void> _savePets(
    SharedPreferences prefs,
    String key,
    List<PetProfile> pets,
  ) async {
    final encoded = jsonEncode(pets.map((pet) => pet.toJson()).toList());
    await prefs.setString(key, encoded);
  }

  List<PetProfile> _defaultStarterPets() {
    return const <PetProfile>[
      PetProfile(
        id: 'starter_bruno',
        name: 'Bruno',
        species: PetSpecies.dog,
        breed: 'Golden Retriever',
        ageLabel: '2 yrs',
        weightKg: 26.5,
        isVaccinated: true,
        gender: PetGender.male,
        color: 'Golden',
      ),
      PetProfile(
        id: 'starter_milo',
        name: 'Milo',
        species: PetSpecies.cat,
        breed: 'Ginger Tabby',
        ageLabel: '1 yr',
        weightKg: 4.2,
        isVaccinated: true,
        gender: PetGender.male,
        color: 'Ginger & White',
      ),
    ];
  }
}
