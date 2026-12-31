import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:rainwater_calculator/models/emergency_shelter.dart';
import 'package:rainwater_calculator/models/pet_content.dart';
import 'package:rainwater_calculator/screens/emergency_shelters_screen.dart';
import 'package:rainwater_calculator/services/pet_service.dart';
import 'package:rainwater_calculator/theme/app_theme.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('EmergencyShelter & PetService', () {
    test('serializes, persists, prefers, and migrates custom shelters',
        () async {
      final service = PetService();
      const shelter = EmergencyShelter(
        id: 'shelter_oakwood',
        name: 'Oakwood Pet Refuge',
        address: '24 Hilltop Rd',
        phone: '+91 98765 43210',
        capacity: '20 pets',
        isOpen24Hours: true,
        acceptedSpecies: [PetSpecies.dog, PetSpecies.cat],
        amenities: ['A/C Rooms', 'Fresh Water'],
        isCustom: true,
      );

      final roundTrip = EmergencyShelter.fromJson(shelter.toJson());
      expect(roundTrip.name, 'Oakwood Pet Refuge');
      expect(roundTrip.acceptedSpecies, [PetSpecies.dog, PetSpecies.cat]);
      expect(roundTrip.amenities, ['A/C Rooms', 'Fresh Water']);

      await service.addCustomShelter(
        email: 'old@petready.app',
        shelter: shelter,
      );
      await service.setPreferredShelterId(
        email: 'old@petready.app',
        shelterId: 'shelter_oakwood',
      );

      await service.migrateUserEmail(
        oldEmail: 'old@petready.app',
        newEmail: 'new@petready.app',
      );

      final migrated = await service.loadCustomShelters('new@petready.app');
      expect(migrated.length, 1);
      expect(migrated.first.name, 'Oakwood Pet Refuge');
      expect(
        await service.loadPreferredShelterId('new@petready.app'),
        'shelter_oakwood',
      );

      await service.removeCustomShelter(
        email: 'new@petready.app',
        shelterId: 'shelter_oakwood',
      );
      expect(await service.loadCustomShelters('new@petready.app'), isEmpty);
      expect(await service.loadPreferredShelterId('new@petready.app'), isNull);
    });
  });

  group('EmergencySheltersScreen', () {
    testWidgets('filters shelters by species and 24/7 intake', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: const EmergencySheltersScreen(),
        ),
      );
      await tester.pumpAndSettle();

      await tester.ensureVisible(
        find.byKey(const Key('shelter_species_bird')),
      );
      await tester.tap(find.byKey(const Key('shelter_species_bird')));
      await tester.pumpAndSettle();

      expect(
        find.text('Calm Haven Small-Pet & Avian Boarding (Sample)'),
        findsOneWidget,
      );
      expect(
        find.text('SafePaws Community Relief Hub (Sample)'),
        findsNothing,
      );

      await tester.tap(find.byKey(const Key('shelter_filter_24h')));
      await tester.pumpAndSettle();

      expect(
        find.text('Westside Disaster Relief Grounds (Sample)'),
        findsOneWidget,
      );
      expect(
        find.text('Calm Haven Small-Pet & Avian Boarding (Sample)'),
        findsNothing,
      );
    });

    testWidgets('adds a custom shelter and pins it as primary', (tester) async {
      final service = PetService();
      const email = 'maya@petready.app';

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: EmergencySheltersScreen(
            onAddShelter: (shelter) => service.addCustomShelter(
              email: email,
              shelter: shelter,
            ),
            onSetPreferred: (id) => service.setPreferredShelterId(
              email: email,
              shelterId: id,
            ),
          ),
        ),
      );

      await tester.tap(find.byKey(const Key('add_shelter_button')));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const Key('shelter_name_field')),
        'Highland Pet Haven',
      );
      await tester.enterText(
        find.byKey(const Key('shelter_address_field')),
        '9 Ridge Road',
      );
      await tester.enterText(
        find.byKey(const Key('shelter_phone_field')),
        '+91 98765 12345',
      );
      await tester.ensureVisible(find.byKey(const Key('save_shelter_button')));
      await tester.tap(find.byKey(const Key('save_shelter_button')));
      await tester.pumpAndSettle();

      expect(find.text('Highland Pet Haven'), findsOneWidget);

      final saved = await service.loadCustomShelters(email);
      expect(saved.length, 1);

      await tester.tap(find.byKey(Key('prefer_shelter_${saved.first.id}')));
      await tester.pumpAndSettle();

      expect(await service.loadPreferredShelterId(email), saved.first.id);
    });
  });
}
