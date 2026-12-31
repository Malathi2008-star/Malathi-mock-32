import 'dart:math' as math;
import 'dart:ui';

import 'package:material_ui/material_ui.dart';

import '../services/auth_service.dart';
import '../theme/app_theme.dart';
import '../utils/validators.dart';
import '../widgets/pet_themed_background.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({
    super.key,
    required this.onRequestCode,
    required this.onVerifyCode,
    required this.onResetPassword,
    required this.onBackToLogin,
    required this.onResetComplete,
    this.initialEmail,
  });

  final Future<ResetCodeResult> Function(String email) onRequestCode;
  final Future<String?> Function(String email, String code) onVerifyCode;
  final Future<String?> Function(
    String email,
    String code,
    String newPassword,
    String confirmPassword,
  ) onResetPassword;
  final VoidCallback onBackToLogin;
  final void Function(String email) onResetComplete;
  final String? initialEmail;

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _emailFormKey = GlobalKey<FormState>();
  final _codeFormKey = GlobalKey<FormState>();
  final _passwordFormKey = GlobalKey<FormState>();

  final _emailController = TextEditingController();
  final _codeController = TextEditingController();
  final _newPasswordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  final _confirmFocusNode = FocusNode();

  int _step = 0; // 0 = email, 1 = verify code, 2 = new password
  bool _isBusy = false;
  bool _obscureNewPassword = true;
  bool _obscureConfirmPassword = true;
  bool _attemptedEmail = false;
  bool _attemptedCode = false;
  bool _attemptedPassword = false;

  String _passwordDraft = '';
  String? _demoCode;
  String? _errorMessage;
  String? _infoMessage;

  @override
  void initState() {
    super.initState();
    final initial = widget.initialEmail?.trim();
    if (initial != null && initial.isNotEmpty) {
      _emailController.text = initial;
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    _codeController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    _confirmFocusNode.dispose();
    super.dispose();
  }

  void _clearFeedback() {
    if (_errorMessage != null || _infoMessage != null) {
      setState(() {
        _errorMessage = null;
        _infoMessage = null;
      });
    }
  }

  void _handleBack() {
    if (_isBusy) {
      return;
    }
    if (_step == 0) {
      widget.onBackToLogin();
      return;
    }
    setState(() {
      _step -= 1;
      _errorMessage = null;
      _infoMessage = null;
    });
  }

  Future<void> _sendVerificationCode({bool isResend = false}) async {
    FocusScope.of(context).unfocus();
    setState(() {
      if (!isResend) {
        _attemptedEmail = true;
      }
      _errorMessage = null;
      _infoMessage = null;
    });

    if (!isResend && !(_emailFormKey.currentState?.validate() ?? false)) {
      return;
    }

    final email = _emailController.text.trim();
    setState(() => _isBusy = true);
    final result = await widget.onRequestCode(email);
    if (!mounted) {
      return;
    }
    setState(() => _isBusy = false);

    if (!result.success) {
      setState(
        () => _errorMessage = result.errorMessage ??
            'Unable to send verification code. Please try again.',
      );
      return;
    }

    setState(() {
      _demoCode = result.demoCode;
      _codeController.clear();
      _attemptedCode = false;
      _step = 1;
      _infoMessage = isResend
          ? 'A new 6-digit verification code has been generated.'
          : 'Verification code generated. Expires in 10 minutes.';
    });
  }

  Future<void> _verifyCode() async {
    FocusScope.of(context).unfocus();
    setState(() {
      _attemptedCode = true;
      _errorMessage = null;
      _infoMessage = null;
    });

    if (!(_codeFormKey.currentState?.validate() ?? false)) {
      return;
    }

    final email = _emailController.text.trim();
    final code = _codeController.text.trim();

    setState(() => _isBusy = true);
    final error = await widget.onVerifyCode(email, code);
    if (!mounted) {
      return;
    }
    setState(() => _isBusy = false);

    if (error != null) {
      setState(() => _errorMessage = error);
      return;
    }

    setState(() {
      _step = 2;
      _attemptedPassword = false;
      _infoMessage = 'Code verified. Choose a new password for your account.';
    });
  }

  Future<void> _submitNewPassword() async {
    FocusScope.of(context).unfocus();
    setState(() {
      _attemptedPassword = true;
      _errorMessage = null;
      _infoMessage = null;
    });

    if (!(_passwordFormKey.currentState?.validate() ?? false)) {
      return;
    }

    final email = _emailController.text.trim();
    final code = _codeController.text.trim();
    final newPassword = _newPasswordController.text;
    final confirmPassword = _confirmPasswordController.text;

    setState(() => _isBusy = true);
    final error = await widget.onResetPassword(
      email,
      code,
      newPassword,
      confirmPassword,
    );
    if (!mounted) {
      return;
    }
    setState(() => _isBusy = false);

    if (error != null) {
      setState(() => _errorMessage = error);
      return;
    }

    widget.onResetComplete(email);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    final cardColor = isDark
        ? const Color(0xFF211B18).withValues(alpha: 0.86)
        : Colors.white.withValues(alpha: 0.88);
    final cardBorderColor = isDark
        ? Colors.white.withValues(alpha: 0.14)
        : Colors.white.withValues(alpha: 0.78);

    return Scaffold(
      body: PetThemedBackground(
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              return SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 64),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: math.max(0.0, constraints.maxHeight - 84),
                  ),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 440),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          _buildBrandHeader(theme, isDark),
                          const SizedBox(height: 18),
                          ClipRRect(
                            borderRadius: const BorderRadius.all(
                              Radius.circular(28),
                            ),
                            child: BackdropFilter(
                              filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
                              child: Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(24),
                                decoration: BoxDecoration(
                                  color: cardColor,
                                  borderRadius: const BorderRadius.all(
                                    Radius.circular(28),
                                  ),
                                  border: Border.all(
                                    color: cardBorderColor,
                                    width: 1.2,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withValues(
                                        alpha: isDark ? 0.34 : 0.10,
                                      ),
                                      blurRadius: 28,
                                      offset: const Offset(0, 14),
                                    ),
                                  ],
                                ),
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    Row(
                                      children: [
                                        IconButton(
                                          key: const Key('reset_back_button'),
                                          tooltip: _step == 0
                                              ? 'Back to sign in'
                                              : 'Previous step',
                                          onPressed: _handleBack,
                                          icon: const Icon(
                                            Icons.arrow_back_rounded,
                                          ),
                                          visualDensity: VisualDensity.compact,
                                        ),
                                        const SizedBox(width: 4),
                                        Expanded(
                                          child: Text(
                                            'Reset password',
                                            style: theme
                                                .textTheme
                                                .headlineSmall
                                                ?.copyWith(
                                                  fontWeight: FontWeight.w800,
                                                ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 12),
                                    _StepIndicator(currentStep: _step),
                                    const SizedBox(height: 18),
                                    if (_step == 0)
                                      _buildEmailStep(theme, colors),
                                    if (_step == 1)
                                      _buildCodeStep(theme, colors),
                                    if (_step == 2)
                                      _buildNewPasswordStep(theme, colors),
                                    const SizedBox(height: 14),
                                    Center(
                                      child: TextButton(
                                        key: const Key(
                                          'reset_back_to_login_button',
                                        ),
                                        onPressed: _isBusy
                                            ? null
                                            : widget.onBackToLogin,
                                        child: const Text('Back to sign in'),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildEmailStep(ThemeData theme, ColorScheme colors) {
    return Form(
      key: _emailFormKey,
      autovalidateMode: _attemptedEmail
          ? AutovalidateMode.onUserInteraction
          : AutovalidateMode.disabled,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Enter the email linked to your PetReady account to generate a 6-digit verification code.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 18),
          TextFormField(
            key: const Key('reset_email_field'),
            controller: _emailController,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.done,
            autocorrect: false,
            enableSuggestions: false,
            validator: Validators.validateEmail,
            onChanged: (_) => _clearFeedback(),
            onFieldSubmitted: (_) {
              if (!_isBusy) {
                _sendVerificationCode();
              }
            },
            decoration: const InputDecoration(
              labelText: 'Email address',
              hintText: 'you@petready.app',
              prefixIcon: Icon(Icons.email_outlined),
            ),
          ),
          if (_errorMessage != null) ...[
            const SizedBox(height: 14),
            _StatusBanner(
              key: const Key('reset_error_banner'),
              message: _errorMessage!,
              isError: true,
            ),
          ],
          const SizedBox(height: 20),
          FilledButton(
            key: const Key('send_reset_code_button'),
            onPressed: _isBusy ? null : () => _sendVerificationCode(),
            child: _isBusy
                ? const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      color: Colors.white,
                    ),
                  )
                : const Text('Send verification code'),
          ),
        ],
      ),
    );
  }

  Widget _buildCodeStep(ThemeData theme, ColorScheme colors) {
    return Form(
      key: _codeFormKey,
      autovalidateMode: _attemptedCode
          ? AutovalidateMode.onUserInteraction
          : AutovalidateMode.disabled,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Enter the 6-digit code for ${_emailController.text.trim()}.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
          if (_demoCode != null) ...[
            const SizedBox(height: 12),
            Container(
              key: const Key('demo_reset_code_banner'),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: AppTheme.secondaryTeal.withValues(alpha: 0.12),
                borderRadius: const BorderRadius.all(Radius.circular(14)),
                border: Border.all(
                  color: AppTheme.secondaryTeal.withValues(alpha: 0.35),
                ),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.verified_user_outlined,
                    size: 18,
                    color: AppTheme.secondaryTeal,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Local demo code: $_demoCode (expires in 10 min)',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.secondaryTeal,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 16),
          TextFormField(
            key: const Key('reset_otp_field'),
            controller: _codeController,
            keyboardType: TextInputType.number,
            textInputAction: TextInputAction.done,
            maxLength: 6,
            validator: Validators.validateResetCode,
            onChanged: (_) => _clearFeedback(),
            onFieldSubmitted: (_) {
              if (!_isBusy) {
                _verifyCode();
              }
            },
            decoration: const InputDecoration(
              labelText: '6-digit verification code',
              hintText: '123456',
              counterText: '',
              prefixIcon: Icon(Icons.pin_outlined),
            ),
          ),
          if (_infoMessage != null) ...[
            const SizedBox(height: 10),
            _StatusBanner(
              message: _infoMessage!,
              isError: false,
            ),
          ],
          if (_errorMessage != null) ...[
            const SizedBox(height: 12),
            _StatusBanner(
              key: const Key('reset_error_banner'),
              message: _errorMessage!,
              isError: true,
            ),
          ],
          const SizedBox(height: 18),
          FilledButton(
            key: const Key('verify_reset_code_button'),
            onPressed: _isBusy ? null : _verifyCode,
            child: _isBusy
                ? const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      color: Colors.white,
                    ),
                  )
                : const Text('Verify code'),
          ),
          const SizedBox(height: 6),
          TextButton(
            key: const Key('resend_reset_code_button'),
            onPressed:
                _isBusy ? null : () => _sendVerificationCode(isResend: true),
            child: const Text('Resend verification code'),
          ),
        ],
      ),
    );
  }

  Widget _buildNewPasswordStep(ThemeData theme, ColorScheme colors) {
    return Form(
      key: _passwordFormKey,
      autovalidateMode: _attemptedPassword
          ? AutovalidateMode.onUserInteraction
          : AutovalidateMode.disabled,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_infoMessage != null) ...[
            _StatusBanner(
              message: _infoMessage!,
              isError: false,
            ),
            const SizedBox(height: 14),
          ],
          TextFormField(
            key: const Key('new_password_field'),
            controller: _newPasswordController,
            obscureText: _obscureNewPassword,
            textInputAction: TextInputAction.next,
            autocorrect: false,
            enableSuggestions: false,
            validator: Validators.validatePassword,
            onChanged: (value) {
              setState(() {
                _passwordDraft = value;
                _errorMessage = null;
              });
            },
            onFieldSubmitted: (_) => _confirmFocusNode.requestFocus(),
            decoration: InputDecoration(
              labelText: 'New password',
              hintText: 'Create a strong password',
              prefixIcon: const Icon(Icons.lock_reset_rounded),
              suffixIcon: IconButton(
                key: const Key('new_password_toggle'),
                tooltip: _obscureNewPassword ? 'Show password' : 'Hide password',
                onPressed: () {
                  setState(() => _obscureNewPassword = !_obscureNewPassword);
                },
                icon: Icon(
                  _obscureNewPassword
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                ),
              ),
            ),
          ),
          if (_passwordDraft.isNotEmpty) ...[
            const SizedBox(height: 10),
            _PasswordRuleChips(password: _passwordDraft),
          ],
          const SizedBox(height: 14),
          TextFormField(
            key: const Key('confirm_new_password_field'),
            controller: _confirmPasswordController,
            focusNode: _confirmFocusNode,
            obscureText: _obscureConfirmPassword,
            textInputAction: TextInputAction.done,
            autocorrect: false,
            enableSuggestions: false,
            validator: (value) => Validators.validateConfirmPassword(
              value,
              _newPasswordController.text,
            ),
            onChanged: (_) => _clearFeedback(),
            onFieldSubmitted: (_) {
              if (!_isBusy) {
                _submitNewPassword();
              }
            },
            decoration: InputDecoration(
              labelText: 'Confirm new password',
              hintText: 'Re-enter your new password',
              prefixIcon: const Icon(Icons.verified_user_outlined),
              suffixIcon: IconButton(
                key: const Key('confirm_new_password_toggle'),
                tooltip: _obscureConfirmPassword
                    ? 'Show confirm password'
                    : 'Hide confirm password',
                onPressed: () {
                  setState(
                    () => _obscureConfirmPassword = !_obscureConfirmPassword,
                  );
                },
                icon: Icon(
                  _obscureConfirmPassword
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                ),
              ),
            ),
          ),
          if (_errorMessage != null) ...[
            const SizedBox(height: 14),
            _StatusBanner(
              key: const Key('reset_error_banner'),
              message: _errorMessage!,
              isError: true,
            ),
          ],
          const SizedBox(height: 20),
          FilledButton(
            key: const Key('confirm_password_reset_button'),
            onPressed: _isBusy ? null : _submitNewPassword,
            child: _isBusy
                ? const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      color: Colors.white,
                    ),
                  )
                : const Text('Update password'),
          ),
        ],
      ),
    );
  }

  Widget _buildBrandHeader(ThemeData theme, bool isDark) {
    return Column(
      children: [
        Container(
          width: 60,
          height: 60,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFFF08A5D), AppTheme.primaryCoral],
            ),
            boxShadow: [
              BoxShadow(
                color: AppTheme.primaryCoral.withValues(alpha: 0.36),
                blurRadius: 18,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: const Icon(
            Icons.lock_reset_rounded,
            color: Colors.white,
            size: 30,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          'PetReady',
          style: theme.textTheme.headlineMedium?.copyWith(
            fontWeight: FontWeight.w900,
            letterSpacing: -0.5,
            color: isDark ? Colors.white : const Color(0xFF2B1E18),
          ),
        ),
      ],
    );
  }
}

class _StepIndicator extends StatelessWidget {
  const _StepIndicator({required this.currentStep});

  final int currentStep;

  static const _labels = ['Email', 'Verify', 'New password'];

  @override
  Widget build(BuildContext context) {
    return Row(
      children: List.generate(_labels.length * 2 - 1, (index) {
        if (index.isOdd) {
          final completed = index ~/ 2 < currentStep;
          return Expanded(
            child: Container(
              height: 2,
              margin: const EdgeInsets.symmetric(horizontal: 6),
              color: completed
                  ? AppTheme.secondaryTeal
                  : Theme.of(context).colorScheme.outlineVariant,
            ),
          );
        }

        final stepIndex = index ~/ 2;
        final isActive = stepIndex == currentStep;
        final isDone = stepIndex < currentStep;
        final bg = isDone
            ? AppTheme.secondaryTeal
            : isActive
                ? AppTheme.primaryCoral
                : Theme.of(context).colorScheme.surfaceContainerHighest;
        final fg = (isDone || isActive)
            ? Colors.white
            : Theme.of(context).colorScheme.onSurfaceVariant;

        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircleAvatar(
              radius: 13,
              backgroundColor: bg,
              child: isDone
                  ? const Icon(Icons.check_rounded, size: 15, color: Colors.white)
                  : Text(
                      '${stepIndex + 1}',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: fg,
                      ),
                    ),
            ),
            const SizedBox(height: 4),
            Text(
              _labels[stepIndex],
              style: TextStyle(
                fontSize: 11,
                fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
                color: isActive
                    ? AppTheme.primaryCoral
                    : Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        );
      }),
    );
  }
}

class _StatusBanner extends StatelessWidget {
  const _StatusBanner({
    super.key,
    required this.message,
    required this.isError,
  });

  final String message;
  final bool isError;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final bg = isError
        ? colors.errorContainer.withValues(alpha: 0.90)
        : AppTheme.secondaryTeal.withValues(alpha: 0.12);
    final border = isError
        ? colors.error.withValues(alpha: 0.45)
        : AppTheme.secondaryTeal.withValues(alpha: 0.35);
    final fg = isError ? colors.onErrorContainer : AppTheme.secondaryTeal;

    return Semantics(
      liveRegion: true,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: const BorderRadius.all(Radius.circular(14)),
          border: Border.all(color: border),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              isError
                  ? Icons.error_outline_rounded
                  : Icons.check_circle_outline_rounded,
              color: fg,
              size: 19,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                message,
                style: TextStyle(
                  color: fg,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PasswordRuleChips extends StatelessWidget {
  const _PasswordRuleChips({required this.password});

  final String password;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 6,
      children: [
        _RuleChip(label: '8+ chars', met: Validators.hasMinLength(password)),
        _RuleChip(label: 'Letter', met: Validators.hasLetter(password)),
        _RuleChip(label: 'Number', met: Validators.hasDigit(password)),
      ],
    );
  }
}

class _RuleChip extends StatelessWidget {
  const _RuleChip({
    required this.label,
    required this.met,
  });

  final String label;
  final bool met;

  @override
  Widget build(BuildContext context) {
    final color = met
        ? AppTheme.secondaryTeal
        : Theme.of(context).colorScheme.onSurfaceVariant;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: met
            ? AppTheme.secondaryTeal.withValues(alpha: 0.14)
            : Theme.of(context).colorScheme.surfaceContainerHighest.withValues(
                alpha: 0.55,
              ),
        borderRadius: const BorderRadius.all(Radius.circular(20)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            met ? Icons.check_circle_rounded : Icons.circle_outlined,
            size: 14,
            color: color,
          ),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
