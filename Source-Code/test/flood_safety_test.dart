import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:rainwater_calculator/models/flood_safety_content.dart';
import 'package:rainwater_calculator/screens/flood_safety_screen.dart';
import 'package:rainwater_calculator/theme/app_theme.dart';

void main() {
  group('FloodSafetyContent', () {
    test('provides Before, During, and After guides plus warning signs', () {
      final phases = FloodSafetyContent.phaseGuides
          .map((guide) => guide.phase)
          .toSet();

      expect(phases, {FloodPhase.before, FloodPhase.during, FloodPhase.after});
      expect(FloodSafetyContent.speciesGuidance.length, 3);
      expect(FloodSafetyContent.emergencyWarningSigns, isNotEmpty);
    });
  });

  group('FloodSafetyScreen', () {
    testWidgets('switches across Before, During, and After flood instructions',
        (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: const FloodSafetyScreen(),
        ),
      );

      expect(find.text('Prepare before water rises'), findsOneWidget);

      await tester.tap(find.byKey(const Key('flood_phase_during')));
      await tester.pumpAndSettle();
      expect(find.text('Stay dry, elevated & calm'), findsOneWidget);

      await tester.tap(find.byKey(const Key('flood_phase_after')));
      await tester.pumpAndSettle();
      expect(find.text('Inspect, rinse & monitor health'), findsOneWidget);
    });

    testWidgets('triggers quick-action callbacks for checklist and planner',
        (tester) async {
      var openedChecklist = false;
      var openedPlanner = false;

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: FloodSafetyScreen(
            onOpenChecklist: () => openedChecklist = true,
            onOpenEvacuationPlanner: () => openedPlanner = true,
          ),
        ),
      );

      await tester.scrollUntilVisible(
        find.byKey(const Key('flood_open_checklist_button')),
        250,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.byKey(const Key('flood_open_checklist_button')));
      await tester.tap(find.byKey(const Key('flood_open_planner_button')));
      await tester.pump();

      expect(openedChecklist, isTrue);
      expect(openedPlanner, isTrue);
    });
  });
}
