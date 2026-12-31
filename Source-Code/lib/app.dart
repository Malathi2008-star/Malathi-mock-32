import 'package:material_ui/material_ui.dart';

import 'models/user_account.dart';
import 'screens/forgot_password_screen.dart';
import 'screens/login_screen.dart';
import 'screens/register_screen.dart';
import 'services/auth_service.dart';
import 'theme/app_theme.dart';
import 'widgets/pet_themed_background.dart';

class PetReadyApp extends StatefulWidget {
  const PetReadyApp({
    super.key,
    this.authService,
  });

  final AuthService? authService;

  @override
  State<PetReadyApp> createState() => _PetReadyAppState();
}

enum _AuthView { login, register, forgotPassword }

class _PetReadyAppState extends State<PetReadyApp> {
  final ThemeMode _themeMode = ThemeMode.system;
  final GlobalKey<ScaffoldMessengerState> _messengerKey =
      GlobalKey<ScaffoldMessengerState>();
  late final AuthService _authService;

  _AuthView _authView = _AuthView.login;
  UserAccount? _currentUser;
  String? _rememberedEmail;

  @override
  void initState() {
    super.initState();
    _authService = widget.authService ?? AuthService();
    _restoreSession();
  }

  Future<void> _restoreSession() async {
    try {
      final user = await _authService.loadActiveSession();
      final remembered = await _authService.loadRememberedEmail();
      if (!mounted) {
        return;
      }
      setState(() {
        _currentUser = user;
        _rememberedEmail = remembered;
      });
    } catch (_) {
      // Ignore storage errors during initial render and keep login available.
    }
  }

  Future<String?> _authenticateUser(
    String email,
    String password,
    bool rememberMe,
  ) async {
    final result = await _authService.login(
      email: email,
      password: password,
      rememberMe: rememberMe,
    );
    if (!result.success) {
      return result.errorMessage ?? 'Unable to sign in. Please try again.';
    }
    if (mounted) {
      setState(() {
        _currentUser = result.user;
        _rememberedEmail = rememberMe ? result.user?.email : null;
        _authView = _AuthView.login;
      });
    }
    return null;
  }

  Future<String?> _registerUser(
    String fullName,
    String email,
    String mobile,
    String password,
    String confirmPassword,
  ) async {
    final result = await _authService.register(
      fullName: fullName,
      email: email,
      mobile: mobile,
      password: password,
      confirmPassword: confirmPassword,
    );
    if (!result.success) {
      return result.errorMessage ??
          'Unable to create account. Please try again.';
    }
    if (mounted) {
      setState(() {
        _currentUser = result.user;
        _rememberedEmail = result.user?.email;
        _authView = _AuthView.login;
      });
    }
    return null;
  }

  Future<ResetCodeResult> _initiatePasswordReset(String email) {
    return _authService.initiatePasswordReset(email);
  }

  Future<String?> _verifyResetCode(String email, String code) async {
    final result = await _authService.verifyResetCode(
      email: email,
      code: code,
    );
    return result.success ? null : result.errorMessage;
  }

  Future<String?> _resetPasswordWithCode(
    String email,
    String code,
    String newPassword,
    String confirmPassword,
  ) async {
    final result = await _authService.resetPasswordWithCode(
      email: email,
      code: code,
      newPassword: newPassword,
      confirmPassword: confirmPassword,
    );
    return result.success ? null : result.errorMessage;
  }

  void _handleResetComplete(String email) {
    setState(() {
      _currentUser = null;
      _rememberedEmail = email.trim().toLowerCase();
      _authView = _AuthView.login;
    });
    _messengerKey.currentState
      ?..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text(
            'Password updated successfully. Please sign in with your new password.',
          ),
        ),
      );
  }

  Future<String?> _resetPassword(String email) async {
    final result = await _authService.requestPasswordReset(email);
    if (!result.success) {
      return result.errorMessage ?? 'Unable to send reset instructions.';
    }
    return null;
  }

  void _handleLoginSuccess(String email, bool rememberMe) {
    // Session state is already updated inside _authenticateUser.
  }

  void _handleRegisterSuccess(String fullName, String email, String mobile) {
    // Session state is already updated inside _registerUser.
  }

  Future<void> _handleSignOut() async {
    await _authService.logout();
    if (!mounted) {
      return;
    }
    setState(() {
      _currentUser = null;
      _authView = _AuthView.login;
    });
  }

  @override
  Widget build(BuildContext context) {
    final Widget home;
    if (_currentUser != null) {
      home = _PetReadyWelcomeScreen(
        user: _currentUser!,
        onSignOut: _handleSignOut,
      );
    } else if (_authView == _AuthView.register) {
      home = RegisterScreen(
        onRegister: _registerUser,
        onRegisterSuccess: _handleRegisterSuccess,
        onBackToLogin: () => setState(() => _authView = _AuthView.login),
      );
    } else if (_authView == _AuthView.forgotPassword) {
      home = ForgotPasswordScreen(
        initialEmail: _rememberedEmail,
        onRequestCode: _initiatePasswordReset,
        onVerifyCode: _verifyResetCode,
        onResetPassword: _resetPasswordWithCode,
        onBackToLogin: () => setState(() => _authView = _AuthView.login),
        onResetComplete: _handleResetComplete,
      );
    } else {
      home = LoginScreen(
        initialEmail: _rememberedEmail,
        onAuthenticate: _authenticateUser,
        onResetPassword: _resetPassword,
        onLoginSuccess: _handleLoginSuccess,
        onNavigateToRegister: () =>
            setState(() => _authView = _AuthView.register),
        onNavigateToForgotPassword: () =>
            setState(() => _authView = _AuthView.forgotPassword),
      );
    }

    return MaterialApp(
      title: 'PetReady',
      scaffoldMessengerKey: _messengerKey,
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
    required this.user,
    required this.onSignOut,
  });

  final UserAccount user;
  final VoidCallback onSignOut;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final greeting = user.fullName.isNotEmpty
        ? 'Welcome, ${user.fullName}!'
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
                          'Signed in as ${user.email}',
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                        if (user.mobile.isNotEmpty) ...[
                          const SizedBox(height: 4),
                          Text(
                            user.mobile,
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: colors.onSurfaceVariant,
                            ),
                          ),
                        ],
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
