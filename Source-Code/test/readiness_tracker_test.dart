import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:rainwater_calculator/models/disaster_alert.dart';
import 'package:rainwater_calculator/models/evacuation_plan.dart';
import 'package:rainwater_calculator/models/learning_module.dart';
import 'package:rainwater_calculator/models/medical_record.dart';
import 'package:rainwater_calculator/models/pet_content.dart';
import 'package:rainwater_calculator/models/emergency_contact.dart';
import 'package:rainwater_calculator/models/emergency_shelter.dart';
import 'package:rainwater_calculator/models/vet_hospital.dart';
import 'package:rainwater_calculator/screens/readiness_tracker_screen.dart';
import 'package:rainwater_calculator/theme/app_theme.dart';
import 'package:rainwater_calculator/utils/readiness_tracker.dart';

void main() {
  group('ReadinessTracker.calculate', () {
    test('returns Getting Started when account has no completed items', () {
      final snapshot = ReadinessTracker.calculate(
        pets: const <PetProfile>[],
        completedPrepIds: const <String>{},
        customPrepItems: const <PrepChecklistItem>[],
        evacuationPlan: null,
        customVets: const <VetHospital>[],
        preferredVetId: null,
        customShelters: const <EmergencyShelter>[],
        preferredShelterId: null,
        customContacts: const <EmergencyContact>[],
        primaryContactId: null,
        medicalRecords: const <MedicalRecord>[],
        acknowledgedAlertIds: const <String>{},
        completedLessonIds: const <String>{},
      );

      expect(snapshot.overallPercent, 0);
      expect(snapshot.statusLabel, 'Getting Started');
      expect(snapshot.completedCategoriesCount, 0);
      expect(snapshot.categories.length, 9);
      expect(snapshot.nextActions.length, 3);
    });

    test('reaches 100% PetReady Pro when all 9 areas are complete', () {
      const pet = PetProfile(
        id: 'pet_1',
        name: 'Bruno',
        species: PetSpecies.dog,
        breed: 'Golden Retriever',
        ageLabel: '2 yrs',
        weightKg: 26.0,
        isVaccinated: true,
      );
      final allPrepIds = PetReadyContent.readinessChecklist
          .map((item) => item.id)
          .toSet();
      final allAlertIds = DisasterAlertDefaults.sampleAlerts
          .map((alert) => alert.id)
          .toSet();
      final allLessonIds = PetSafetyLearningContent.modules
          .expand((module) => module.lessons.map((lesson) => lesson.id))
          .toSet();

      final snapshot = ReadinessTracker.calculate(
        pets: const [pet],
        completedPrepIds: allPrepIds,
        customPrepItems: const <PrepChecklistItem>[],
        evacuationPlan: const EvacuationPlan(
          primaryShelter: 'Shelter A',
          backupShelter: 'Shelter B',
          meetingPoint: 'Park',
          vetClinicName: 'Vet Clinic',
          vetPhone: '9876543210',
          backupContactName: 'Neighbor',
          backupContactPhone: '9000011111',
          primaryRoute: 'Main Rd',
          carrierLocation: 'Exit Closet',
        ),
        customVets: const [
          VetHospital(
            id: 'vet_1',
            name: 'Vet Clinic',
            address: '1 Main',
            phone: '9876543210',
            hours: '24/7',
            isOpen24Hours: true,
            isCustom: true,
          ),
        ],
        preferredVetId: 'vet_1',
        customShelters: const [
          EmergencyShelter(
            id: 'sh_1',
            name: 'Shelter A',
            address: '2 Main',
            phone: '9876543210',
            capacity: '10',
            isOpen24Hours: true,
            isCustom: true,
          ),
        ],
        preferredShelterId: 'sh_1',
        customContacts: const [
          EmergencyContact(
            id: 'ct_1',
            name: 'Arun',
            role: 'Neighbor',
            phone: '9000011111',
            category: ContactCategory.family,
            isCustom: true,
          ),
        ],
        primaryContactId: 'ct_1',
        medicalRecords: const [
          MedicalRecord(
            id: 'med_1',
            petId: 'pet_1',
            title: 'Rabies',
            type: MedicalRecordType.vaccination,
            date: '2026-12-01',
          ),
        ],
        acknowledgedAlertIds: allAlertIds,
        completedLessonIds: allLessonIds,
      );

      expect(snapshot.overallPercent, 100);
      expect(snapshot.statusLabel, 'PetReady Pro');
      expect(snapshot.completedCategoriesCount, 9);
      expect(snapshot.nextActions, isEmpty);
    });
  });

  group('ReadinessTrackerScreen', () {
    testWidgets('displays score, filters areas, and triggers category callback',
        (tester) async {
      final snapshot = ReadinessTracker.calculate(
        pets: const [
          PetProfile(
            id: 'pet_1',
            name: 'Bruno',
            species: PetSpecies.dog,
            breed: 'Golden Retriever',
            ageLabel: '2 yrs',
            weightKg: 26.0,
            isVaccinated: true,
          ),
        ],
        completedPrepIds: const <String>{},
        customPrepItems: const <PrepChecklistItem>[],
        evacuationPlan: null,
        customVets: const <VetHospital>[],
        preferredVetId: null,
        customShelters: const <EmergencyShelter>[],
        preferredShelterId: null,
        customContacts: const <EmergencyContact>[],
        primaryContactId: null,
        medicalRecords: const <MedicalRecord>[],
        acknowledgedAlertIds: const <String>{},
        completedLessonIds: const <String>{},
      );

      String? openedId;
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: ReadinessTrackerScreen(
            snapshot: snapshot,
            onOpenCategory: (id) => openedId = id,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('tracker_overall_percent')), findsOneWidget);
      expect(find.text('1 of 9 areas complete'), findsOneWidget);

      await tester.ensureVisible(
        find.byKey(const Key('tracker_filter_completed')),
      );
      await tester.tap(find.byKey(const Key('tracker_filter_completed')));
      await tester.pumpAndSettle();

      expect(find.text('Pet Profiles & Vaccines'), findsOneWidget);
      expect(find.text('Evacuation Plan'), findsNothing);

      await tester.tap(find.byKey(const Key('tracker_card_pets')));
      await tester.pump();
      expect(openedId, 'pets');
    });
  });
}
