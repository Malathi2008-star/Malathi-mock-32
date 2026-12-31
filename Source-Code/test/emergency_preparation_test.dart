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

  group('Emergency preparation content & PetService', () {
    test('includes preparation guides across multiple categories', () {
      final categories = PetReadyContent.emergencyGuides
          .map((guide) => guide.category)
          .toSet();

      expect(categories, contains(GuideCategory.firstAid));
      expect(categories, contains(GuideCategory.disasterPrep));
      expect(categories, contains(GuideCategory.emergencyKit));
      expect(categories, contains(GuideCategory.evacuation));
      expect(PetReadyContent.readinessChecklist.length, greaterThanOrEqualTo(8));
    });

    test('persists and migrates completed prep checklist IDs', () async {
      final service = PetService();
      expect(await service.loadCompletedPrepIds('old@petready.app'), isEmpty);

      final afterAdd = await service.togglePrepItem(
        email: 'old@petready.app',
        itemId: 'prep_item_food_water',
      );
      expect(afterAdd, contains('prep_item_food_water'));

      await service.migrateUserEmail(
        oldEmail: 'old@petready.app',
        newEmail: 'new@petready.app',
      );

      final migrated = await service.loadCompletedPrepIds('new@petready.app');
      expect(migrated, contains('prep_item_food_water'));
      expect(await service.loadCompletedPrepIds('old@petready.app'), isEmpty);

      final afterToggleOff = await service.togglePrepItem(
        email: 'new@petready.app',
        itemId: 'prep_item_food_water',
      );
      expect(afterToggleOff, isEmpty);
    });
  });

  group('DashboardScreen Emergency preparation tab', () {
    Future<void> pumpEmergencyTab(WidgetTester tester) async {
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
      await tester.tap(find.text('Emergency'));
      await tester.pumpAndSettle();
    }

    testWidgets('filters preparation guides by category and search query',
        (tester) async {
      await pumpEmergencyTab(tester);

      await tester.ensureVisible(
        find.byKey(const Key('guide_filter_emergencyKit')),
      );
      await tester.tap(find.byKey(const Key('guide_filter_emergencyKit')));
      await tester.pumpAndSettle();

      expect(find.text('Pet Emergency Go-Bag Kit'), findsOneWidget);
      expect(find.text('Heatstroke'), findsNothing);

      await tester.tap(find.byKey(const Key('guide_card_prep_gobag')));
      await tester.pumpAndSettle();

      expect(find.text('Preparation items to pack'), findsOneWidget);
      expect(find.text('7-day food & bottled water supply'), findsOneWidget);

      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.byKey(const Key('guide_filter_all')));
      await tester.tap(find.byKey(const Key('guide_filter_all')));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const Key('guide_search_field')),
        'cyclone',
      );
      await tester.pumpAndSettle();

      expect(find.text('Storm, Flood & Cyclone Prep'), findsOneWidget);
    });

    testWidgets('opens checklist and updates household readiness progress',
        (tester) async {
      await pumpEmergencyTab(tester);

      expect(find.byKey(const Key('prep_readiness_ratio')), findsOneWidget);
      expect(find.text('0/8'), findsOneWidget);

      await tester.tap(find.byKey(const Key('open_prep_checklist_button')));
      await tester.pumpAndSettle();

      expect(find.text('0 of 8 prep items ready'), findsOneWidget);

      await tester.tap(
        find.byKey(const Key('prep_checkbox_prep_item_food_water')),
      );
      await tester.pumpAndSettle();

      expect(find.text('1 of 8 prep items ready'), findsOneWidget);

      await tester.pageBack();
      await tester.pumpAndSettle();

      expect(find.text('1/8'), findsOneWidget);
    });
  });
}
