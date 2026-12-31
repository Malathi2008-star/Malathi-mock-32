import 'package:material_ui/material_ui.dart';

import 'models/user_account.dart';
import 'screens/dashboard_screen.dart';
import 'screens/forgot_password_screen.dart';
import 'screens/login_screen.dart';
import 'screens/register_screen.dart';
import 'services/auth_service.dart';
import 'services/pet_service.dart';
import 'theme/app_theme.dart';

class PetReadyApp extends StatefulWidget {
  const PetReadyApp({
    super.key,
    this.authService,
    this.petService,
  });

  final AuthService? authService;
  final PetService? petService;

  @override
  State<PetReadyApp> createState() => _PetReadyAppState();
}

enum _AuthView { login, register, forgotPassword }

class _PetReadyAppState extends State<PetReadyApp> {
  final ThemeMode _themeMode = ThemeMode.system;
  final GlobalKey<ScaffoldMessengerState> _messengerKey =
      GlobalKey<ScaffoldMessengerState>();
  final GlobalKey<NavigatorState> _navigatorKey = GlobalKey<NavigatorState>();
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

  void _handleProfileUpdated(UserAccount updatedUser) {
    setState(() {
      _currentUser = updatedUser;
      _rememberedEmail = updatedUser.email;
    });
  }

  Future<void> _handleSignOut({bool clearRememberedEmail = false}) async {
    await _authService.logout(clearRememberedEmail: clearRememberedEmail);
    if (!mounted) {
      return;
    }
    _navigatorKey.currentState?.popUntil((route) => route.isFirst);
    setState(() {
      _currentUser = null;
      if (clearRememberedEmail) {
        _rememberedEmail = null;
      }
      _authView = _AuthView.login;
    });
    _messengerKey.currentState
      ?..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            clearRememberedEmail
                ? 'Signed out securely and cleared saved email.'
                : 'Signed out securely.',
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final Widget activeScreen;
    if (_currentUser != null) {
      activeScreen = KeyedSubtree(
        key: ValueKey<String>('dashboard_${_currentUser!.email}'),
        child: DashboardScreen(
          user: _currentUser!,
          petService: widget.petService,
          authService: _authService,
          onProfileUpdated: _handleProfileUpdated,
          onSignOut: () => _handleSignOut(),
          onSignOutAndForgetDevice: () =>
              _handleSignOut(clearRememberedEmail: true),
        ),
      );
    } else if (_authView == _AuthView.register) {
      activeScreen = KeyedSubtree(
        key: const ValueKey<String>('auth_register'),
        child: RegisterScreen(
          onRegister: _registerUser,
          onRegisterSuccess: _handleRegisterSuccess,
          onBackToLogin: () => setState(() => _authView = _AuthView.login),
        ),
      );
    } else if (_authView == _AuthView.forgotPassword) {
      activeScreen = KeyedSubtree(
        key: const ValueKey<String>('auth_forgot_password'),
        child: ForgotPasswordScreen(
          initialEmail: _rememberedEmail,
          onRequestCode: _initiatePasswordReset,
          onVerifyCode: _verifyResetCode,
          onResetPassword: _resetPasswordWithCode,
          onBackToLogin: () => setState(() => _authView = _AuthView.login),
          onResetComplete: _handleResetComplete,
        ),
      );
    } else {
      activeScreen = KeyedSubtree(
        key: const ValueKey<String>('auth_login'),
        child: LoginScreen(
          initialEmail: _rememberedEmail,
          onAuthenticate: _authenticateUser,
          onResetPassword: _resetPassword,
          onLoginSuccess: _handleLoginSuccess,
          onNavigateToRegister: () =>
              setState(() => _authView = _AuthView.register),
          onNavigateToForgotPassword: () =>
              setState(() => _authView = _AuthView.forgotPassword),
        ),
      );
    }

    return MaterialApp(
      title: 'PetReady',
      navigatorKey: _navigatorKey,
      scaffoldMessengerKey: _messengerKey,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: _themeMode,
      home: AnimatedSwitcher(
        duration: const Duration(milliseconds: 280),
        switchInCurve: Curves.easeOutCubic,
        switchOutCurve: Curves.easeInCubic,
        transitionBuilder: (child, animation) {
          final offsetAnimation = Tween<Offset>(
            begin: const Offset(0.03, 0),
            end: Offset.zero,
          ).animate(animation);
          return FadeTransition(
            opacity: animation,
            child: SlideTransition(
              position: offsetAnimation,
              child: child,
            ),
          );
        },
        child: activeScreen,
      ),
    );
  }
}
