import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:rainwater_calculator/models/emergency_contact.dart';
import 'package:rainwater_calculator/screens/emergency_contacts_screen.dart';
import 'package:rainwater_calculator/services/pet_service.dart';
import 'package:rainwater_calculator/theme/app_theme.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('EmergencyContact & PetService', () {
    test('serializes, persists, pins primary, and migrates custom contacts',
        () async {
      final service = PetService();
      const contact = EmergencyContact(
        id: 'contact_dr_kavya',
        name: 'Dr. Kavya Nair',
        role: 'Primary Veterinarian',
        phone: '+91 98765 43210',
        altPhone: '+91 98765 11111',
        availability: '24/7',
        category: ContactCategory.vet,
        notes: 'Emergency clinic line',
        isCustom: true,
      );

      final roundTrip = EmergencyContact.fromJson(contact.toJson());
      expect(roundTrip.name, 'Dr. Kavya Nair');
      expect(roundTrip.category, ContactCategory.vet);
      expect(roundTrip.altPhone, '+91 98765 11111');

      await service.addCustomContact(
        email: 'old@petready.app',
        contact: contact,
      );
      await service.setPrimaryContactId(
        email: 'old@petready.app',
        contactId: 'contact_dr_kavya',
      );

      await service.migrateUserEmail(
        oldEmail: 'old@petready.app',
        newEmail: 'new@petready.app',
      );

      final migrated = await service.loadCustomContacts('new@petready.app');
      expect(migrated.length, 1);
      expect(migrated.first.name, 'Dr. Kavya Nair');
      expect(
        await service.loadPrimaryContactId('new@petready.app'),
        'contact_dr_kavya',
      );

      await service.removeCustomContact(
        email: 'new@petready.app',
        contactId: 'contact_dr_kavya',
      );
      expect(await service.loadCustomContacts('new@petready.app'), isEmpty);
      expect(await service.loadPrimaryContactId('new@petready.app'), isNull);
    });
  });

  group('EmergencyContactsScreen', () {
    testWidgets('filters by category and searches contacts', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: const EmergencyContactsScreen(),
        ),
      );
      await tester.pumpAndSettle();

      await tester.ensureVisible(
        find.byKey(const Key('contact_category_poisonControl')),
      );
      await tester.tap(find.byKey(const Key('contact_category_poisonControl')));
      await tester.pumpAndSettle();

      expect(
        find.text('Pet Poison Guidance Line (Sample)'),
        findsOneWidget,
      );
      expect(
        find.text('Local Disaster Control Room (Sample)'),
        findsNothing,
      );

      await tester.ensureVisible(find.byKey(const Key('contact_category_all')));
      await tester.tap(find.byKey(const Key('contact_category_all')));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const Key('contact_search_field')),
        '1077',
      );
      await tester.pumpAndSettle();

      expect(
        find.text('Local Disaster Control Room (Sample)'),
        findsOneWidget,
      );
    });

    testWidgets('adds a contact, pins it primary, and opens share card',
        (tester) async {
      final service = PetService();
      const email = 'maya@petready.app';

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: EmergencyContactsScreen(
            ownerName: 'Maya Krishnan',
            onAddContact: (contact) => service.addCustomContact(
              email: email,
              contact: contact,
            ),
            onSetPrimary: (id) => service.setPrimaryContactId(
              email: email,
              contactId: id,
            ),
          ),
        ),
      );

      await tester.tap(find.byKey(const Key('add_contact_button')));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const Key('contact_name_field')),
        'Arun Neighbor',
      );
      await tester.enterText(
        find.byKey(const Key('contact_role_field')),
        'Spare key & pickup',
      );
      await tester.enterText(
        find.byKey(const Key('contact_phone_field')),
        '+91 98765 22222',
      );
      await tester.ensureVisible(find.byKey(const Key('save_contact_button')));
      await tester.tap(find.byKey(const Key('save_contact_button')));
      await tester.pumpAndSettle();

      expect(find.text('Arun Neighbor'), findsOneWidget);

      final saved = await service.loadCustomContacts(email);
      expect(saved.length, 1);

      await tester.tap(find.byKey(Key('primary_contact_${saved.first.id}')));
      await tester.pumpAndSettle();
      expect(await service.loadPrimaryContactId(email), saved.first.id);

      await tester.tap(find.byKey(const Key('share_contacts_button')));
      await tester.pumpAndSettle();
      expect(find.text('Emergency Contact Card'), findsOneWidget);
      expect(find.byKey(const Key('contacts_summary_text')), findsOneWidget);
    });
  });
}
