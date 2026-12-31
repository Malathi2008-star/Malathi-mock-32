import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:rainwater_calculator/models/pet_content.dart';
import 'package:rainwater_calculator/screens/pet_registration_screen.dart';
import 'package:rainwater_calculator/services/pet_service.dart';
import 'package:rainwater_calculator/theme/app_theme.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('PetProfile & PetService update', () {
    test('serializes gender, color, microchip ID, and notes', () {
      const pet = PetProfile(
        id: 'pet_1',
        name: 'Coco',
        species: PetSpecies.cat,
        breed: 'Persian',
        ageLabel: '3 yrs',
        weightKg: 4.5,
        isVaccinated: true,
        gender: PetGender.female,
        color: 'Cream',
        microchipId: 'MC-100200',
        notes: 'Indoor cat, prefers wet food.',
      );

      final roundTrip = PetProfile.fromJson(pet.toJson());
      expect(roundTrip.gender, PetGender.female);
      expect(roundTrip.color, 'Cream');
      expect(roundTrip.microchipId, 'MC-100200');
      expect(roundTrip.notes, 'Indoor cat, prefers wet food.');
    });

    test('updates an existing pet profile in SharedPreferences', () async {
      final service = PetService();
      const email = 'maya@petready.app';
      final initial = await service.loadPets(email);
      final bruno = initial.firstWhere((pet) => pet.id == 'starter_bruno');

      final updatedBruno = PetProfile(
        id: bruno.id,
        name: 'Bruno Sr.',
        species: bruno.species,
        breed: bruno.breed,
        ageLabel: '3 yrs',
        weightKg: 28.0,
        isVaccinated: true,
        gender: PetGender.male,
        color: 'Golden',
        microchipId: 'MC-556677',
      );

      await service.updatePet(email: email, pet: updatedBruno);
      final reloaded = await service.loadPets(email);
      final saved = reloaded.firstWhere((pet) => pet.id == 'starter_bruno');
      expect(saved.name, 'Bruno Sr.');
      expect(saved.weightKg, 28.0);
      expect(saved.microchipId, 'MC-556677');
    });
  });

  group('PetRegistrationScreen', () {
    testWidgets('validates required basic details and positive weight',
        (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: const PetRegistrationScreen(),
        ),
      );

      await tester.ensureVisible(
        find.byKey(const Key('save_pet_profile_button')),
      );
      await tester.tap(find.byKey(const Key('save_pet_profile_button')));
      await tester.pumpAndSettle();

      expect(find.text("Please enter your pet's name."), findsOneWidget);
      expect(find.text('Please enter the breed.'), findsOneWidget);
      expect(find.text('Please enter age.'), findsOneWidget);
      expect(find.text('Please enter weight in kg.'), findsOneWidget);

      await tester.enterText(
        find.byKey(const Key('reg_pet_weight_field')),
        '-2',
      );
      await tester.ensureVisible(
        find.byKey(const Key('save_pet_profile_button')),
      );
      await tester.tap(find.byKey(const Key('save_pet_profile_button')));
      await tester.pumpAndSettle();

      expect(find.text('Enter a valid weight (0.1-200 kg).'), findsOneWidget);
    });

    testWidgets('saves a new pet with all basic details', (tester) async {
      PetProfile? savedPet;

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: PetRegistrationScreen(
            onSaved: (pet) => savedPet = pet,
          ),
        ),
      );

      await tester.enterText(
        find.byKey(const Key('reg_pet_name_field')),
        'Luna',
      );
      await tester.ensureVisible(find.byKey(const Key('species_chip_cat')));
      await tester.tap(find.byKey(const Key('species_chip_cat')));
      await tester.enterText(
        find.byKey(const Key('reg_pet_breed_field')),
        'Siamese',
      );
      await tester.ensureVisible(find.byKey(const Key('gender_chip_female')));
      await tester.tap(find.byKey(const Key('gender_chip_female')));
      await tester.enterText(
        find.byKey(const Key('reg_pet_age_field')),
        '18 mos',
      );
      await tester.enterText(
        find.byKey(const Key('reg_pet_weight_field')),
        '3.8',
      );
      await tester.enterText(
        find.byKey(const Key('reg_pet_color_field')),
        'Seal Point',
      );
      await tester.enterText(
        find.byKey(const Key('reg_pet_microchip_field')),
        'MC-778899',
      );
      await tester.enterText(
        find.byKey(const Key('reg_pet_notes_field')),
        'Loves sunny windows.',
      );

      await tester.ensureVisible(
        find.byKey(const Key('save_pet_profile_button')),
      );
      await tester.tap(find.byKey(const Key('save_pet_profile_button')));
      await tester.pumpAndSettle();

      expect(savedPet, isNotNull);
      expect(savedPet!.name, 'Luna');
      expect(savedPet!.species, PetSpecies.cat);
      expect(savedPet!.gender, PetGender.female);
      expect(savedPet!.weightKg, 3.8);
      expect(savedPet!.color, 'Seal Point');
      expect(savedPet!.microchipId, 'MC-778899');
      expect(savedPet!.notes, 'Loves sunny windows.');
    });
  });
}
