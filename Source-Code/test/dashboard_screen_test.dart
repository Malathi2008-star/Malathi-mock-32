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

  group('PetService', () {
    test('seeds starter pets once and supports adding and removing pets',
        () async {
      final service = PetService();
      final initial = await service.loadPets(testUser.email);
      expect(initial.length, 2);

      const newPet = PetProfile(
        id: 'pet_luna',
        name: 'Luna',
        species: PetSpecies.dog,
        breed: 'Beagle',
        ageLabel: '2 yrs',
        weightKg: 9.4,
        isVaccinated: true,
      );
      final afterAdd = await service.addPet(email: testUser.email, pet: newPet);
      expect(afterAdd.length, 3);
      expect(afterAdd.first.name, 'Luna');

      final afterRemove = await service.removePet(
        email: testUser.email,
        petId: 'starter_bruno',
      );
      expect(afterRemove.length, 2);
      expect(afterRemove.any((pet) => pet.id == 'starter_bruno'), isFalse);

      await service.removePet(email: testUser.email, petId: 'starter_milo');
      final afterClear = await service.removePet(
        email: testUser.email,
        petId: 'pet_luna',
      );
      expect(afterClear, isEmpty);

      // Should remain empty once seeded rather than re-adding starters.
      final reloaded = await service.loadPets(testUser.email);
      expect(reloaded, isEmpty);
    });

    test('persists read safety update IDs per user', () async {
      final service = PetService();
      expect(await service.loadReadUpdateIds(testUser.email), isEmpty);

      await service.markUpdateRead(
        email: testUser.email,
        updateId: 'update_heat',
      );
      final readIds = await service.loadReadUpdateIds(testUser.email);
      expect(readIds, contains('update_heat'));
    });
  });

  group('DashboardScreen', () {
    testWidgets(
      'displays logged-in username, pets, emergency guides, and safety updates',
      (tester) async {
        var signedOut = false;

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.light,
            home: DashboardScreen(
              user: testUser,
              onSignOut: () => signedOut = true,
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Hi, Maya!'), findsOneWidget);
        expect(find.text('Welcome back, Maya Krishnan'), findsOneWidget);
        expect(find.text('Registered Pets'), findsOneWidget);
        expect(find.text('Bruno'), findsOneWidget);
        expect(find.text('Milo'), findsOneWidget);

        await tester.scrollUntilVisible(
          find.text('Emergency Guides'),
          200,
          scrollable: find.byType(Scrollable).first,
        );
        expect(find.text('Emergency Guides'), findsOneWidget);

        await tester.scrollUntilVisible(
          find.text('Safety Updates'),
          200,
          scrollable: find.byType(Scrollable).first,
        );
        expect(find.text('Safety Updates'), findsOneWidget);

        await tester.scrollUntilVisible(
          find.byKey(const Key('dashboard_sign_out_button')),
          -200,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.tap(find.byKey(const Key('dashboard_sign_out_button')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('confirm_logout_button')));
        await tester.pumpAndSettle();
        expect(signedOut, isTrue);
      },
    );

    testWidgets('adds a new pet from the Pets tab and persists it',
        (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: DashboardScreen(
            user: testUser,
            onSignOut: () {},
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Pets'));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('add_pet_button')));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const Key('reg_pet_name_field')),
        'Luna',
      );
      await tester.enterText(
        find.byKey(const Key('reg_pet_breed_field')),
        'Beagle',
      );
      await tester.enterText(
        find.byKey(const Key('reg_pet_age_field')),
        '3 yrs',
      );
      await tester.enterText(
        find.byKey(const Key('reg_pet_weight_field')),
        '10.2',
      );
      await tester.ensureVisible(
        find.byKey(const Key('save_pet_profile_button')),
      );
      await tester.tap(find.byKey(const Key('save_pet_profile_button')));
      await tester.pumpAndSettle();

      expect(find.text('Luna'), findsOneWidget);
      expect(find.text('Beagle • 3 yrs • 10.2 kg'), findsOneWidget);
    });
  });
}
