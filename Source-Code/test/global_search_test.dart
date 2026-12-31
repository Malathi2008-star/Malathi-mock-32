import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:rainwater_calculator/models/emergency_contact.dart';
import 'package:rainwater_calculator/models/emergency_shelter.dart';
import 'package:rainwater_calculator/models/medical_record.dart';
import 'package:rainwater_calculator/models/pet_content.dart';
import 'package:rainwater_calculator/models/vet_hospital.dart';
import 'package:rainwater_calculator/screens/global_search_screen.dart';
import 'package:rainwater_calculator/theme/app_theme.dart';
import 'package:rainwater_calculator/utils/global_search.dart';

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
  ];

  const sampleRecords = <MedicalRecord>[
    MedicalRecord(
      id: 'med_rabies',
      petId: 'starter_bruno',
      title: 'Rabies Booster Shot',
      type: MedicalRecordType.vaccination,
      date: '2026-12-01',
    ),
  ];

  group('GlobalSearchEngine', () {
    test('returns empty list for blank query', () {
      final results = GlobalSearchEngine.search(
        query: '   ',
        pets: samplePets,
        customVets: const <VetHospital>[],
        customShelters: const <EmergencyShelter>[],
        customContacts: const <EmergencyContact>[],
        medicalRecords: sampleRecords,
      );
      expect(results, isEmpty);
    });

    test('matches across pets, guides, safety, vets, shelters, contacts, and medical records',
        () {
      final petHit = GlobalSearchEngine.search(
        query: 'golden',
        pets: samplePets,
        customVets: const <VetHospital>[],
        customShelters: const <EmergencyShelter>[],
        customContacts: const <EmergencyContact>[],
        medicalRecords: sampleRecords,
      );
      expect(petHit.any((item) => item.category == SearchCategory.pet), isTrue);

      final floodHit = GlobalSearchEngine.search(
        query: 'flood',
        pets: samplePets,
        customVets: const <VetHospital>[],
        customShelters: const <EmergencyShelter>[],
        customContacts: const <EmergencyContact>[],
        medicalRecords: sampleRecords,
        categoryFilter: SearchCategory.guide,
      );
      expect(floodHit.any((item) => item.targetId == 'screen_flood'), isTrue);

      final medHit = GlobalSearchEngine.search(
        query: 'rabies',
        pets: samplePets,
        customVets: const <VetHospital>[],
        customShelters: const <EmergencyShelter>[],
        customContacts: const <EmergencyContact>[],
        medicalRecords: sampleRecords,
        categoryFilter: SearchCategory.medical,
      );
      expect(medHit.length, 1);
      expect(medHit.first.title, 'Rabies Booster Shot');

      final vetHit = GlobalSearchEngine.search(
        query: '24/7',
        pets: samplePets,
        customVets: const <VetHospital>[],
        customShelters: const <EmergencyShelter>[],
        customContacts: const <EmergencyContact>[],
        medicalRecords: sampleRecords,
        categoryFilter: SearchCategory.vet,
      );
      expect(vetHit, isNotEmpty);

      final contactHit = GlobalSearchEngine.search(
        query: '1077',
        pets: samplePets,
        customVets: const <VetHospital>[],
        customShelters: const <EmergencyShelter>[],
        customContacts: const <EmergencyContact>[],
        medicalRecords: sampleRecords,
        categoryFilter: SearchCategory.contact,
      );
      expect(contactHit, isNotEmpty);
    });
  });

  group('GlobalSearchScreen', () {
    testWidgets('shows quick suggestions, live results, clear, and selection',
        (tester) async {
      SearchResultItem? selected;

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: GlobalSearchScreen(
            pets: samplePets,
            customVets: const <VetHospital>[],
            customShelters: const <EmergencyShelter>[],
            customContacts: const <EmergencyContact>[],
            medicalRecords: sampleRecords,
            onSelectResult: (item) => selected = item,
          ),
        ),
      );

      expect(find.text('Quick searches'), findsOneWidget);

      await tester.tap(find.byKey(const Key('search_suggestion_rabies')));
      await tester.pumpAndSettle();

      expect(find.text('Rabies Booster Shot'), findsOneWidget);
      await tester.tap(find.byKey(const Key('search_medical_med_rabies')));
      await tester.pump();
      expect(selected?.title, 'Rabies Booster Shot');

      await tester.tap(find.byKey(const Key('global_search_clear_button')));
      await tester.pumpAndSettle();
      expect(find.text('Quick searches'), findsOneWidget);

      await tester.enterText(
        find.byKey(const Key('global_search_field')),
        'zzzz-no-match',
      );
      await tester.pumpAndSettle();
      expect(find.text('No results for "zzzz-no-match"'), findsOneWidget);
    });
  });
}
