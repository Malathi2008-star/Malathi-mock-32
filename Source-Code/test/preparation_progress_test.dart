import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:rainwater_calculator/models/evacuation_plan.dart';
import 'package:rainwater_calculator/models/medical_record.dart';
import 'package:rainwater_calculator/models/pet_content.dart';
import 'package:rainwater_calculator/models/preparation_progress.dart';
import 'package:rainwater_calculator/screens/preparation_progress_screen.dart';
import 'package:rainwater_calculator/theme/app_theme.dart';

void main() {
  group('PreparationProgressSnapshot', () {
    test('reports Getting Started tier when household data is empty', () {
      final snapshot = PreparationProgressSnapshot.compute(
        pets: const <PetProfile>[],
        totalPrepItems: 8,
        completedPrepItems: 0,
        evacuationPlan: null,
        customVetCount: 0,
        customShelterCount: 0,
        customContactCount: 0,
        medicalRecords: const <MedicalRecord>[],
        acknowledgedAlertIds: const <String>{},
        completedLessonIds: const <String>{},
      );

      expect(snapshot.overallPercent, 0);
      expect(snapshot.tier, ReadinessTier.gettingStarted);
      expect(snapshot.completedPillarsCount, 0);
      expect(snapshot.totalPillarsCount, 7);
      expect(snapshot.nextActions.length, 3);
    });

    test('calculates higher readiness tier as pillars are completed', () {
      const pets = <PetProfile>[
        PetProfile(
          id: 'p1',
          name: 'Bruno',
          species: PetSpecies.dog,
          breed: 'Golden Retriever',
          ageLabel: '2 yrs',
          weightKg: 26.5,
          isVaccinated: true,
        ),
      ];
      const fullPlan = EvacuationPlan(
        primaryShelter: 'Oakwood Lodge',
        backupShelter: 'Relative home',
        meetingPoint: 'Park gate',
        vetClinicName: 'City Vet',
        vetPhone: '9876543210',
        backupContactName: 'Arun',
        backupContactPhone: '9000011111',
        primaryRoute: 'Main Bypass',
        carrierLocation: 'Hallway closet',
      );
      const records = <MedicalRecord>[
        MedicalRecord(
          id: 'm1',
          petId: 'p1',
          title: 'Rabies Booster',
          type: MedicalRecordType.vaccination,
          date: '2026-12-01',
        ),
      ];

      final snapshot = PreparationProgressSnapshot.compute(
        pets: pets,
        totalPrepItems: 8,
        completedPrepItems: 8,
        evacuationPlan: fullPlan,
        customVetCount: 1,
        customShelterCount: 1,
        customContactCount: 1,
        medicalRecords: records,
        acknowledgedAlertIds: const <String>{
          'alert_flood_warning',
          'alert_heatwave_warning',
          'alert_cyclone_watch',
          'alert_smoke_advisory',
          'alert_aftershock_advisory',
        },
        completedLessonIds: const <String>{},
      );

      expect(snapshot.completedPillarsCount, 6);
      expect(snapshot.overallPercent, greaterThanOrEqualTo(80));
      expect(snapshot.tier, ReadinessTier.almostReady);
      expect(snapshot.nextActions.single.id, 'learning');
    });
  });

  group('PreparationProgressScreen', () {
    testWidgets('displays score, next steps, and routes pillar taps',
        (tester) async {
      String? tappedPillar;
      final snapshot = PreparationProgressSnapshot.compute(
        pets: const <PetProfile>[],
        totalPrepItems: 8,
        completedPrepItems: 4,
        evacuationPlan: null,
        customVetCount: 1,
        customShelterCount: 0,
        customContactCount: 0,
        medicalRecords: const <MedicalRecord>[],
        acknowledgedAlertIds: const <String>{},
        completedLessonIds: const <String>{},
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: PreparationProgressScreen(
            snapshot: snapshot,
            ownerName: 'Maya Krishnan',
            onNavigatePillar: (id) => tappedPillar = id,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('progress_overall_percent')), findsOneWidget);
      expect(find.text('Recommended Next Steps'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.byKey(const Key('pillar_card_checklist')),
        250,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.byKey(const Key('pillar_card_checklist')));
      await tester.pump();

      expect(tappedPillar, 'checklist');
    });
  });
}
