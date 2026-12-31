import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:rainwater_calculator/screens/register_screen.dart';
import 'package:rainwater_calculator/theme/app_theme.dart';
import 'package:rainwater_calculator/utils/validators.dart';

void main() {
  group('Registration Validators', () {
    test('validates full name rules', () {
      expect(Validators.validateFullName(''), isNotNull);
      expect(Validators.validateFullName('A'), isNotNull);
      expect(Validators.validateFullName('12345'), isNotNull);
      expect(Validators.validateFullName("Maya O'Connor"), isNull);
      expect(Validators.validateFullName('Arun Kumar'), isNull);
    });

    test('validates mobile number rules', () {
      expect(Validators.validateMobileNumber(''), isNotNull);
      expect(Validators.validateMobileNumber('12345'), isNotNull);
      expect(Validators.validateMobileNumber('98765abc10'), isNotNull);
      expect(Validators.validateMobileNumber('9876543210'), isNull);
      expect(Validators.validateMobileNumber('+91 98765 43210'), isNull);
    });

    test('validates confirm password match', () {
      expect(Validators.validateConfirmPassword('', 'PetReady1'), isNotNull);
      expect(
        Validators.validateConfirmPassword('PetReady2', 'PetReady1'),
        isNotNull,
      );
      expect(
        Validators.validateConfirmPassword('PetReady1', 'PetReady1'),
        isNull,
      );
    });
  });

  group('RegisterScreen', () {
    Widget buildSubject({
      void Function(String fullName, String email, String mobile)?
          onRegisterSuccess,
      VoidCallback? onBackToLogin,
    }) {
      return MaterialApp(
        theme: AppTheme.light,
        home: RegisterScreen(
          onRegisterSuccess: onRegisterSuccess ?? (_, _, _) {},
          onBackToLogin: onBackToLogin ?? () {},
        ),
      );
    }

    testWidgets('shows validation errors for empty and mismatched fields',
        (tester) async {
      await tester.pumpWidget(buildSubject());

      await tester.ensureVisible(find.byKey(const Key('create_account_button')));
      await tester.tap(find.byKey(const Key('create_account_button')));
      await tester.pumpAndSettle();

      expect(find.text('Please enter your full name.'), findsOneWidget);
      expect(find.text('Please enter your email address.'), findsOneWidget);
      expect(find.text('Please enter your mobile number.'), findsOneWidget);
      expect(find.text('Please enter your password.'), findsOneWidget);
      expect(find.text('Please confirm your password.'), findsOneWidget);

      await tester.enterText(
        find.byKey(const Key('register_password_field')),
        'PawPass99',
      );
      await tester.enterText(
        find.byKey(const Key('confirm_password_field')),
        'Different1',
      );
      await tester.ensureVisible(find.byKey(const Key('create_account_button')));
      await tester.tap(find.byKey(const Key('create_account_button')));
      await tester.pumpAndSettle();

      expect(find.text('Passwords do not match.'), findsOneWidget);
    });

    testWidgets('toggles password and confirm password visibility separately',
        (tester) async {
      await tester.pumpWidget(buildSubject());

      EditableText editableFor(String key) => tester.widget<EditableText>(
            find.descendant(
              of: find.byKey(Key(key)),
              matching: find.byType(EditableText),
            ),
          );

      expect(editableFor('register_password_field').obscureText, isTrue);
      expect(editableFor('confirm_password_field').obscureText, isTrue);

      await tester.tap(find.byKey(const Key('register_password_toggle')));
      await tester.pump();
      expect(editableFor('register_password_field').obscureText, isFalse);
      expect(editableFor('confirm_password_field').obscureText, isTrue);

      await tester.ensureVisible(
        find.byKey(const Key('confirm_password_toggle')),
      );
      await tester.tap(find.byKey(const Key('confirm_password_toggle')));
      await tester.pump();
      expect(editableFor('confirm_password_field').obscureText, isFalse);
    });

    testWidgets('submits trimmed valid values and navigates back to login',
        (tester) async {
      String? savedName;
      String? savedEmail;
      String? savedMobile;
      var backTapped = false;

      await tester.pumpWidget(
        buildSubject(
          onRegisterSuccess: (fullName, email, mobile) {
            savedName = fullName;
            savedEmail = email;
            savedMobile = mobile;
          },
          onBackToLogin: () => backTapped = true,
        ),
      );

      await tester.enterText(
        find.byKey(const Key('full_name_field')),
        '  Maya Krishnan  ',
      );
      await tester.enterText(
        find.byKey(const Key('register_email_field')),
        '  maya@petready.app  ',
      );
      await tester.enterText(
        find.byKey(const Key('mobile_field')),
        '  +91 98765 43210  ',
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
      await tester.pump(const Duration(milliseconds: 600));
      await tester.pump();

      expect(savedName, 'Maya Krishnan');
      expect(savedEmail, 'maya@petready.app');
      expect(savedMobile, '+91 98765 43210');

      await tester.ensureVisible(find.byKey(const Key('back_to_login_button')));
      await tester.tap(find.byKey(const Key('back_to_login_button')));
      await tester.pump();

      expect(backTapped, isTrue);
    });
  });
}
