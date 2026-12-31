import 'dart:math' as math;
import 'dart:ui';

import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import '../utils/validators.dart';
import '../widgets/pet_themed_background.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({
    super.key,
    required this.onRegisterSuccess,
    required this.onBackToLogin,
    this.onRegister,
  });

  final void Function(String fullName, String email, String mobile)
      onRegisterSuccess;
  final VoidCallback onBackToLogin;
  final Future<String?> Function(
    String fullName,
    String email,
    String mobile,
    String password,
    String confirmPassword,
  )? onRegister;

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _fullNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _mobileController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  final _emailFocusNode = FocusNode();
  final _mobileFocusNode = FocusNode();
  final _passwordFocusNode = FocusNode();
  final _confirmPasswordFocusNode = FocusNode();

  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  bool _isSubmitting = false;
  bool _hasAttemptedSubmit = false;
  String _passwordDraft = '';
  String? _authError;

  @override
  void dispose() {
    _fullNameController.dispose();
    _emailController.dispose();
    _mobileController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _emailFocusNode.dispose();
    _mobileFocusNode.dispose();
    _passwordFocusNode.dispose();
    _confirmPasswordFocusNode.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    setState(() {
      _hasAttemptedSubmit = true;
      _authError = null;
    });

    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    final fullName = _fullNameController.text.trim();
    final email = _emailController.text.trim();
    final mobile = _mobileController.text.trim();
    final password = _passwordController.text;
    final confirmPassword = _confirmPasswordController.text;

    setState(() => _isSubmitting = true);
    if (widget.onRegister != null) {
      final error = await widget.onRegister!(
        fullName,
        email,
        mobile,
        password,
        confirmPassword,
      );
      if (!mounted) {
        return;
      }
      setState(() => _isSubmitting = false);
      if (error != null) {
        setState(() => _authError = error);
        return;
      }
    } else {
      await Future<void>.delayed(const Duration(milliseconds: 550));
      if (!mounted) {
        return;
      }
      setState(() => _isSubmitting = false);
    }

    widget.onRegisterSuccess(fullName, email, mobile);
  }

  void _clearAuthError() {
    if (_authError != null) {
      setState(() => _authError = null);
    }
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
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 56),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: math.max(0.0, constraints.maxHeight - 76),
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
                                child: AutofillGroup(
                                  child: Form(
                                    key: _formKey,
                                    autovalidateMode: _hasAttemptedSubmit
                                        ? AutovalidateMode.onUserInteraction
                                        : AutovalidateMode.disabled,
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.stretch,
                                      children: [
                                        Row(
                                          children: [
                                            IconButton(
                                              tooltip: 'Back to sign in',
                                              onPressed: widget.onBackToLogin,
                                              icon: const Icon(
                                                Icons.arrow_back_rounded,
                                              ),
                                              visualDensity:
                                                  VisualDensity.compact,
                                            ),
                                            const SizedBox(width: 4),
                                            Expanded(
                                              child: Text(
                                                'Create account',
                                                style: theme
                                                    .textTheme
                                                    .headlineSmall
                                                    ?.copyWith(
                                                      fontWeight:
                                                          FontWeight.w800,
                                                    ),
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          'Join PetReady to track your pet\'s health and daily care.',
                                          style: theme.textTheme.bodyMedium
                                              ?.copyWith(
                                                color: colors.onSurfaceVariant,
                                              ),
                                        ),
                                        const SizedBox(height: 20),
                                        TextFormField(
                                          key: const Key('full_name_field'),
                                          controller: _fullNameController,
                                          keyboardType: TextInputType.name,
                                          textInputAction: TextInputAction.next,
                                          textCapitalization:
                                              TextCapitalization.words,
                                          autofillHints: const [
                                            AutofillHints.name,
                                          ],
                                          validator:
                                              Validators.validateFullName,
                                          onChanged: (_) => _clearAuthError(),
                                          onFieldSubmitted: (_) {
                                            _emailFocusNode.requestFocus();
                                          },
                                          decoration: const InputDecoration(
                                            labelText: 'Full name',
                                            hintText: 'Maya Krishnan',
                                            prefixIcon: Icon(
                                              Icons.person_outline_rounded,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(height: 14),
                                        TextFormField(
                                          key: const Key(
                                            'register_email_field',
                                          ),
                                          controller: _emailController,
                                          focusNode: _emailFocusNode,
                                          keyboardType:
                                              TextInputType.emailAddress,
                                          textInputAction: TextInputAction.next,
                                          textCapitalization:
                                              TextCapitalization.none,
                                          autocorrect: false,
                                          enableSuggestions: false,
                                          autofillHints: const [
                                            AutofillHints.email,
                                          ],
                                          validator: Validators.validateEmail,
                                          onChanged: (_) => _clearAuthError(),
                                          onFieldSubmitted: (_) {
                                            _mobileFocusNode.requestFocus();
                                          },
                                          decoration: const InputDecoration(
                                            labelText: 'Email address',
                                            hintText: 'you@petready.app',
                                            prefixIcon: Icon(
                                              Icons.email_outlined,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(height: 14),
                                        TextFormField(
                                          key: const Key('mobile_field'),
                                          controller: _mobileController,
                                          focusNode: _mobileFocusNode,
                                          keyboardType: TextInputType.phone,
                                          textInputAction: TextInputAction.next,
                                          autofillHints: const [
                                            AutofillHints.telephoneNumber,
                                          ],
                                          validator:
                                              Validators.validateMobileNumber,
                                          onChanged: (_) => _clearAuthError(),
                                          onFieldSubmitted: (_) {
                                            _passwordFocusNode.requestFocus();
                                          },
                                          decoration: const InputDecoration(
                                            labelText: 'Mobile number',
                                            hintText: '+91 98765 43210',
                                            prefixIcon: Icon(
                                              Icons.phone_outlined,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(height: 14),
                                        TextFormField(
                                          key: const Key(
                                            'register_password_field',
                                          ),
                                          controller: _passwordController,
                                          focusNode: _passwordFocusNode,
                                          obscureText: _obscurePassword,
                                          textInputAction: TextInputAction.next,
                                          autocorrect: false,
                                          enableSuggestions: false,
                                          autofillHints: const [
                                            AutofillHints.newPassword,
                                          ],
                                          validator:
                                              Validators.validatePassword,
                                          onChanged: (value) {
                                            setState(() {
                                              _passwordDraft = value;
                                              _authError = null;
                                            });
                                          },
                                          onFieldSubmitted: (_) {
                                            _confirmPasswordFocusNode
                                                .requestFocus();
                                          },
                                          decoration: InputDecoration(
                                            labelText: 'Password',
                                            hintText: 'Create a strong password',
                                            prefixIcon: const Icon(
                                              Icons.lock_outline_rounded,
                                            ),
                                            suffixIcon: IconButton(
                                              key: const Key(
                                                'register_password_toggle',
                                              ),
                                              tooltip: _obscurePassword
                                                  ? 'Show password'
                                                  : 'Hide password',
                                              onPressed: () {
                                                setState(
                                                  () => _obscurePassword =
                                                      !_obscurePassword,
                                                );
                                              },
                                              icon: Icon(
                                                _obscurePassword
                                                    ? Icons.visibility_outlined
                                                    : Icons
                                                          .visibility_off_outlined,
                                              ),
                                            ),
                                          ),
                                        ),
                                        if (_passwordDraft.isNotEmpty) ...[
                                          const SizedBox(height: 10),
                                          _PasswordRuleChips(
                                            password: _passwordDraft,
                                          ),
                                        ],
                                        const SizedBox(height: 14),
                                        TextFormField(
                                          key: const Key(
                                            'confirm_password_field',
                                          ),
                                          controller:
                                              _confirmPasswordController,
                                          focusNode: _confirmPasswordFocusNode,
                                          obscureText: _obscureConfirmPassword,
                                          textInputAction: TextInputAction.done,
                                          autocorrect: false,
                                          enableSuggestions: false,
                                          autofillHints: const [
                                            AutofillHints.newPassword,
                                          ],
                                          validator: (value) =>
                                              Validators.validateConfirmPassword(
                                                value,
                                                _passwordController.text,
                                              ),
                                          onChanged: (_) => _clearAuthError(),
                                          onFieldSubmitted: (_) {
                                            if (!_isSubmitting) {
                                              _submit();
                                            }
                                          },
                                          decoration: InputDecoration(
                                            labelText: 'Confirm password',
                                            hintText: 'Re-enter your password',
                                            prefixIcon: const Icon(
                                              Icons.verified_user_outlined,
                                            ),
                                            suffixIcon: IconButton(
                                              key: const Key(
                                                'confirm_password_toggle',
                                              ),
                                              tooltip: _obscureConfirmPassword
                                                  ? 'Show confirm password'
                                                  : 'Hide confirm password',
                                              onPressed: () {
                                                setState(
                                                  () =>
                                                      _obscureConfirmPassword =
                                                          !_obscureConfirmPassword,
                                                );
                                              },
                                              icon: Icon(
                                                _obscureConfirmPassword
                                                    ? Icons.visibility_outlined
                                                    : Icons
                                                          .visibility_off_outlined,
                                              ),
                                            ),
                                          ),
                                        ),
                                        if (_authError != null) ...[
                                          const SizedBox(height: 16),
                                          _RegisterErrorBanner(
                                            message: _authError!,
                                          ),
                                        ],
                                        const SizedBox(height: 22),
                                        FilledButton(
                                          key: const Key(
                                            'create_account_button',
                                          ),
                                          onPressed: _isSubmitting
                                              ? null
                                              : _submit,
                                          child: _isSubmitting
                                              ? const SizedBox(
                                                  width: 22,
                                                  height: 22,
                                                  child: CircularProgressIndicator(
                                                    strokeWidth: 2.5,
                                                    color: Colors.white,
                                                  ),
                                                )
                                              : const Row(
                                                  mainAxisAlignment:
                                                      MainAxisAlignment.center,
                                                  children: [
                                                    Text('Create Account'),
                                                    SizedBox(width: 8),
                                                    Icon(
                                                      Icons
                                                          .arrow_forward_rounded,
                                                      size: 18,
                                                    ),
                                                  ],
                                                ),
                                        ),
                                        const SizedBox(height: 14),
                                        Wrap(
                                          alignment: WrapAlignment.center,
                                          crossAxisAlignment:
                                              WrapCrossAlignment.center,
                                          children: [
                                            Text(
                                              'Already have an account?',
                                              style: theme.textTheme.bodyMedium
                                                  ?.copyWith(
                                                    color:
                                                        colors.onSurfaceVariant,
                                                  ),
                                            ),
                                            TextButton(
                                              key: const Key(
                                                'back_to_login_button',
                                              ),
                                              onPressed: widget.onBackToLogin,
                                              child: const Text('Sign in'),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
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
            Icons.pets_rounded,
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

class _RegisterErrorBanner extends StatelessWidget {
  const _RegisterErrorBanner({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Semantics(
      liveRegion: true,
      child: Container(
        key: const Key('register_error_banner'),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: colors.errorContainer.withValues(alpha: 0.90),
          borderRadius: const BorderRadius.all(Radius.circular(14)),
          border: Border.all(
            color: colors.error.withValues(alpha: 0.45),
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              Icons.error_outline_rounded,
              color: colors.onErrorContainer,
              size: 20,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                message,
                style: TextStyle(
                  color: colors.onErrorContainer,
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
        _RuleChip(
          label: '8+ chars',
          met: Validators.hasMinLength(password),
        ),
        _RuleChip(
          label: 'Letter',
          met: Validators.hasLetter(password),
        ),
        _RuleChip(
          label: 'Number',
          met: Validators.hasDigit(password),
        ),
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
