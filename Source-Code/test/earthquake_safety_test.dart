import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:rainwater_calculator/models/earthquake_safety_content.dart';
import 'package:rainwater_calculator/screens/earthquake_safety_screen.dart';
import 'package:rainwater_calculator/theme/app_theme.dart';

void main() {
  group('EarthquakeSafetyContent', () {
    test('provides Before, During, and After guides plus room checks', () {
      final phases = EarthquakeSafetyContent.phaseGuides
          .map((guide) => guide.phase)
          .toSet();

      expect(
        phases,
        {
          EarthquakePhase.before,
          EarthquakePhase.during,
          EarthquakePhase.after,
        },
      );
      expect(EarthquakeSafetyContent.roomChecks.length, 4);
      expect(EarthquakeSafetyContent.emergencyWarningSigns, isNotEmpty);
    });
  });

  group('EarthquakeSafetyScreen', () {
    testWidgets('switches across Before, During, and After quake guidance',
        (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: const EarthquakeSafetyScreen(),
        ),
      );

      expect(
        find.text('Anchor hazards & pick a safe spot'),
        findsOneWidget,
      );

      await tester.tap(find.byKey(const Key('earthquake_phase_during')));
      await tester.pumpAndSettle();
      expect(find.text('Drop, Cover & Hold On first'), findsOneWidget);

      await tester.tap(find.byKey(const Key('earthquake_phase_after')));
      await tester.pumpAndSettle();
      expect(
        find.text('Watch for aftershocks & broken debris'),
        findsOneWidget,
      );
    });

    testWidgets('triggers quick-action callbacks for checklist and planner',
        (tester) async {
      var openedChecklist = false;
      var openedPlanner = false;

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: EarthquakeSafetyScreen(
            onOpenChecklist: () => openedChecklist = true,
            onOpenEvacuationPlanner: () => openedPlanner = true,
          ),
        ),
      );

      await tester.scrollUntilVisible(
        find.byKey(const Key('earthquake_open_checklist_button')),
        250,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(
        find.byKey(const Key('earthquake_open_checklist_button')),
      );
      await tester.tap(
        find.byKey(const Key('earthquake_open_planner_button')),
      );
      await tester.pump();

      expect(openedChecklist, isTrue);
      expect(openedPlanner, isTrue);
    });
  });
}
