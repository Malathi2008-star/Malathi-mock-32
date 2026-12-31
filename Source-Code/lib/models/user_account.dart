class UserAccount {
  const UserAccount({
    required this.fullName,
    required this.email,
    required this.mobile,
    required this.passwordSalt,
    required this.passwordDigest,
    required this.createdAtIso,
  });

  final String fullName;
  final String email;
  final String mobile;
  final String passwordSalt;
  final String passwordDigest;
  final String createdAtIso;

  Map<String, dynamic> toJson() {
    return {
      'fullName': fullName,
      'email': email,
      'mobile': mobile,
      'passwordSalt': passwordSalt,
      'passwordDigest': passwordDigest,
      'createdAtIso': createdAtIso,
    };
  }

  factory UserAccount.fromJson(Map<String, dynamic> json) {
    return UserAccount(
      fullName: json['fullName'] as String? ?? '',
      email: json['email'] as String? ?? '',
      mobile: json['mobile'] as String? ?? '',
      passwordSalt: json['passwordSalt'] as String? ?? '',
      passwordDigest: json['passwordDigest'] as String? ?? '',
      createdAtIso: json['createdAtIso'] as String? ?? '',
    );
  }
}
