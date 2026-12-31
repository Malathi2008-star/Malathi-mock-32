import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:rainwater_calculator/app.dart';
import 'package:rainwater_calculator/models/user_account.dart';
import 'package:rainwater_calculator/screens/dashboard_screen.dart';
import 'package:rainwater_calculator/services/auth_service.dart';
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

  group('AuthService secure logout', () {
    test('clears active session and pending OTP reset challenge', () async {
      final auth = AuthService();
      await auth.register(
        fullName: 'Maya Krishnan',
        email: 'maya@petready.app',
        mobile: '9876543210',
        password: 'PawPassword1',
        confirmPassword: 'PawPassword1',
      );
      final reset = await auth.initiatePasswordReset('maya@petready.app');
      expect(reset.success, isTrue);

      await auth.logout(clearRememberedEmail: true);

      expect(await auth.loadActiveSession(), isNull);
      expect(await auth.loadRememberedEmail(), isNull);

      final verifyAfterLogout = await auth.verifyResetCode(
        email: 'maya@petready.app',
        code: reset.demoCode!,
      );
      expect(verifyAfterLogout.success, isFalse);
      expect(verifyAfterLogout.errorMessage, contains('No active reset'));
    });

    test('preserves remembered email on standard logout', () async {
      final auth = AuthService();
      await auth.register(
        fullName: 'Maya Krishnan',
        email: 'maya@petready.app',
        mobile: '9876543210',
        password: 'PawPassword1',
        confirmPassword: 'PawPassword1',
      );

      await auth.logout();

      expect(await auth.loadActiveSession(), isNull);
      expect(await auth.loadRememberedEmail(), 'maya@petready.app');
    });
  });

  group('Secure logout dialog & smooth navigation', () {
    testWidgets('cancels logout cleanly and supports forget-device sign out',
        (tester) async {
      var signedOut = false;
      var forgotDevice = false;

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: DashboardScreen(
            user: testUser,
            onSignOut: () => signedOut = true,
            onSignOutAndForgetDevice: () => forgotDevice = true,
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('dashboard_sign_out_button')));
      await tester.pumpAndSettle();

      expect(find.text('Sign out of PetReady?'), findsOneWidget);
      await tester.tap(find.byKey(const Key('cancel_logout_button')));
      await tester.pumpAndSettle();
      expect(signedOut, isFalse);
      expect(forgotDevice, isFalse);

      await tester.tap(find.byKey(const Key('dashboard_sign_out_button')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('forget_device_checkbox')));
      await tester.pump();
      await tester.tap(find.byKey(const Key('confirm_logout_button')));
      await tester.pumpAndSettle();

      expect(forgotDevice, isTrue);
      expect(signedOut, isFalse);
    });

    testWidgets('smoothly transitions between login, register, and forgot password',
        (tester) async {
      await tester.pumpWidget(const PetReadyApp());
      await tester.pumpAndSettle();

      expect(find.text('Welcome back'), findsOneWidget);

      await tester.ensureVisible(find.text('Create account'));
      await tester.tap(find.text('Create account'));
      await tester.pumpAndSettle();
      expect(find.text('Full name'), findsOneWidget);

      await tester.ensureVisible(find.byKey(const Key('back_to_login_button')));
      await tester.tap(find.byKey(const Key('back_to_login_button')));
      await tester.pumpAndSettle();
      expect(find.text('Welcome back'), findsOneWidget);

      await tester.ensureVisible(find.text('Forgot password?'));
      await tester.tap(find.text('Forgot password?'));
      await tester.pumpAndSettle();
      expect(find.text('Reset password'), findsOneWidget);
    });
  });
}
