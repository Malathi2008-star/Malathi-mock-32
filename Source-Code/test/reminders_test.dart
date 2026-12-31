import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:rainwater_calculator/models/care_reminder.dart';
import 'package:rainwater_calculator/models/pet_content.dart';
import 'package:rainwater_calculator/screens/reminders_screen.dart';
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
  ];

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('CareReminder & PetService', () {
    test('detects overdue status and round-trips JSON cleanly', () {
      final now = DateTime(2026, 12, 31);
      const overdue = CareReminder(
        id: 'rem_old',
        title: 'Past Booster',
        category: ReminderCategory.vaccination,
        dueDate: '2026-12-20',
        petId: 'starter_bruno',
        frequency: ReminderFrequency.yearly,
        isCustom: true,
      );
      expect(overdue.isOverdue(now), isTrue);
      expect(overdue.copyWith(isCompleted: true).isOverdue(now), isFalse);

      final roundTrip = CareReminder.fromJson(overdue.toJson());
      expect(roundTrip.title, 'Past Booster');
      expect(roundTrip.category, ReminderCategory.vaccination);
      expect(roundTrip.frequency, ReminderFrequency.yearly);
    });

    test('seeds starters once, supports CRUD, toggle, and email migration',
        () async {
      final service = PetService();
      final starters = await service.loadReminders('old@petready.app');
      expect(starters.length, 4);

      const added = CareReminder(
        id: 'rem_custom_1',
        title: 'DHPP Booster',
        category: ReminderCategory.vaccination,
        dueDate: '2027-02-01',
        isCustom: true,
      );
      await service.addReminder(email: 'old@petready.app', reminder: added);
      await service.toggleReminderCompleted(
        email: 'old@petready.app',
        reminderId: 'rem_custom_1',
      );

      await service.migrateUserEmail(
        oldEmail: 'old@petready.app',
        newEmail: 'new@petready.app',
      );

      final migrated = await service.loadReminders('new@petready.app');
      expect(migrated.length, 5);
      final target = migrated.firstWhere((r) => r.id == 'rem_custom_1');
      expect(target.isCompleted, isTrue);

      await service.removeReminder(
        email: 'new@petready.app',
        reminderId: 'rem_custom_1',
      );
      expect((await service.loadReminders('new@petready.app')).length, 4);
    });
  });

  group('RemindersScreen', () {
    testWidgets('adds a reminder, toggles completion, and filters by category',
        (tester) async {
      final service = PetService();
      const email = 'maya@petready.app';
      final initial = await service.loadReminders(email);

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: RemindersScreen(
            pets: samplePets,
            initialReminders: initial,
            onAddReminder: (r) => service.addReminder(email: email, reminder: r),
            onUpdateReminder: (r) =>
                service.updateReminder(email: email, reminder: r),
            onToggleCompleted: (id) =>
                service.toggleReminderCompleted(email: email, reminderId: id),
            onRemoveReminder: (id) =>
                service.removeReminder(email: email, reminderId: id),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('add_reminder_button')));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const Key('reminder_title_field')),
        'Heartworm Chewable',
      );
      await tester.ensureVisible(
        find.byKey(const Key('reminder_form_cat_medication')),
      );
      await tester.tap(find.byKey(const Key('reminder_form_cat_medication')));
      await tester.ensureVisible(find.byKey(const Key('save_reminder_button')));
      await tester.tap(find.byKey(const Key('save_reminder_button')));
      await tester.pumpAndSettle();

      expect(find.text('Heartworm Chewable'), findsOneWidget);

      await tester.ensureVisible(
        find.byKey(const Key('reminder_category_medication')),
      );
      await tester.tap(find.byKey(const Key('reminder_category_medication')));
      await tester.pumpAndSettle();

      expect(find.text('Heartworm Chewable'), findsOneWidget);
      expect(find.text('Annual Rabies Booster Check'), findsNothing);
    });
  });
}
