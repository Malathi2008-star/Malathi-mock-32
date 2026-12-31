import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:rainwater_calculator/models/learning_module.dart';
import 'package:rainwater_calculator/screens/learning_modules_screen.dart';
import 'package:rainwater_calculator/services/pet_service.dart';
import 'package:rainwater_calculator/theme/app_theme.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('PetSafetyLearningContent & PetService', () {
    test('provides 5 learning modules with lessons and quizzes', () {
      expect(PetSafetyLearningContent.modules.length, 5);
      for (final module in PetSafetyLearningContent.modules) {
        expect(module.lessons, isNotEmpty);
        expect(module.quiz, isNotEmpty);
      }
    });

    test('persists lesson completion, keeps best quiz score, and migrates',
        () async {
      final service = PetService();
      await service.toggleLessonCompleted(
        email: 'old@petready.app',
        lessonId: 'les_fa_1',
      );
      await service.saveModuleQuizScore(
        email: 'old@petready.app',
        moduleId: 'mod_first_aid',
        score: 2,
      );
      // Lower score must not overwrite higher best score.
      await service.saveModuleQuizScore(
        email: 'old@petready.app',
        moduleId: 'mod_first_aid',
        score: 1,
      );

      await service.migrateUserEmail(
        oldEmail: 'old@petready.app',
        newEmail: 'new@petready.app',
      );

      expect(
        await service.loadCompletedLessonIds('new@petready.app'),
        contains('les_fa_1'),
      );
      final scores = await service.loadModuleQuizScores('new@petready.app');
      expect(scores['mod_first_aid'], 2);
      expect(await service.loadCompletedLessonIds('old@petready.app'), isEmpty);
    });
  });

  group('LearningModulesScreen & Quiz', () {
    testWidgets('filters modules, completes a lesson, and submits a quiz',
        (tester) async {
      final service = PetService();
      const email = 'maya@petready.app';

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: LearningModulesScreen(
            initialCompletedLessonIds: const <String>{},
            initialQuizScores: const <String, int>{},
            onToggleLesson: (id) =>
                service.toggleLessonCompleted(email: email, lessonId: id),
            onSaveQuizScore: (moduleId, score) => service.saveModuleQuizScore(
              email: email,
              moduleId: moduleId,
              score: score,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('learning_filter_beginner')));
      await tester.pumpAndSettle();
      expect(find.text('Pet First-Aid Basics'), findsOneWidget);
      expect(find.text('Post-Disaster Health & Recovery Care'), findsNothing);

      await tester.tap(find.byKey(const Key('module_card_mod_first_aid')));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('lesson_checkbox_les_fa_1')));
      await tester.pumpAndSettle();
      expect(find.text('1/3 completed'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.byKey(const Key('take_quiz_button')),
        250,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.byKey(const Key('take_quiz_button')));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('quiz_q0_opt1')));
      await tester.ensureVisible(find.byKey(const Key('quiz_q1_opt1')));
      await tester.tap(find.byKey(const Key('quiz_q1_opt1')));
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.byKey(const Key('submit_quiz_button')));
      await tester.tap(find.byKey(const Key('submit_quiz_button')));
      await tester.pumpAndSettle();

      expect(find.text('You scored 2 out of 2!'), findsOneWidget);

      await tester.ensureVisible(
        find.byKey(const Key('save_quiz_score_button')),
      );
      await tester.tap(find.byKey(const Key('save_quiz_score_button')));
      await tester.pumpAndSettle();

      final savedScores = await service.loadModuleQuizScores(email);
      expect(savedScores['mod_first_aid'], 2);
    });
  });
}
