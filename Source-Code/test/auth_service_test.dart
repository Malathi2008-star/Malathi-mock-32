import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:rainwater_calculator/screens/login_screen.dart';
import 'package:rainwater_calculator/screens/register_screen.dart';
import 'package:rainwater_calculator/services/auth_service.dart';
import 'package:rainwater_calculator/theme/app_theme.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('AuthService', () {
    test('registers a new user and persists active session', () async {
      final service = AuthService();

      final result = await service.register(
        fullName: 'Maya Krishnan',
        email: 'Maya@PetReady.app',
        mobile: '+91 98765 43210',
        password: 'PawPassword1',
        confirmPassword: 'PawPassword1',
      );

      expect(result.success, isTrue);
      expect(result.user, isNotNull);
      expect(result.user!.email, 'maya@petready.app');
      expect(result.user!.fullName, 'Maya Krishnan');

      final session = await service.loadActiveSession();
      expect(session?.email, 'maya@petready.app');
    });

    test('rejects duplicate email and mobile number registrations', () async {
      final service = AuthService();

      final first = await service.register(
        fullName: 'Maya Krishnan',
        email: 'maya@petready.app',
        mobile: '+91 98765 43210',
        password: 'PawPassword1',
        confirmPassword: 'PawPassword1',
      );
      expect(first.success, isTrue);

      final duplicateEmail = await service.register(
        fullName: 'Second User',
        email: 'MAYA@petready.app',
        mobile: '+91 90000 11111',
        password: 'PawPassword2',
        confirmPassword: 'PawPassword2',
      );
      expect(duplicateEmail.success, isFalse);
      expect(duplicateEmail.errorMessage, contains('email already exists'));

      final duplicateMobile = await service.register(
        fullName: 'Third User',
        email: 'third@petready.app',
        mobile: '+919876543210',
        password: 'PawPassword3',
        confirmPassword: 'PawPassword3',
      );
      expect(duplicateMobile.success, isFalse);
      expect(duplicateMobile.errorMessage, contains('mobile number'));
    });

    test('returns clear errors for invalid login attempts', () async {
      final service = AuthService();

      final missingAccount = await service.login(
        email: 'nobody@petready.app',
        password: 'PawPassword1',
      );
      expect(missingAccount.success, isFalse);
      expect(missingAccount.errorMessage, contains('No account found'));

      await service.register(
        fullName: 'Maya Krishnan',
        email: 'maya@petready.app',
        mobile: '9876543210',
        password: 'PawPassword1',
        confirmPassword: 'PawPassword1',
      );

      final wrongPassword = await service.login(
        email: 'maya@petready.app',
        password: 'WrongPassword9',
      );
      expect(wrongPassword.success, isFalse);
      expect(wrongPassword.errorMessage, contains('Incorrect password'));
    });

    test('authenticates valid credentials and supports logout', () async {
      final service = AuthService();

      await service.register(
        fullName: 'Maya Krishnan',
        email: 'maya@petready.app',
        mobile: '9876543210',
        password: 'PawPassword1',
        confirmPassword: 'PawPassword1',
      );
      await service.logout();
      expect(await service.loadActiveSession(), isNull);

      final loginOk = await service.login(
        email: '  MAYA@petready.app ',
        password: 'PawPassword1',
        rememberMe: false,
      );
      expect(loginOk.success, isTrue);
      expect(loginOk.user?.fullName, 'Maya Krishnan');
      expect(await service.loadActiveSession(), isNull);
    });

    test('validates password reset requests against stored accounts', () async {
      final service = AuthService();

      final missing = await service.requestPasswordReset('ghost@petready.app');
      expect(missing.success, isFalse);
      expect(missing.errorMessage, contains('No PetReady account'));

      await service.register(
        fullName: 'Maya Krishnan',
        email: 'maya@petready.app',
        mobile: '9876543210',
        password: 'PawPassword1',
        confirmPassword: 'PawPassword1',
      );

      final found = await service.requestPasswordReset('maya@petready.app');
      expect(found.success, isTrue);
    });
  });

  group('Auth Error Banners', () {
    testWidgets('LoginScreen displays inline authentication error',
        (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: LoginScreen(
            onAuthenticate: (_, _, _) async =>
                'Incorrect password. Please check and try again.',
            onLoginSuccess: (_, _) {},
          ),
        ),
      );

      await tester.enterText(
        find.byKey(const Key('email_field')),
        'maya@petready.app',
      );
      await tester.enterText(
        find.byKey(const Key('password_field')),
        'WrongPass1',
      );
      await tester.ensureVisible(find.byKey(const Key('sign_in_button')));
      await tester.tap(find.byKey(const Key('sign_in_button')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('login_error_banner')), findsOneWidget);
      expect(
        find.text('Incorrect password. Please check and try again.'),
        findsOneWidget,
      );
    });

    testWidgets('RegisterScreen displays inline duplicate account error',
        (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: RegisterScreen(
            onRegister: (_, _, _, _, _) async =>
                'An account with this email already exists. Please sign in instead.',
            onRegisterSuccess: (_, _, _) {},
            onBackToLogin: () {},
          ),
        ),
      );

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
        'PawPass99',
      );
      await tester.enterText(
        find.byKey(const Key('confirm_password_field')),
        'PawPass99',
      );
      await tester.ensureVisible(find.byKey(const Key('create_account_button')));
      await tester.tap(find.byKey(const Key('create_account_button')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('register_error_banner')), findsOneWidget);
      expect(
        find.text(
          'An account with this email already exists. Please sign in instead.',
        ),
        findsOneWidget,
      );
    });
  });
}
