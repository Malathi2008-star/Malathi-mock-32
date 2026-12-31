import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:rainwater_calculator/models/user_account.dart';
import 'package:rainwater_calculator/screens/profile_screen.dart';
import 'package:rainwater_calculator/services/auth_service.dart';
import 'package:rainwater_calculator/services/pet_service.dart';
import 'package:rainwater_calculator/theme/app_theme.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('AuthService.updateProfile', () {
    test('updates name, email, and mobile and migrates active session',
        () async {
      final auth = AuthService();
      await auth.register(
        fullName: 'Maya Krishnan',
        email: 'maya@petready.app',
        mobile: '9876543210',
        password: 'PawPassword1',
        confirmPassword: 'PawPassword1',
      );

      final result = await auth.updateProfile(
        currentEmail: 'maya@petready.app',
        fullName: 'Maya K. Nair',
        email: 'maya.nair@petready.app',
        mobile: '+91 98765 00001',
      );

      expect(result.success, isTrue);
      expect(result.user!.fullName, 'Maya K. Nair');
      expect(result.user!.email, 'maya.nair@petready.app');
      expect(result.user!.mobile, '+91 98765 00001');

      final session = await auth.loadActiveSession();
      expect(session?.email, 'maya.nair@petready.app');
      expect(await auth.loadRememberedEmail(), 'maya.nair@petready.app');
    });

    test('rejects email or mobile collisions with another user', () async {
      final auth = AuthService();
      await auth.register(
        fullName: 'Maya Krishnan',
        email: 'maya@petready.app',
        mobile: '9876543210',
        password: 'PawPassword1',
        confirmPassword: 'PawPassword1',
      );
      await auth.register(
        fullName: 'Arun Kumar',
        email: 'arun@petready.app',
        mobile: '9000011111',
        password: 'PawPassword2',
        confirmPassword: 'PawPassword2',
      );

      final dupEmail = await auth.updateProfile(
        currentEmail: 'arun@petready.app',
        fullName: 'Arun Kumar',
        email: 'MAYA@petready.app',
        mobile: '9000011111',
      );
      expect(dupEmail.success, isFalse);
      expect(dupEmail.errorMessage, contains('email address'));

      final dupMobile = await auth.updateProfile(
        currentEmail: 'arun@petready.app',
        fullName: 'Arun Kumar',
        email: 'arun@petready.app',
        mobile: '+91 98765 43210'.replaceFirst('+91 ', ''),
      );
      expect(dupMobile.success, isFalse);
      expect(dupMobile.errorMessage, contains('mobile number'));
    });
  });

  group('PetService.migrateUserEmail', () {
    test('preserves pets and read alerts when email changes', () async {
      final petService = PetService();
      await petService.loadPets('old@petready.app');
      await petService.markUpdateRead(
        email: 'old@petready.app',
        updateId: 'update_heat',
      );

      await petService.migrateUserEmail(
        oldEmail: 'old@petready.app',
        newEmail: 'new@petready.app',
      );

      final migratedPets = await petService.loadPets('new@petready.app');
      final migratedReads =
          await petService.loadReadUpdateIds('new@petready.app');
      expect(migratedPets.length, 2);
      expect(migratedReads, contains('update_heat'));
    });
  });

  group('ProfileScreen', () {
    const initialUser = UserAccount(
      fullName: 'Maya Krishnan',
      email: 'maya@petready.app',
      mobile: '9876543210',
      passwordSalt: 'salt',
      passwordDigest: 'digest',
      createdAtIso: '2026-12-01T00:00:00Z',
    );

    testWidgets('shows validation and inline error banner on failure',
        (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: ProfileScreen(
            user: initialUser,
            petCount: 2,
            onSaveProfile: ({
              required String fullName,
              required String email,
              required String mobile,
            }) async {
              return AuthResult.failure(
                'That email address is already linked to another account.',
              );
            },
          ),
        ),
      );

      await tester.enterText(
        find.byKey(const Key('profile_full_name_field')),
        '',
      );
      await tester.ensureVisible(find.byKey(const Key('save_profile_button')));
      await tester.tap(find.byKey(const Key('save_profile_button')));
      await tester.pumpAndSettle();

      expect(find.text('Please enter your full name.'), findsOneWidget);

      await tester.enterText(
        find.byKey(const Key('profile_full_name_field')),
        'Maya Updated',
      );
      await tester.ensureVisible(find.byKey(const Key('save_profile_button')));
      await tester.tap(find.byKey(const Key('save_profile_button')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('profile_error_banner')), findsOneWidget);
      expect(
        find.text(
          'That email address is already linked to another account.',
        ),
        findsOneWidget,
      );
    });

    testWidgets('saves updated user profile details', (tester) async {
      UserAccount? savedUser;

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: ProfileScreen(
            user: initialUser,
            petCount: 2,
            onSaveProfile: ({
              required String fullName,
              required String email,
              required String mobile,
            }) async {
              return AuthResult.ok(
                initialUser.copyWith(
                  fullName: fullName,
                  email: email,
                  mobile: mobile,
                ),
              );
            },
            onSaved: (user) => savedUser = user,
          ),
        ),
      );

      await tester.enterText(
        find.byKey(const Key('profile_full_name_field')),
        'Maya K. Nair',
      );
      await tester.enterText(
        find.byKey(const Key('profile_mobile_field')),
        '+91 98765 00001',
      );
      await tester.ensureVisible(find.byKey(const Key('save_profile_button')));
      await tester.tap(find.byKey(const Key('save_profile_button')));
      await tester.pumpAndSettle();

      expect(savedUser, isNotNull);
      expect(savedUser!.fullName, 'Maya K. Nair');
      expect(savedUser!.mobile, '+91 98765 00001');
    });
  });
}
