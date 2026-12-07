import '../../domain/entities/app_user.dart';

/// [AppUser] with JSON (API) and row (SQLite) mapping.
class UserModel extends AppUser {
  const UserModel({
    required super.id,
    required super.fullName,
    required super.email,
    super.phone,
    super.emailVerified,
    super.phoneVerified,
    super.kycStatus,
    super.createdAt,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) => UserModel(
        id: json['id'].toString(),
        fullName: json['fullName'] as String? ?? '',
        email: json['email'] as String? ?? '',
        phone: json['phone'] as String?,
        emailVerified: json['emailVerified'] as bool? ?? false,
        phoneVerified: json['phoneVerified'] as bool? ?? false,
        kycStatus: json['kycStatus'] as String?,
        createdAt: _parseDate(json['createdAt']),
      );

  factory UserModel.fromRow(Map<String, Object?> row) => UserModel(
        id: row['id']! as String,
        fullName: row['full_name']! as String,
        email: row['email']! as String,
        phone: row['phone'] as String?,
        emailVerified: row['email_verified'] == 1,
        phoneVerified: row['phone_verified'] == 1,
        kycStatus: row['kyc_status'] as String?,
        createdAt: _parseDate(row['created_at']),
      );

  Map<String, Object?> toRow() => {
        'id': id,
        'full_name': fullName,
        'email': email,
        'phone': phone,
        'email_verified': emailVerified ? 1 : 0,
        'phone_verified': phoneVerified ? 1 : 0,
        'kyc_status': kycStatus,
        'created_at': createdAt?.toIso8601String(),
      };

  /// Accepts ISO 8601 and the backend's "2026-11-22 15:48:06" format.
  static DateTime? _parseDate(Object? value) =>
      value is String ? DateTime.tryParse(value) : null;
}
