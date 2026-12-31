import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:rainwater_calculator/models/disaster_alert.dart';
import 'package:rainwater_calculator/screens/disaster_alerts_screen.dart';
import 'package:rainwater_calculator/services/pet_service.dart';
import 'package:rainwater_calculator/theme/app_theme.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('DisasterAlertDefaults & PetService', () {
    test('provides sample warnings, watches, and advisories', () {
      final levels =
          DisasterAlertDefaults.sampleAlerts.map((a) => a.level).toSet();
      expect(
        levels,
        containsAll([AlertLevel.warning, AlertLevel.watch, AlertLevel.advisory]),
      );
      expect(DisasterAlertDefaults.sampleAlerts.length, greaterThanOrEqualTo(5));
    });

    test('persists and migrates acknowledged alert IDs', () async {
      final service = PetService();
      expect(await service.loadAcknowledgedAlertIds('old@petready.app'), isEmpty);

      final toggled = await service.toggleAlertAcknowledged(
        email: 'old@petready.app',
        alertId: 'alert_flood_warning',
      );
      expect(toggled, contains('alert_flood_warning'));

      await service.migrateUserEmail(
        oldEmail: 'old@petready.app',
        newEmail: 'new@petready.app',
      );
      expect(
        await service.loadAcknowledgedAlertIds('new@petready.app'),
        contains('alert_flood_warning'),
      );
      expect(await service.loadAcknowledgedAlertIds('old@petready.app'), isEmpty);
    });
  });

  group('DisasterAlertsScreen', () {
    testWidgets('filters by alert level, marks reviewed, and opens linked guide',
        (tester) async {
      final service = PetService();
      const email = 'maya@petready.app';
      String? openedGuide;

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: DisasterAlertsScreen(
            initialAcknowledgedIds: const <String>{},
            onToggleAcknowledge: (id) =>
                service.toggleAlertAcknowledged(email: email, alertId: id),
            onOpenLinkedGuide: (key) => openedGuide = key,
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('alert_level_warning')));
      await tester.pumpAndSettle();

      expect(
        find.text('Heavy Rainfall & Flash Flood Warning (Sample)'),
        findsOneWidget,
      );
      expect(
        find.text('Strong Wind & Thunderstorm Watch (Sample)'),
        findsNothing,
      );

      await tester.tap(find.byKey(const Key('ack_alert_alert_flood_warning')));
      await tester.pumpAndSettle();
      expect(find.text('Reviewed'), findsOneWidget);

      await tester.tap(find.byKey(const Key('alert_card_alert_flood_warning')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('alert_open_guide_button')));
      await tester.pumpAndSettle();

      expect(openedGuide, 'screen_flood');
    });
  });
}
