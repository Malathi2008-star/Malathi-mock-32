import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:rainwater_calculator/models/pet_content.dart';
import 'package:rainwater_calculator/models/user_account.dart';
import 'package:rainwater_calculator/screens/dashboard_screen.dart';
import 'package:rainwater_calculator/services/pet_service.dart';
import 'package:rainwater_calculator/theme/app_theme.dart';

void main() {
  const testUser = UserAccount(
    fullName: 'Maya Krishnan',
    email: 'maya@petready.app',
    mobile: '+91 98765 43210',
    passwordSalt: 'salt',
    passwordDigest: 'digest',
    createdAtIso: '2026-12-31T00:00:00Z',
  );

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('PetService multi-pet helpers', () {
    test('persists active pet selection and reassigns when removed', () async {
      final service = PetService();
      await service.loadPets(testUser.email);

      expect(await service.loadActivePetId(testUser.email), isNull);

      await service.setActivePetId(
        email: testUser.email,
        petId: 'starter_milo',
      );
      expect(await service.loadActivePetId(testUser.email), 'starter_milo');

      await service.removePet(email: testUser.email, petId: 'starter_milo');
      expect(await service.loadActivePetId(testUser.email), 'starter_bruno');
    });

    test('toggles vaccination status per pet', () async {
      final service = PetService();
      await service.loadPets(testUser.email);

      final toggledOff = await service.togglePetVaccination(
        email: testUser.email,
        petId: 'starter_bruno',
      );
      expect(
        toggledOff.firstWhere((pet) => pet.id == 'starter_bruno').isVaccinated,
        isFalse,
      );

      final toggledOn = await service.togglePetVaccination(
        email: testUser.email,
        petId: 'starter_bruno',
      );
      expect(
        toggledOn.firstWhere((pet) => pet.id == 'starter_bruno').isVaccinated,
        isTrue,
      );
    });

    test('migrates active pet selection when user email changes', () async {
      final service = PetService();
      await service.loadPets('old@petready.app');
      await service.setActivePetId(
        email: 'old@petready.app',
        petId: 'starter_milo',
      );

      await service.migrateUserEmail(
        oldEmail: 'old@petready.app',
        newEmail: 'new@petready.app',
      );

      expect(await service.loadActivePetId('new@petready.app'), 'starter_milo');
      expect(await service.loadActivePetId('old@petready.app'), isNull);
    });
  });

  group('DashboardScreen multi-pet management', () {
    Future<void> pumpPetsTab(WidgetTester tester, PetService service) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: DashboardScreen(
            user: testUser,
            petService: service,
            onSignOut: () {},
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Pets'));
      await tester.pumpAndSettle();
    }

    testWidgets('switches primary pet and toggles vaccination status',
        (tester) async {
      final service = PetService();
      await pumpPetsTab(tester, service);

      expect(find.text('Active pet: Bruno'), findsOneWidget);

      await tester.ensureVisible(
        find.byKey(const Key('set_active_pet_starter_milo')),
      );
      await tester.tap(find.byKey(const Key('set_active_pet_starter_milo')));
      await tester.pumpAndSettle();

      expect(find.text('Active pet: Milo'), findsOneWidget);
      expect(await service.loadActivePetId(testUser.email), 'starter_milo');

      await tester.ensureVisible(
        find.byKey(const Key('toggle_vaccine_starter_milo')),
      );
      await tester.tap(find.byKey(const Key('toggle_vaccine_starter_milo')));
      await tester.pumpAndSettle();

      expect(
        find.descendant(
          of: find.byKey(const Key('toggle_vaccine_starter_milo')),
          matching: find.text('Due'),
        ),
        findsOneWidget,
      );
    });

    testWidgets('filters multiple pets by search query and species chip',
        (tester) async {
      final service = PetService();
      await service.addPet(
        email: testUser.email,
        pet: const PetProfile(
          id: 'pet_kiwi',
          name: 'Kiwi',
          species: PetSpecies.bird,
          breed: 'Cockatiel',
          ageLabel: '1 yr',
          weightKg: 0.1,
          isVaccinated: false,
        ),
      );

      await pumpPetsTab(tester, service);

      await tester.enterText(
        find.byKey(const Key('pet_search_field')),
        'cockatiel',
      );
      await tester.pumpAndSettle();
      expect(find.text('Kiwi'), findsOneWidget);
      expect(find.text('Bruno'), findsNothing);

      await tester.enterText(find.byKey(const Key('pet_search_field')), 'zzz');
      await tester.pumpAndSettle();
      expect(find.text('No matching pets'), findsOneWidget);

      await tester.tap(find.byKey(const Key('clear_pet_filters_button')));
      await tester.pumpAndSettle();
      expect(find.text('Bruno'), findsOneWidget);
      expect(find.text('Milo'), findsOneWidget);
      expect(find.text('Kiwi'), findsOneWidget);

      await tester.ensureVisible(
        find.byKey(const Key('pet_species_filter_cat')),
      );
      await tester.tap(find.byKey(const Key('pet_species_filter_cat')));
      await tester.pumpAndSettle();
      expect(find.text('Milo'), findsOneWidget);
      expect(find.text('Bruno'), findsNothing);
    });

    testWidgets('confirms removal and restores pet on Undo', (tester) async {
      final service = PetService();
      await pumpPetsTab(tester, service);

      await tester.ensureVisible(
        find.byKey(const Key('remove_pet_starter_milo')),
      );
      await tester.tap(find.byKey(const Key('remove_pet_starter_milo')));
      await tester.pumpAndSettle();

      expect(find.text('Remove Milo?'), findsOneWidget);
      await tester.tap(find.byKey(const Key('confirm_remove_pet_button')));
      await tester.pumpAndSettle();

      expect(find.text('Milo'), findsNothing);
      expect(find.text('Undo'), findsOneWidget);

      await tester.tap(find.text('Undo'));
      await tester.pumpAndSettle();

      expect(find.text('Milo'), findsOneWidget);
    });
  });
}
