import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:rainwater_calculator/screens/login_screen.dart';
import 'package:rainwater_calculator/theme/app_theme.dart';
import 'package:rainwater_calculator/utils/validators.dart';

void main() {
  group('Validators', () {
    test('rejects empty, spaced, and malformed emails', () {
      expect(Validators.validateEmail(''), isNotNull);
      expect(Validators.validateEmail('   '), isNotNull);
      expect(Validators.validateEmail('pet owner@petready.app'), isNotNull);
      expect(Validators.validateEmail('not-an-email'), isNotNull);
      expect(Validators.validateEmail('owner@petready.app'), isNull);
    });

    test('enforces password length, letter, and digit requirements', () {
      expect(Validators.validatePassword(''), isNotNull);
      expect(Validators.validatePassword('Pet12'), isNotNull);
      expect(Validators.validatePassword('onlyletters'), isNotNull);
      expect(Validators.validatePassword('12345678'), isNotNull);
      expect(Validators.validatePassword('PetReady1'), isNull);
    });
  });

  group('LoginScreen', () {
    Widget buildSubject({
      void Function(String email, bool rememberMe)? onLoginSuccess,
    }) {
      return MaterialApp(
        theme: AppTheme.light,
        home: LoginScreen(
          onLoginSuccess: onLoginSuccess ?? (_, _) {},
        ),
      );
    }

    testWidgets('shows validation errors for invalid input', (tester) async {
      await tester.pumpWidget(buildSubject());

      await tester.ensureVisible(find.byKey(const Key('sign_in_button')));
      await tester.tap(find.byKey(const Key('sign_in_button')));
      await tester.pumpAndSettle();

      expect(find.text('Please enter your email address.'), findsOneWidget);
      expect(find.text('Please enter your password.'), findsOneWidget);

      await tester.enterText(find.byKey(const Key('email_field')), 'bad-email');
      await tester.enterText(find.byKey(const Key('password_field')), 'short');
      await tester.ensureVisible(find.byKey(const Key('sign_in_button')));
      await tester.tap(find.byKey(const Key('sign_in_button')));
      await tester.pumpAndSettle();

      expect(find.text('Please enter a valid email address.'), findsOneWidget);
      expect(
        find.text('Password must be at least 8 characters long.'),
        findsOneWidget,
      );
    });

    testWidgets('toggles password visibility on icon tap', (tester) async {
      await tester.pumpWidget(buildSubject());

      EditableText passwordEditable() => tester.widget<EditableText>(
            find.descendant(
              of: find.byKey(const Key('password_field')),
              matching: find.byType(EditableText),
            ),
          );

      expect(passwordEditable().obscureText, isTrue);
      expect(find.byTooltip('Show password'), findsOneWidget);

      await tester.tap(find.byKey(const Key('password_visibility_toggle')));
      await tester.pump();

      expect(passwordEditable().obscureText, isFalse);
      expect(find.byTooltip('Hide password'), findsOneWidget);

      await tester.tap(find.byKey(const Key('password_visibility_toggle')));
      await tester.pump();

      expect(passwordEditable().obscureText, isTrue);
    });

    testWidgets('calls onLoginSuccess when valid credentials are submitted',
        (tester) async {
      String? capturedEmail;
      bool? capturedRememberMe;

      await tester.pumpWidget(
        buildSubject(
          onLoginSuccess: (email, rememberMe) {
            capturedEmail = email;
            capturedRememberMe = rememberMe;
          },
        ),
      );

      await tester.enterText(
        find.byKey(const Key('email_field')),
        '  maya@petready.app  ',
      );
      await tester.enterText(
        find.byKey(const Key('password_field')),
        'PawPass99',
      );
      await tester.ensureVisible(find.byKey(const Key('sign_in_button')));
      await tester.tap(find.byKey(const Key('sign_in_button')));
      await tester.pump(const Duration(milliseconds: 600));
      await tester.pump();

      expect(capturedEmail, 'maya@petready.app');
      expect(capturedRememberMe, isTrue);
    });
  });
}
