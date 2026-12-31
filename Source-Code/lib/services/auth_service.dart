import 'dart:convert';
import 'dart:math';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/user_account.dart';
import '../utils/validators.dart';

class AuthResult {
  const AuthResult._({
    required this.success,
    this.user,
    this.errorMessage,
  });

  factory AuthResult.ok(UserAccount user) => AuthResult._(
        success: true,
        user: user,
      );

  factory AuthResult.failure(String message) => AuthResult._(
        success: false,
        errorMessage: message,
      );

  final bool success;
  final UserAccount? user;
  final String? errorMessage;
}

class ResetCodeResult {
  const ResetCodeResult._({
    required this.success,
    this.demoCode,
    this.expiresAt,
    this.errorMessage,
  });

  factory ResetCodeResult.ok({
    required String demoCode,
    required DateTime expiresAt,
  }) =>
      ResetCodeResult._(
        success: true,
        demoCode: demoCode,
        expiresAt: expiresAt,
      );

  factory ResetCodeResult.failure(String message) => ResetCodeResult._(
        success: false,
        errorMessage: message,
      );

  final bool success;
  final String? demoCode;
  final DateTime? expiresAt;
  final String? errorMessage;
}

/// Offline-first local authentication service backed by [SharedPreferences].
///
/// Stores registered accounts with random per-user salts and stretched digests.
/// Intended for local prototype persistence; pair with a server-side auth API
/// before shipping production multi-user credentials.
class AuthService {
  static const String _usersKey = 'petready_users_v1';
  static const String _activeEmailKey = 'petready_active_email_v1';
  static const String _rememberedEmailKey = 'petready_remembered_email_v1';
  static const String _resetChallengesKey = 'petready_reset_challenges_v1';
  static const Duration _resetCodeTtl = Duration(minutes: 10);
  static const int _maxResetAttempts = 5;
  static final RegExp _phoneFormatting = RegExp(r'[\s\-()]');

  Future<SharedPreferences> _prefs() => SharedPreferences.getInstance();

  Future<UserAccount?> loadActiveSession() async {
    final prefs = await _prefs();
    final activeEmail = prefs.getString(_activeEmailKey);
    if (activeEmail == null || activeEmail.isEmpty) {
      return null;
    }
    final users = _readUsers(prefs);
    return _findByEmail(users, activeEmail);
  }

  Future<String?> loadRememberedEmail() async {
    final prefs = await _prefs();
    return prefs.getString(_rememberedEmailKey);
  }

  Future<AuthResult> register({
    required String fullName,
    required String email,
    required String mobile,
    required String password,
    required String confirmPassword,
  }) async {
    final nameError = Validators.validateFullName(fullName);
    if (nameError != null) {
      return AuthResult.failure(nameError);
    }

    final emailError = Validators.validateEmail(email);
    if (emailError != null) {
      return AuthResult.failure(emailError);
    }

    final mobileError = Validators.validateMobileNumber(mobile);
    if (mobileError != null) {
      return AuthResult.failure(mobileError);
    }

    final passwordError = Validators.validatePassword(password);
    if (passwordError != null) {
      return AuthResult.failure(passwordError);
    }

    final confirmError = Validators.validateConfirmPassword(
      confirmPassword,
      password,
    );
    if (confirmError != null) {
      return AuthResult.failure(confirmError);
    }

    final normalizedEmail = _normalizeEmail(email);
    final normalizedMobile = _normalizeMobile(mobile);
    final prefs = await _prefs();
    final users = _readUsers(prefs);

    if (_findByEmail(users, normalizedEmail) != null) {
      return AuthResult.failure(
        'An account with this email already exists. Please sign in instead.',
      );
    }

    final duplicateMobile = users.any(
      (user) => _normalizeMobile(user.mobile) == normalizedMobile,
    );
    if (duplicateMobile) {
      return AuthResult.failure(
        'This mobile number is already registered to another account.',
      );
    }

    final salt = _generateSalt();
    final digest = _computeDigest(password, salt);
    final account = UserAccount(
      fullName: fullName.trim(),
      email: normalizedEmail,
      mobile: mobile.trim(),
      passwordSalt: salt,
      passwordDigest: digest,
      createdAtIso: DateTime.now().toUtc().toIso8601String(),
    );

    users.add(account);
    await _saveUsers(prefs, users);
    await prefs.setString(_activeEmailKey, account.email);
    await prefs.setString(_rememberedEmailKey, account.email);

    return AuthResult.ok(account);
  }

  Future<AuthResult> login({
    required String email,
    required String password,
    bool rememberMe = true,
  }) async {
    final emailError = Validators.validateEmail(email);
    if (emailError != null) {
      return AuthResult.failure(emailError);
    }

    if (password.isEmpty) {
      return AuthResult.failure('Please enter your password.');
    }

    final normalizedEmail = _normalizeEmail(email);
    final prefs = await _prefs();
    final users = _readUsers(prefs);
    final user = _findByEmail(users, normalizedEmail);

    if (user == null) {
      return AuthResult.failure(
        'No account found with this email. Please create an account first.',
      );
    }

    final expectedDigest = _computeDigest(password, user.passwordSalt);
    if (!_constantTimeEquals(user.passwordDigest, expectedDigest)) {
      return AuthResult.failure(
        'Incorrect password. Please check and try again.',
      );
    }

    if (rememberMe) {
      await prefs.setString(_activeEmailKey, user.email);
      await prefs.setString(_rememberedEmailKey, user.email);
    } else {
      await prefs.remove(_activeEmailKey);
      await prefs.remove(_rememberedEmailKey);
    }

    return AuthResult.ok(user);
  }

  Future<AuthResult> requestPasswordReset(String email) async {
    final emailError = Validators.validateEmail(email);
    if (emailError != null) {
      return AuthResult.failure(emailError);
    }

    final normalizedEmail = _normalizeEmail(email);
    final prefs = await _prefs();
    final users = _readUsers(prefs);
    final user = _findByEmail(users, normalizedEmail);

    if (user == null) {
      return AuthResult.failure(
        'No PetReady account is registered with $normalizedEmail.',
      );
    }

    return AuthResult.ok(user);
  }

  Future<ResetCodeResult> initiatePasswordReset(String email) async {
    final emailError = Validators.validateEmail(email);
    if (emailError != null) {
      return ResetCodeResult.failure(emailError);
    }

    final normalizedEmail = _normalizeEmail(email);
    final prefs = await _prefs();
    final users = _readUsers(prefs);
    if (_findByEmail(users, normalizedEmail) == null) {
      return ResetCodeResult.failure(
        'No PetReady account is registered with $normalizedEmail.',
      );
    }

    final code = _generateResetCode();
    final salt = _generateSalt();
    final expiresAt = DateTime.now().toUtc().add(_resetCodeTtl);
    final challenges = _readResetChallenges(prefs);
    challenges[normalizedEmail] = <String, dynamic>{
      'salt': salt,
      'digest': _computeDigest(code, salt),
      'expiresAtIso': expiresAt.toIso8601String(),
      'attempts': 0,
    };
    await _saveResetChallenges(prefs, challenges);

    return ResetCodeResult.ok(
      demoCode: code,
      expiresAt: expiresAt,
    );
  }

  Future<AuthResult> verifyResetCode({
    required String email,
    required String code,
  }) async {
    final emailError = Validators.validateEmail(email);
    if (emailError != null) {
      return AuthResult.failure(emailError);
    }

    final codeError = Validators.validateResetCode(code);
    if (codeError != null) {
      return AuthResult.failure(codeError);
    }

    final normalizedEmail = _normalizeEmail(email);
    final prefs = await _prefs();
    final users = _readUsers(prefs);
    final user = _findByEmail(users, normalizedEmail);
    if (user == null) {
      return AuthResult.failure(
        'No PetReady account is registered with $normalizedEmail.',
      );
    }

    final checkError = await _checkChallenge(
      prefs: prefs,
      normalizedEmail: normalizedEmail,
      code: code.trim(),
    );
    if (checkError != null) {
      return AuthResult.failure(checkError);
    }

    return AuthResult.ok(user);
  }

  Future<AuthResult> resetPasswordWithCode({
    required String email,
    required String code,
    required String newPassword,
    required String confirmPassword,
  }) async {
    final emailError = Validators.validateEmail(email);
    if (emailError != null) {
      return AuthResult.failure(emailError);
    }

    final codeError = Validators.validateResetCode(code);
    if (codeError != null) {
      return AuthResult.failure(codeError);
    }

    final passwordError = Validators.validatePassword(newPassword);
    if (passwordError != null) {
      return AuthResult.failure(passwordError);
    }

    final confirmError = Validators.validateConfirmPassword(
      confirmPassword,
      newPassword,
    );
    if (confirmError != null) {
      return AuthResult.failure(confirmError);
    }

    final normalizedEmail = _normalizeEmail(email);
    final prefs = await _prefs();
    final users = _readUsers(prefs);
    final index = users.indexWhere(
      (user) => _normalizeEmail(user.email) == normalizedEmail,
    );
    if (index == -1) {
      return AuthResult.failure(
        'No PetReady account is registered with $normalizedEmail.',
      );
    }

    final checkError = await _checkChallenge(
      prefs: prefs,
      normalizedEmail: normalizedEmail,
      code: code.trim(),
    );
    if (checkError != null) {
      return AuthResult.failure(checkError);
    }

    final existingUser = users[index];
    final currentDigestCheck = _computeDigest(
      newPassword,
      existingUser.passwordSalt,
    );
    if (_constantTimeEquals(existingUser.passwordDigest, currentDigestCheck)) {
      return AuthResult.failure(
        'Please choose a new password different from your current password.',
      );
    }

    final newSalt = _generateSalt();
    final updatedUser = UserAccount(
      fullName: existingUser.fullName,
      email: existingUser.email,
      mobile: existingUser.mobile,
      passwordSalt: newSalt,
      passwordDigest: _computeDigest(newPassword, newSalt),
      createdAtIso: existingUser.createdAtIso,
    );

    users[index] = updatedUser;
    await _saveUsers(prefs, users);

    // Consume the single-use reset challenge and revoke any previous session.
    final challenges = _readResetChallenges(prefs);
    challenges.remove(normalizedEmail);
    await _saveResetChallenges(prefs, challenges);
    await prefs.remove(_activeEmailKey);
    await prefs.setString(_rememberedEmailKey, updatedUser.email);

    return AuthResult.ok(updatedUser);
  }

  Future<String?> _checkChallenge({
    required SharedPreferences prefs,
    required String normalizedEmail,
    required String code,
  }) async {
    final challenges = _readResetChallenges(prefs);
    final entry = challenges[normalizedEmail];
    if (entry == null) {
      return 'No active reset request found. Please request a new code.';
    }

    final expiresAtRaw = entry['expiresAtIso'] as String? ?? '';
    final expiresAt = DateTime.tryParse(expiresAtRaw);
    if (expiresAt == null || DateTime.now().toUtc().isAfter(expiresAt)) {
      challenges.remove(normalizedEmail);
      await _saveResetChallenges(prefs, challenges);
      return 'Your verification code has expired. Please request a new code.';
    }

    final attempts = entry['attempts'] as int? ?? 0;
    if (attempts >= _maxResetAttempts) {
      challenges.remove(normalizedEmail);
      await _saveResetChallenges(prefs, challenges);
      return 'Too many incorrect attempts. Please request a new code.';
    }

    final salt = entry['salt'] as String? ?? '';
    final expectedDigest = entry['digest'] as String? ?? '';
    final candidateDigest = _computeDigest(code, salt);
    if (!_constantTimeEquals(expectedDigest, candidateDigest)) {
      final updatedAttempts = attempts + 1;
      if (updatedAttempts >= _maxResetAttempts) {
        challenges.remove(normalizedEmail);
        await _saveResetChallenges(prefs, challenges);
        return 'Too many incorrect attempts. Please request a new code.';
      }
      entry['attempts'] = updatedAttempts;
      challenges[normalizedEmail] = entry;
      await _saveResetChallenges(prefs, challenges);
      final remaining = _maxResetAttempts - updatedAttempts;
      return 'Invalid verification code. $remaining attempt${remaining == 1 ? '' : 's'} remaining.';
    }

    return null;
  }

  Map<String, Map<String, dynamic>> _readResetChallenges(
    SharedPreferences prefs,
  ) {
    final raw = prefs.getString(_resetChallengesKey);
    if (raw == null || raw.isEmpty) {
      return <String, Map<String, dynamic>>{};
    }
    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      final result = <String, Map<String, dynamic>>{};
      decoded.forEach((key, value) {
        if (value is Map<String, dynamic>) {
          result[key] = Map<String, dynamic>.from(value);
        }
      });
      return result;
    } catch (_) {
      return <String, Map<String, dynamic>>{};
    }
  }

  Future<void> _saveResetChallenges(
    SharedPreferences prefs,
    Map<String, Map<String, dynamic>> challenges,
  ) async {
    await prefs.setString(_resetChallengesKey, jsonEncode(challenges));
  }

  String _generateResetCode() {
    final random = Random.secure();
    final value = random.nextInt(1000000);
    return value.toString().padLeft(6, '0');
  }

  Future<AuthResult> updateProfile({
    required String currentEmail,
    required String fullName,
    required String email,
    required String mobile,
  }) async {
    final nameError = Validators.validateFullName(fullName);
    if (nameError != null) {
      return AuthResult.failure(nameError);
    }

    final emailError = Validators.validateEmail(email);
    if (emailError != null) {
      return AuthResult.failure(emailError);
    }

    final mobileError = Validators.validateMobileNumber(mobile);
    if (mobileError != null) {
      return AuthResult.failure(mobileError);
    }

    final currentNormalized = _normalizeEmail(currentEmail);
    final newNormalizedEmail = _normalizeEmail(email);
    final newNormalizedMobile = _normalizeMobile(mobile);

    final prefs = await _prefs();
    final users = _readUsers(prefs);
    final index = users.indexWhere(
      (user) => _normalizeEmail(user.email) == currentNormalized,
    );
    if (index == -1) {
      return AuthResult.failure(
        'Could not locate your account. Please sign in again.',
      );
    }

    final emailTaken = users.asMap().entries.any(
          (entry) =>
              entry.key != index &&
              _normalizeEmail(entry.value.email) == newNormalizedEmail,
        );
    if (emailTaken) {
      return AuthResult.failure(
        'That email address is already linked to another account.',
      );
    }

    final mobileTaken = users.asMap().entries.any(
          (entry) =>
              entry.key != index &&
              _normalizeMobile(entry.value.mobile) == newNormalizedMobile,
        );
    if (mobileTaken) {
      return AuthResult.failure(
        'That mobile number is already registered to another account.',
      );
    }

    final updated = users[index].copyWith(
      fullName: fullName.trim(),
      email: newNormalizedEmail,
      mobile: mobile.trim(),
    );
    users[index] = updated;
    await _saveUsers(prefs, users);

    if (prefs.getString(_activeEmailKey) == currentNormalized) {
      await prefs.setString(_activeEmailKey, newNormalizedEmail);
    }
    if (prefs.getString(_rememberedEmailKey) == currentNormalized) {
      await prefs.setString(_rememberedEmailKey, newNormalizedEmail);
    }

    return AuthResult.ok(updated);
  }

  Future<void> logout({bool clearRememberedEmail = false}) async {
    final prefs = await _prefs();
    final activeEmail = prefs.getString(_activeEmailKey);
    await prefs.remove(_activeEmailKey);

    if (activeEmail != null && activeEmail.isNotEmpty) {
      final challenges = _readResetChallenges(prefs);
      if (challenges.remove(_normalizeEmail(activeEmail)) != null) {
        await _saveResetChallenges(prefs, challenges);
      }
    }

    if (clearRememberedEmail) {
      await prefs.remove(_rememberedEmailKey);
    }
  }

  List<UserAccount> _readUsers(SharedPreferences prefs) {
    final raw = prefs.getString(_usersKey);
    if (raw == null || raw.isEmpty) {
      return <UserAccount>[];
    }
    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded
          .whereType<Map<String, dynamic>>()
          .map(UserAccount.fromJson)
          .toList();
    } catch (_) {
      return <UserAccount>[];
    }
  }

  Future<void> _saveUsers(
    SharedPreferences prefs,
    List<UserAccount> users,
  ) async {
    final encoded = jsonEncode(users.map((user) => user.toJson()).toList());
    await prefs.setString(_usersKey, encoded);
  }

  UserAccount? _findByEmail(List<UserAccount> users, String normalizedEmail) {
    for (final user in users) {
      if (_normalizeEmail(user.email) == normalizedEmail) {
        return user;
      }
    }
    return null;
  }

  String _normalizeEmail(String email) => email.trim().toLowerCase();

  String _normalizeMobile(String mobile) =>
      mobile.trim().replaceAll(_phoneFormatting, '');

  String _generateSalt() {
    final random = Random.secure();
    final bytes = List<int>.generate(16, (_) => random.nextInt(256));
    return base64UrlEncode(bytes);
  }

  int _mul32(int a, int b) {
    final low = (a * (b & 0xffff)) & 0xffffffff;
    final high = (((a * (b >>> 16)) & 0xffff) << 16) & 0xffffffff;
    return (low + high) & 0xffffffff;
  }

  String _computeDigest(String password, String salt) {
    final bytes = utf8.encode('$salt::$password');
    var h1 = 0x811c9dc5;
    var h2 = 0x9e3779b9;
    for (var round = 0; round < 2048; round++) {
      for (var i = 0; i < bytes.length; i++) {
        final b = bytes[i];
        h1 ^= (b + round) & 0xffffffff;
        h1 = _mul32(h1, 0x01000193);
        h2 ^= (((b << (i % 7)) & 0xffffffff) + h1) & 0xffffffff;
        h2 = ((h2 << 5) | (h2 >>> 27)) & 0xffffffff;
        h2 = (h2 + 0x7f4a7c15) & 0xffffffff;
      }
    }
    final combined = <int>[
      (h1 >>> 24) & 0xff,
      (h1 >>> 16) & 0xff,
      (h1 >>> 8) & 0xff,
      h1 & 0xff,
      (h2 >>> 24) & 0xff,
      (h2 >>> 16) & 0xff,
      (h2 >>> 8) & 0xff,
      h2 & 0xff,
    ];
    return base64UrlEncode(combined);
  }

  bool _constantTimeEquals(String a, String b) {
    if (a.length != b.length) {
      return false;
    }
    var diff = 0;
    for (var i = 0; i < a.length; i++) {
      diff |= a.codeUnitAt(i) ^ b.codeUnitAt(i);
    }
    return diff == 0;
  }
}
