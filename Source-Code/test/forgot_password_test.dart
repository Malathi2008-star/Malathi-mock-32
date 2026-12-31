import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:rainwater_calculator/screens/forgot_password_screen.dart';
import 'package:rainwater_calculator/services/auth_service.dart';
import 'package:rainwater_calculator/theme/app_theme.dart';
import 'package:rainwater_calculator/utils/validators.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('Validators.validateResetCode', () {
    test('accepts only 6-digit numeric codes', () {
      expect(Validators.validateResetCode(''), isNotNull);
      expect(Validators.validateResetCode('12345'), isNotNull);
      expect(Validators.validateResetCode('1234567'), isNotNull);
      expect(Validators.validateResetCode('12ab56'), isNotNull);
      expect(Validators.validateResetCode('482910'), isNull);
    });
  });

  group('AuthService password reset', () {
    test('rejects reset request for unregistered email', () async {
      final service = AuthService();

      final result = await service.initiatePasswordReset('ghost@petready.app');
      expect(result.success, isFalse);
      expect(result.errorMessage, contains('No PetReady account'));
    });

    test('locks reset code after 5 incorrect attempts', () async {
      final service = AuthService();
      await service.register(
        fullName: 'Maya Krishnan',
        email: 'maya@petready.app',
        mobile: '9876543210',
        password: 'OldPassword1',
        confirmPassword: 'OldPassword1',
      );

      final initiated =
          await service.initiatePasswordReset('maya@petready.app');
      expect(initiated.success, isTrue);
      final wrongCode = initiated.demoCode == '000000' ? '111111' : '000000';

      for (var attempt = 0; attempt < 4; attempt++) {
        final failed = await service.verifyResetCode(
          email: 'maya@petready.app',
          code: wrongCode,
        );
        expect(failed.success, isFalse);
        expect(failed.errorMessage, contains('remaining'));
      }

      final locked = await service.verifyResetCode(
        email: 'maya@petready.app',
        code: wrongCode,
      );
      expect(locked.success, isFalse);
      expect(locked.errorMessage, contains('Too many incorrect attempts'));

      final afterLock = await service.verifyResetCode(
        email: 'maya@petready.app',
        code: initiated.demoCode!,
      );
      expect(afterLock.success, isFalse);
      expect(afterLock.errorMessage, contains('No active reset request'));
    });

    test('resets password, revokes session, and prevents reuse', () async {
      final service = AuthService();
      await service.register(
        fullName: 'Maya Krishnan',
        email: 'maya@petready.app',
        mobile: '9876543210',
        password: 'OldPassword1',
        confirmPassword: 'OldPassword1',
      );
      expect(await service.loadActiveSession(), isNotNull);

      final initiated =
          await service.initiatePasswordReset('maya@petready.app');
      final code = initiated.demoCode!;

      final samePassword = await service.resetPasswordWithCode(
        email: 'maya@petready.app',
        code: code,
        newPassword: 'OldPassword1',
        confirmPassword: 'OldPassword1',
      );
      expect(samePassword.success, isFalse);
      expect(samePassword.errorMessage, contains('different from'));

      final resetOk = await service.resetPasswordWithCode(
        email: 'maya@petready.app',
        code: code,
        newPassword: 'NewPassword2',
        confirmPassword: 'NewPassword2',
      );
      expect(resetOk.success, isTrue);
      expect(await service.loadActiveSession(), isNull);

      final reusedCode = await service.verifyResetCode(
        email: 'maya@petready.app',
        code: code,
      );
      expect(reusedCode.success, isFalse);

      final oldLogin = await service.login(
        email: 'maya@petready.app',
        password: 'OldPassword1',
      );
      expect(oldLogin.success, isFalse);

      final newLogin = await service.login(
        email: 'maya@petready.app',
        password: 'NewPassword2',
      );
      expect(newLogin.success, isTrue);
    });
  });

  group('ForgotPasswordScreen', () {
    testWidgets('completes 3-step password reset flow', (tester) async {
      final service = AuthService();
      await service.register(
        fullName: 'Maya Krishnan',
        email: 'maya@petready.app',
        mobile: '9876543210',
        password: 'OldPassword1',
        confirmPassword: 'OldPassword1',
      );

      String? capturedCode;
      String? completedEmail;

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: ForgotPasswordScreen(
            onRequestCode: (email) async {
              final result = await service.initiatePasswordReset(email);
              capturedCode = result.demoCode;
              return result;
            },
            onVerifyCode: (email, code) async {
              final result = await service.verifyResetCode(
                email: email,
                code: code,
              );
              return result.success ? null : result.errorMessage;
            },
            onResetPassword: (email, code, newPassword, confirmPassword) async {
              final result = await service.resetPasswordWithCode(
                email: email,
                code: code,
                newPassword: newPassword,
                confirmPassword: confirmPassword,
              );
              return result.success ? null : result.errorMessage;
            },
            onBackToLogin: () {},
            onResetComplete: (email) => completedEmail = email,
          ),
        ),
      );

      // Step 1: Request verification code
      await tester.enterText(
        find.byKey(const Key('reset_email_field')),
        'maya@petready.app',
      );
      await tester.ensureVisible(
        find.byKey(const Key('send_reset_code_button')),
      );
      await tester.tap(find.byKey(const Key('send_reset_code_button')));
      await tester.pumpAndSettle();

      expect(capturedCode, isNotNull);
      expect(find.byKey(const Key('demo_reset_code_banner')), findsOneWidget);

      // Step 2: Verify code
      await tester.enterText(
        find.byKey(const Key('reset_otp_field')),
        capturedCode!,
      );
      await tester.ensureVisible(
        find.byKey(const Key('verify_reset_code_button')),
      );
      await tester.tap(find.byKey(const Key('verify_reset_code_button')));
      await tester.pumpAndSettle();

      // Step 3: Set new password
      await tester.enterText(
        find.byKey(const Key('new_password_field')),
        'FreshPetPass9',
      );
      await tester.enterText(
        find.byKey(const Key('confirm_new_password_field')),
        'FreshPetPass9',
      );
      await tester.ensureVisible(
        find.byKey(const Key('confirm_password_reset_button')),
      );
      await tester.tap(find.byKey(const Key('confirm_password_reset_button')));
      await tester.pumpAndSettle();

      expect(completedEmail, 'maya@petready.app');
    });
  });
}
