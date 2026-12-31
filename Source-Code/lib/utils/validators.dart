abstract final class Validators {
  static final RegExp _emailPattern = RegExp(
    r'^[A-Za-z0-9._%+\-]+@[A-Za-z0-9.\-]+\.[A-Za-z]{2,}$',
  );
  static final RegExp _fullNamePattern = RegExp(r"^[A-Za-z][A-Za-z\s.'\-]*$");
  static final RegExp _phonePattern = RegExp(r'^\+?\d{10,15}$');
  static final RegExp _phoneFormatting = RegExp(r'[\s\-()]');
  static final RegExp _hasLetter = RegExp(r'[A-Za-z]');
  static final RegExp _hasDigit = RegExp(r'\d');
  static final RegExp _resetCodePattern = RegExp(r'^\d{6}$');

  static String? validateFullName(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Please enter your full name.';
    }
    if (trimmed.length < 2) {
      return 'Full name must be at least 2 characters.';
    }
    if (!_fullNamePattern.hasMatch(trimmed)) {
      return 'Please enter a valid name.';
    }
    return null;
  }

  static String? validateEmail(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Please enter your email address.';
    }
    if (trimmed.contains(' ')) {
      return 'Email address cannot contain spaces.';
    }
    if (!_emailPattern.hasMatch(trimmed)) {
      return 'Please enter a valid email address.';
    }
    return null;
  }

  static String? validateMobileNumber(String? value) {
    final raw = value?.trim() ?? '';
    if (raw.isEmpty) {
      return 'Please enter your mobile number.';
    }
    final normalized = raw.replaceAll(_phoneFormatting, '');
    if (!_phonePattern.hasMatch(normalized)) {
      return 'Enter a valid mobile number (10-15 digits).';
    }
    return null;
  }

  static String? validatePassword(String? value) {
    final password = value ?? '';
    if (password.isEmpty) {
      return 'Please enter your password.';
    }
    if (password.length < 8) {
      return 'Password must be at least 8 characters long.';
    }
    if (!_hasLetter.hasMatch(password) || !_hasDigit.hasMatch(password)) {
      return 'Include at least one letter and one number.';
    }
    return null;
  }

  static String? validateConfirmPassword(String? value, String password) {
    final confirm = value ?? '';
    if (confirm.isEmpty) {
      return 'Please confirm your password.';
    }
    if (confirm != password) {
      return 'Passwords do not match.';
    }
    return null;
  }

  static String? validateResetCode(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Please enter the 6-digit verification code.';
    }
    if (!_resetCodePattern.hasMatch(trimmed)) {
      return 'Verification code must be exactly 6 digits.';
    }
    return null;
  }

  static bool hasMinLength(String password) => password.length >= 8;

  static bool hasLetter(String password) => _hasLetter.hasMatch(password);

  static bool hasDigit(String password) => _hasDigit.hasMatch(password);
}
