import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:rainwater_calculator/app.dart';
import 'package:rainwater_calculator/models/care_reminder.dart';
import 'package:rainwater_calculator/models/emergency_contact.dart';
import 'package:rainwater_calculator/models/emergency_shelter.dart';
import 'package:rainwater_calculator/models/medical_record.dart';
import 'package:rainwater_calculator/models/pet_content.dart';
import 'package:rainwater_calculator/models/vet_hospital.dart';
import 'package:rainwater_calculator/utils/global_search.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('Integrated GlobalSearchEngine', () {
    test('finds reminders, learning modules, and quick-action screens', () {
      const reminders = <CareReminder>[
        CareReminder(
          id: 'rem_test',
          title: 'DHPP Booster Reminder',
          category: ReminderCategory.vaccination,
          dueDate: '2027-01-20',
          petId: 'starter_bruno',
        ),
      ];

      final reminderHits = GlobalSearchEngine.search(
        query: 'dhpp',
        pets: const <PetProfile>[],
        customVets: const <VetHospital>[],
        customShelters: const <EmergencyShelter>[],
        customContacts: const <EmergencyContact>[],
        medicalRecords: const <MedicalRecord>[],
        reminders: reminders,
        categoryFilter: SearchCategory.reminder,
      );
      expect(reminderHits.length, 1);
      expect(reminderHits.first.title, 'DHPP Booster Reminder');

      final quizHits = GlobalSearchEngine.search(
        query: 'quiz',
        pets: const <PetProfile>[],
        customVets: const <VetHospital>[],
        customShelters: const <EmergencyShelter>[],
        customContacts: const <EmergencyContact>[],
        medicalRecords: const <MedicalRecord>[],
        categoryFilter: SearchCategory.learning,
      );
      expect(quizHits.length, 5);

      final progressHits = GlobalSearchEngine.search(
        query: 'progress',
        pets: const <PetProfile>[],
        customVets: const <VetHospital>[],
        customShelters: const <EmergencyShelter>[],
        customContacts: const <EmergencyContact>[],
        medicalRecords: const <MedicalRecord>[],
        categoryFilter: SearchCategory.guide,
      );
      expect(
        progressHits.any((item) => item.targetId == 'screen_progress'),
        isTrue,
      );
    });
  });

  group('PetReady end-to-end integration', () {
    testWidgets(
      'registers a user, lands on integrated dashboard, searches, and logs out securely',
      (tester) async {
        await tester.pumpWidget(const PetReadyApp());
        await tester.pumpAndSettle();

        // Navigate to registration
        await tester.ensureVisible(find.text('Create account'));
        await tester.tap(find.text('Create account'));
        await tester.pumpAndSettle();

        await tester.enterText(
          find.byKey(const Key('full_name_field')),
          'Maya Krishnan',
        );
        await tester.enterText(
          find.byKey(const Key('register_email_field')),
          'maya@petready.app',
        );
        await tester.enterText(
          find.byKey(const Key('mobile_field')),
          '9876543210',
        );
        await tester.enterText(
          find.byKey(const Key('register_password_field')),
          'PawReady1',
        );
        await tester.enterText(
          find.byKey(const Key('confirm_password_field')),
          'PawReady1',
        );
        await tester.ensureVisible(
          find.byKey(const Key('create_account_button')),
        );
        await tester.tap(find.byKey(const Key('create_account_button')));
        await tester.pumpAndSettle();

        // Personalized dashboard with integrated cards
        expect(find.text('Hi, Maya!'), findsOneWidget);
        expect(find.byKey(const Key('home_search_bar')), findsOneWidget);
        expect(
          find.byKey(const Key('disaster_alerts_banner')),
          findsOneWidget,
        );
        expect(
          find.byKey(const Key('readiness_tracker_card')),
          findsOneWidget,
        );
        expect(find.text('Quick Access'), findsOneWidget);

        // Open global search and navigate to Flood Safety
        await tester.tap(find.byKey(const Key('home_search_bar')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('search_suggestion_flood')));
        await tester.pumpAndSettle();
        expect(find.text('Flood Safety Instructions'), findsOneWidget);
        await tester.tap(find.byKey(const Key('search_special_flood')));
        await tester.pumpAndSettle();
        expect(find.text('Flood Safety for Pets'), findsOneWidget);

        // Return to dashboard and securely log out
        await tester.pageBack();
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('dashboard_sign_out_button')));
        await tester.pumpAndSettle();
        expect(find.text('Sign out of PetReady?'), findsOneWidget);
        await tester.tap(find.byKey(const Key('confirm_logout_button')));
        await tester.pumpAndSettle();

        expect(find.text('Welcome back'), findsOneWidget);
      },
    );
  });
}
