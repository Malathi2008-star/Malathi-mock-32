import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:rainwater_calculator/models/fire_safety_content.dart';
import 'package:rainwater_calculator/screens/fire_safety_screen.dart';
import 'package:rainwater_calculator/theme/app_theme.dart';

void main() {
  group('FireSafetyContent', () {
    test('provides Before, During, and After fire guides and prevention tips',
        () {
      final phases = FireSafetyContent.phaseGuides
          .map((guide) => guide.phase)
          .toSet();

      expect(phases, {FirePhase.before, FirePhase.during, FirePhase.after});
      expect(FireSafetyContent.preventionTips.length, 4);
      expect(FireSafetyContent.emergencyWarningSigns, isNotEmpty);
    });
  });

  group('FireSafetyScreen', () {
    testWidgets('switches across Before, During, and After fire guidance',
        (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: const FireSafetyScreen(),
        ),
      );

      expect(find.text('Plan exits & prevent home fires'), findsOneWidget);

      await tester.tap(find.byKey(const Key('fire_phase_during')));
      await tester.pumpAndSettle();
      expect(
        find.text('Stay low, act fast & alert responders'),
        findsOneWidget,
      );

      await tester.tap(find.byKey(const Key('fire_phase_after')));
      await tester.pumpAndSettle();
      expect(find.text('Check for smoke, burns & soot'), findsOneWidget);
    });

    testWidgets('triggers quick-action callbacks for checklist and planner',
        (tester) async {
      var openedChecklist = false;
      var openedPlanner = false;

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: FireSafetyScreen(
            onOpenChecklist: () => openedChecklist = true,
            onOpenEvacuationPlanner: () => openedPlanner = true,
          ),
        ),
      );

      await tester.scrollUntilVisible(
        find.byKey(const Key('fire_open_checklist_button')),
        250,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.byKey(const Key('fire_open_checklist_button')));
      await tester.tap(find.byKey(const Key('fire_open_planner_button')));
      await tester.pump();

      expect(openedChecklist, isTrue);
      expect(openedPlanner, isTrue);
    });
  });
}
