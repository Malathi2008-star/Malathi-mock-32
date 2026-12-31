import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:rainwater_calculator/models/pet_content.dart';
import 'package:rainwater_calculator/screens/emergency_prep_checklist_screen.dart';
import 'package:rainwater_calculator/services/pet_service.dart';
import 'package:rainwater_calculator/theme/app_theme.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('PetService custom checklist items', () {
    test('serializes custom item and migrates across email change', () async {
      final service = PetService();
      const item = PrepChecklistItem(
        id: 'custom_boots',
        title: 'Protective paw boots',
        detail: 'For hot pavement and debris.',
        category: GuideCategory.emergencyKit,
        isCustom: true,
      );

      final roundTrip = PrepChecklistItem.fromJson(item.toJson());
      expect(roundTrip.isCustom, isTrue);
      expect(roundTrip.category, GuideCategory.emergencyKit);

      await service.addCustomPrepItem(email: 'old@petready.app', item: item);
      await service.togglePrepItem(
        email: 'old@petready.app',
        itemId: 'custom_boots',
      );

      await service.migrateUserEmail(
        oldEmail: 'old@petready.app',
        newEmail: 'new@petready.app',
      );

      final migratedItems =
          await service.loadCustomPrepItems('new@petready.app');
      expect(migratedItems.length, 1);
      expect(migratedItems.first.title, 'Protective paw boots');

      await service.removeCustomPrepItem(
        email: 'new@petready.app',
        itemId: 'custom_boots',
      );
      expect(await service.loadCustomPrepItems('new@petready.app'), isEmpty);
      expect(await service.loadCompletedPrepIds('new@petready.app'), isEmpty);
    });

    test('sets and resets completed IDs in bulk', () async {
      final service = PetService();
      final all = await service.setCompletedPrepIds(
        email: 'maya@petready.app',
        itemIds: {'prep_item_food_water', 'prep_item_carrier'},
      );
      expect(all.length, 2);

      final cleared = await service.setCompletedPrepIds(
        email: 'maya@petready.app',
        itemIds: <String>{},
      );
      expect(cleared, isEmpty);
    });
  });

  group('EmergencyPrepChecklistScreen interactivity', () {
    Future<void> pumpChecklist(WidgetTester tester, PetService service) async {
      const email = 'maya@petready.app';
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: EmergencyPrepChecklistScreen(
            initialCompletedIds: const <String>{},
            onToggleItem: (id) =>
                service.togglePrepItem(email: email, itemId: id),
            onAddCustomItem: (item) =>
                service.addCustomPrepItem(email: email, item: item),
            onRemoveCustomItem: (id) =>
                service.removeCustomPrepItem(email: email, itemId: id),
            onSetAllCompleted: (ids) =>
                service.setCompletedPrepIds(email: email, itemIds: ids),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('adds a custom item and removes it with delete button',
        (tester) async {
      final service = PetService();
      await pumpChecklist(tester, service);

      await tester.tap(find.byKey(const Key('add_prep_item_button')));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const Key('custom_prep_title_field')),
        'Spare paw boots',
      );
      await tester.enterText(
        find.byKey(const Key('custom_prep_detail_field')),
        'Protects paws during evacuation.',
      );
      await tester.ensureVisible(
        find.byKey(const Key('save_custom_prep_button')),
      );
      await tester.tap(find.byKey(const Key('save_custom_prep_button')));
      await tester.pumpAndSettle();

      expect(find.text('Spare paw boots'), findsOneWidget);
      expect(find.text('0 of 9 prep items ready'), findsOneWidget);

      final savedItems = await service.loadCustomPrepItems('maya@petready.app');
      expect(savedItems.length, 1);

      await tester.tap(
        find.byKey(Key('delete_custom_prep_${savedItems.first.id}')),
      );
      await tester.pumpAndSettle();

      expect(find.text('Spare paw boots'), findsNothing);
      expect(find.text('0 of 8 prep items ready'), findsOneWidget);
    });

    testWidgets('supports status filters, mark all ready, and reset',
        (tester) async {
      final service = PetService();
      await pumpChecklist(tester, service);

      await tester.tap(find.byKey(const Key('checklist_menu_button')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Mark all ready'));
      await tester.pumpAndSettle();

      expect(find.text('8 of 8 prep items ready'), findsOneWidget);
      expect(find.text('100%'), findsOneWidget);

      await tester.tap(find.byKey(const Key('checklist_status_remaining')));
      await tester.pumpAndSettle();
      expect(find.text('Everything is ready!'), findsOneWidget);

      await tester.tap(find.byKey(const Key('checklist_menu_button')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Reset checklist'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('confirm_reset_checklist_button')));
      await tester.pumpAndSettle();

      expect(find.text('0 of 8 prep items ready'), findsOneWidget);
      expect(find.text('0%'), findsOneWidget);
    });
  });
}
