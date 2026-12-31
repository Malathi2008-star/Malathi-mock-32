import 'package:material_ui/material_ui.dart';

import 'screens/login_screen.dart';
import 'theme/app_theme.dart';
import 'widgets/pet_themed_background.dart';

class PetReadyApp extends StatefulWidget {
  const PetReadyApp({super.key});

  @override
  State<PetReadyApp> createState() => _PetReadyAppState();
}

class _PetReadyAppState extends State<PetReadyApp> {
  final ThemeMode _themeMode = ThemeMode.system;
  String? _signedInEmail;

  void _handleLoginSuccess(String email, bool rememberMe) {
    setState(() => _signedInEmail = email);
  }

  void _handleSignOut() {
    setState(() => _signedInEmail = null);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PetReady',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: _themeMode,
      home: _signedInEmail == null
          ? LoginScreen(onLoginSuccess: _handleLoginSuccess)
          : _PetReadyWelcomeScreen(
              email: _signedInEmail!,
              onSignOut: _handleSignOut,
            ),
    );
  }
}

class _PetReadyWelcomeScreen extends StatelessWidget {
  const _PetReadyWelcomeScreen({
    required this.email,
    required this.onSignOut,
  });

  final String email;
  final VoidCallback onSignOut;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      body: PetThemedBackground(
        child: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: Card(
                  color: colors.surface.withValues(alpha: 0.92),
                  child: Padding(
                    padding: const EdgeInsets.all(28),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const CircleAvatar(
                          radius: 32,
                          backgroundColor: AppTheme.secondaryTeal,
                          child: Icon(
                            Icons.pets_rounded,
                            color: Colors.white,
                            size: 32,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Welcome to PetReady!',
                          textAlign: TextAlign.center,
                          style: theme.textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Signed in as $email',
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 24),
                        FilledButton.icon(
                          onPressed: onSignOut,
                          icon: const Icon(Icons.logout_rounded),
                          label: const Text('Sign out'),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
