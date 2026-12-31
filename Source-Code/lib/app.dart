import 'package:material_ui/material_ui.dart';

import 'screens/login_screen.dart';
import 'screens/register_screen.dart';
import 'theme/app_theme.dart';
import 'widgets/pet_themed_background.dart';

class PetReadyApp extends StatefulWidget {
  const PetReadyApp({super.key});

  @override
  State<PetReadyApp> createState() => _PetReadyAppState();
}

class _PetReadyAppState extends State<PetReadyApp> {
  final ThemeMode _themeMode = ThemeMode.system;
  bool _showRegister = false;
  String? _signedInEmail;
  String? _signedInName;

  void _handleLoginSuccess(String email, bool rememberMe) {
    setState(() {
      _signedInEmail = email;
      _signedInName = null;
      _showRegister = false;
    });
  }

  void _handleRegisterSuccess(String fullName, String email, String mobile) {
    setState(() {
      _signedInName = fullName;
      _signedInEmail = email;
      _showRegister = false;
    });
  }

  void _handleSignOut() {
    setState(() {
      _signedInEmail = null;
      _signedInName = null;
      _showRegister = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final Widget home;
    if (_signedInEmail != null) {
      home = _PetReadyWelcomeScreen(
        email: _signedInEmail!,
        fullName: _signedInName,
        onSignOut: _handleSignOut,
      );
    } else if (_showRegister) {
      home = RegisterScreen(
        onRegisterSuccess: _handleRegisterSuccess,
        onBackToLogin: () => setState(() => _showRegister = false),
      );
    } else {
      home = LoginScreen(
        onLoginSuccess: _handleLoginSuccess,
        onNavigateToRegister: () => setState(() => _showRegister = true),
      );
    }

    return MaterialApp(
      title: 'PetReady',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: _themeMode,
      home: home,
    );
  }
}

class _PetReadyWelcomeScreen extends StatelessWidget {
  const _PetReadyWelcomeScreen({
    required this.email,
    required this.onSignOut,
    this.fullName,
  });

  final String email;
  final String? fullName;
  final VoidCallback onSignOut;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final greeting = (fullName != null && fullName!.isNotEmpty)
        ? 'Welcome, $fullName!'
        : 'Welcome to PetReady!';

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
                          greeting,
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
