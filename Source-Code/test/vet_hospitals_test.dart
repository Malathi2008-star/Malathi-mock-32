import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:rainwater_calculator/models/vet_hospital.dart';
import 'package:rainwater_calculator/screens/vet_hospitals_screen.dart';
import 'package:rainwater_calculator/services/pet_service.dart';
import 'package:rainwater_calculator/theme/app_theme.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('VetHospital & PetService', () {
    test('serializes, persists, prefers, and migrates custom clinics',
        () async {
      final service = PetService();
      const clinic = VetHospital(
        id: 'vet_apex',
        name: 'Apex Animal Care',
        address: '12 Main Rd',
        phone: '+91 98765 43210',
        hours: 'Open 24 hours',
        isOpen24Hours: true,
        services: ['Emergency ICU', 'Surgery'],
        isCustom: true,
      );

      final roundTrip = VetHospital.fromJson(clinic.toJson());
      expect(roundTrip.name, 'Apex Animal Care');
      expect(roundTrip.services, ['Emergency ICU', 'Surgery']);
      expect(roundTrip.isOpen24Hours, isTrue);

      await service.addCustomVetHospital(
        email: 'old@petready.app',
        hospital: clinic,
      );
      await service.setPreferredVetId(
        email: 'old@petready.app',
        hospitalId: 'vet_apex',
      );

      await service.migrateUserEmail(
        oldEmail: 'old@petready.app',
        newEmail: 'new@petready.app',
      );

      final migrated = await service.loadCustomVetHospitals('new@petready.app');
      expect(migrated.length, 1);
      expect(migrated.first.name, 'Apex Animal Care');
      expect(
        await service.loadPreferredVetId('new@petready.app'),
        'vet_apex',
      );

      await service.removeCustomVetHospital(
        email: 'new@petready.app',
        hospitalId: 'vet_apex',
      );
      expect(await service.loadCustomVetHospitals('new@petready.app'), isEmpty);
      expect(await service.loadPreferredVetId('new@petready.app'), isNull);
    });
  });

  group('VetHospitalsScreen', () {
    testWidgets('filters 24/7 hospitals and searches by service', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: const VetHospitalsScreen(),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('vet_filter_24h')));
      await tester.pumpAndSettle();

      expect(
        find.text('City Paws 24/7 Emergency Hospital (Sample)'),
        findsOneWidget,
      );
      expect(
        find.text('Feather & Whiskers Small-Pet Clinic (Sample)'),
        findsNothing,
      );

      await tester.tap(find.byKey(const Key('vet_filter_24h')));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const Key('vet_search_field')),
        'rabbits',
      );
      await tester.pumpAndSettle();

      expect(
        find.text('Feather & Whiskers Small-Pet Clinic (Sample)'),
        findsOneWidget,
      );
    });

    testWidgets('adds a custom veterinary clinic and marks it primary',
        (tester) async {
      final service = PetService();
      const email = 'maya@petready.app';

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: VetHospitalsScreen(
            onAddHospital: (hospital) => service.addCustomVetHospital(
              email: email,
              hospital: hospital,
            ),
            onSetPreferred: (id) => service.setPreferredVetId(
              email: email,
              hospitalId: id,
            ),
          ),
        ),
      );

      await tester.tap(find.byKey(const Key('add_vet_hospital_button')));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const Key('vet_name_field')),
        'Sunrise Pet Clinic',
      );
      await tester.enterText(
        find.byKey(const Key('vet_address_field')),
        '55 Park Street',
      );
      await tester.enterText(
        find.byKey(const Key('vet_phone_field')),
        '+91 98765 00099',
      );
      await tester.ensureVisible(
        find.byKey(const Key('save_vet_hospital_button')),
      );
      await tester.tap(find.byKey(const Key('save_vet_hospital_button')));
      await tester.pumpAndSettle();

      expect(find.text('Sunrise Pet Clinic'), findsOneWidget);

      final saved = await service.loadCustomVetHospitals(email);
      expect(saved.length, 1);

      await tester.tap(find.byKey(Key('prefer_vet_${saved.first.id}')));
      await tester.pumpAndSettle();

      expect(await service.loadPreferredVetId(email), saved.first.id);
    });
  });
}
