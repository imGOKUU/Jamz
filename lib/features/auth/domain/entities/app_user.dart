/// A signed-in Jamz user.
class AppUser {
  const AppUser({
    required this.id,
    required this.fullName,
    required this.email,
    this.phone,
    this.emailVerified = false,
    this.phoneVerified = false,
    this.kycStatus,
    this.createdAt,
  });

  final String id;
  final String fullName;
  final String email;
  final String? phone;
  final bool emailVerified;
  final bool phoneVerified;
  final String? kycStatus;
  final DateTime? createdAt;

  String get firstName {
    final String name = fullName.trim();
    return name.isEmpty ? '' : name.split(RegExp(r'\s+')).first;
  }
}
