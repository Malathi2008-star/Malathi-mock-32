import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:rainwater_calculator/models/evacuation_plan.dart';
import 'package:rainwater_calculator/models/pet_content.dart';
import 'package:rainwater_calculator/screens/evacuation_planner_screen.dart';
import 'package:rainwater_calculator/services/pet_service.dart';
import 'package:rainwater_calculator/theme/app_theme.dart';

void main() {
  const samplePets = <PetProfile>[
    PetProfile(
      id: 'starter_bruno',
      name: 'Bruno',
      species: PetSpecies.dog,
      breed: 'Golden Retriever',
      ageLabel: '2 yrs',
      weightKg: 26.5,
      isVaccinated: true,
    ),
    PetProfile(
      id: 'starter_milo',
      name: 'Milo',
      species: PetSpecies.cat,
      breed: 'Ginger Tabby',
      ageLabel: '1 yr',
      weightKg: 4.2,
      isVaccinated: true,
    ),
  ];

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('EvacuationPlan & PetService', () {
    test('counts core fields and serializes cleanly', () {
      const plan = EvacuationPlan(
        primaryShelter: 'GreenPark Pet Hotel',
        backupShelter: 'Sister home',
        meetingPoint: 'Park gate',
        vetClinicName: 'City Vet 24/7',
        vetPhone: '9876543210',
        backupContactName: 'Arun',
        backupContactPhone: '9000011111',
        primaryRoute: 'NH-544 East',
        carrierLocation: 'Hallway closet',
        notes: 'Keep spare calming towel.',
      );

      expect(plan.completedCoreFields, EvacuationPlan.totalCoreFields);
      expect(plan.isComplete, isTrue);

      final roundTrip = EvacuationPlan.fromJson(plan.toJson());
      expect(roundTrip.primaryShelter, 'GreenPark Pet Hotel');
      expect(roundTrip.vetClinicName, 'City Vet 24/7');
      expect(roundTrip.notes, 'Keep spare calming towel.');
    });

    test('persists evacuation plan and migrates across email change', () async {
      final service = PetService();
      expect(await service.loadEvacuationPlan('old@petready.app'), isNull);

      final saved = await service.saveEvacuationPlan(
        email: 'old@petready.app',
        plan: const EvacuationPlan(
          primaryShelter: 'Oakwood Pet Lodge',
          vetClinicName: 'CareVet',
          vetPhone: '+91 98765 43210',
        ),
      );
      expect(saved.updatedAtIso, isNotEmpty);

      await service.migrateUserEmail(
        oldEmail: 'old@petready.app',
        newEmail: 'new@petready.app',
      );

      final migrated = await service.loadEvacuationPlan('new@petready.app');
      expect(migrated, isNotNull);
      expect(migrated!.primaryShelter, 'Oakwood Pet Lodge');
      expect(await service.loadEvacuationPlan('old@petready.app'), isNull);
    });
  });

  group('EvacuationPlannerScreen', () {
    testWidgets('validates required shelter and invalid phone numbers',
        (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: EvacuationPlannerScreen(
            pets: samplePets,
            ownerName: 'Maya Krishnan',
            onSavePlan: (plan) async => plan,
          ),
        ),
      );

      await tester.scrollUntilVisible(
        find.byKey(const Key('save_evac_plan_button')),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.byKey(const Key('save_evac_plan_button')));
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(
        find.text('Please enter a primary pet-friendly shelter or address.'),
        -200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(
        find.text('Please enter a primary pet-friendly shelter or address.'),
        findsOneWidget,
      );

      await tester.scrollUntilVisible(
        find.byKey(const Key('evac_vet_phone_field')),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.enterText(
        find.byKey(const Key('evac_vet_phone_field')),
        '123',
      );
      await tester.pumpAndSettle();

      expect(
        find.text('Enter a valid mobile number (10-15 digits).'),
        findsOneWidget,
      );
    });

    testWidgets('saves plan and renders shareable evacuation summary',
        (tester) async {
      final service = PetService();

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: EvacuationPlannerScreen(
            pets: samplePets,
            ownerName: 'Maya Krishnan',
            onSavePlan: (plan) => service.saveEvacuationPlan(
              email: 'maya@petready.app',
              plan: plan,
            ),
          ),
        ),
      );

      await tester.scrollUntilVisible(
        find.byKey(const Key('evac_primary_shelter_field')),
        150,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.enterText(
        find.byKey(const Key('evac_primary_shelter_field')),
        'GreenPark Pet Hotel',
      );
      await tester.scrollUntilVisible(
        find.byKey(const Key('save_evac_plan_button')),
        250,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.byKey(const Key('save_evac_plan_button')));
      await tester.pumpAndSettle();

      final saved = await service.loadEvacuationPlan('maya@petready.app');
      expect(saved?.primaryShelter, 'GreenPark Pet Hotel');

      await tester.tap(find.byKey(const Key('share_evac_plan_button')));
      await tester.pumpAndSettle();

      expect(find.text('Shareable Evacuation Card'), findsOneWidget);
      expect(find.byKey(const Key('evac_summary_text')), findsOneWidget);
    });
  });
}
