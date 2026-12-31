import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:rainwater_calculator/models/medical_record.dart';
import 'package:rainwater_calculator/models/pet_content.dart';
import 'package:rainwater_calculator/screens/medical_records_screen.dart';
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

  group('MedicalRecord & PetService', () {
    test('serializes, adds, updates, migrates, and removes records', () async {
      final service = PetService();
      const record = MedicalRecord(
        id: 'med_rabies',
        petId: 'starter_bruno',
        title: 'Rabies Booster',
        type: MedicalRecordType.vaccination,
        date: '2026-12-01',
        nextDueDate: '2027-12-01',
        vetName: 'Dr. Kavya Nair',
        clinicName: 'City Paws Vet',
        notes: 'Tolerated well.',
      );

      final roundTrip = MedicalRecord.fromJson(record.toJson());
      expect(roundTrip.title, 'Rabies Booster');
      expect(roundTrip.type, MedicalRecordType.vaccination);
      expect(roundTrip.hasDueDate, isTrue);

      await service.addMedicalRecord(email: 'old@petready.app', record: record);

      final updated = record.copyWith(notes: 'Annual booster verified.');
      await service.updateMedicalRecord(
        email: 'old@petready.app',
        record: updated,
      );

      await service.migrateUserEmail(
        oldEmail: 'old@petready.app',
        newEmail: 'new@petready.app',
      );

      final migrated = await service.loadMedicalRecords('new@petready.app');
      expect(migrated.length, 1);
      expect(migrated.first.notes, 'Annual booster verified.');
      expect(await service.loadMedicalRecords('old@petready.app'), isEmpty);

      await service.removeMedicalRecord(
        email: 'new@petready.app',
        recordId: 'med_rabies',
      );
      expect(await service.loadMedicalRecords('new@petready.app'), isEmpty);
    });
  });

  group('MedicalRecordsScreen', () {
    testWidgets('adds a medical record and filters by pet and type',
        (tester) async {
      final service = PetService();
      const email = 'maya@petready.app';

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: MedicalRecordsScreen(
            pets: samplePets,
            initialRecords: const <MedicalRecord>[],
            ownerName: 'Maya Krishnan',
            onAddRecord: (record) =>
                service.addMedicalRecord(email: email, record: record),
            onUpdateRecord: (record) =>
                service.updateMedicalRecord(email: email, record: record),
            onRemoveRecord: (id) =>
                service.removeMedicalRecord(email: email, recordId: id),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('No medical records yet'), findsOneWidget);

      await tester.tap(find.byKey(const Key('add_medical_record_button')));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('medical_form_pet_starter_milo')));
      await tester.ensureVisible(
        find.byKey(const Key('medical_form_type_medication')),
      );
      await tester.tap(
        find.byKey(const Key('medical_form_type_medication')),
      );
      await tester.enterText(
        find.byKey(const Key('medical_title_field')),
        'Flea Preventive',
      );
      await tester.enterText(
        find.byKey(const Key('medical_dosage_field')),
        '1 spot-on monthly',
      );
      await tester.ensureVisible(
        find.byKey(const Key('save_medical_record_button')),
      );
      await tester.tap(find.byKey(const Key('save_medical_record_button')));
      await tester.pumpAndSettle();

      expect(find.text('Flea Preventive'), findsOneWidget);
      expect(find.text('1 record stored locally'), findsOneWidget);

      await tester.ensureVisible(
        find.byKey(const Key('medical_pet_filter_starter_bruno')),
      );
      await tester.tap(
        find.byKey(const Key('medical_pet_filter_starter_bruno')),
      );
      await tester.pumpAndSettle();
      expect(find.text('Flea Preventive'), findsNothing);

      await tester.tap(find.byKey(const Key('medical_pet_filter_all')));
      await tester.pumpAndSettle();
      expect(find.text('Flea Preventive'), findsOneWidget);
    });

    testWidgets('edits and deletes an existing medical record', (tester) async {
      final service = PetService();
      const email = 'maya@petready.app';
      const existing = MedicalRecord(
        id: 'med_checkup',
        petId: 'starter_bruno',
        title: 'Annual Checkup',
        type: MedicalRecordType.checkup,
        date: '2026-11-10',
      );
      await service.addMedicalRecord(email: email, record: existing);

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: MedicalRecordsScreen(
            pets: samplePets,
            initialRecords: const <MedicalRecord>[existing],
            onAddRecord: (record) =>
                service.addMedicalRecord(email: email, record: record),
            onUpdateRecord: (record) =>
                service.updateMedicalRecord(email: email, record: record),
            onRemoveRecord: (id) =>
                service.removeMedicalRecord(email: email, recordId: id),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('medical_card_med_checkup')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('edit_medical_record_button')));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const Key('medical_title_field')),
        'Annual Wellness Check',
      );
      await tester.ensureVisible(
        find.byKey(const Key('save_medical_record_button')),
      );
      await tester.tap(find.byKey(const Key('save_medical_record_button')));
      await tester.pumpAndSettle();

      expect(find.text('Annual Wellness Check'), findsOneWidget);

      await tester.tap(find.byKey(const Key('medical_card_med_checkup')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('delete_medical_record_button')));
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const Key('confirm_delete_medical_record_button')),
      );
      await tester.pumpAndSettle();

      expect(find.text('Annual Wellness Check'), findsNothing);
      expect(await service.loadMedicalRecords(email), isEmpty);
    });
  });
}
