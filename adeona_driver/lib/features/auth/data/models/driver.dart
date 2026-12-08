import '../../../../core/utils/json_parsers.dart';

/// The logged-in driver.
///
/// ⚠️ TODO(api): field names are GUESSES. When you have the real login
/// response, adjust the keys inside [Driver.fromJson] only.
class Driver {
  const Driver({
    required this.id,
    required this.name,
    this.email,
    this.phone,
    this.employeeNo,
    this.licenseNo,
  });

  final String id;
  final String name;
  final String? email;
  final String? phone;
  final String? employeeNo;
  final String? licenseNo;

  /// "Kasun Perera" → "Kasun"
  String get firstName => name.trim().split(RegExp(r'\s+')).first;

  /// "Kasun Perera" → "KP"
  String get initials {
    final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty);
    return parts.take(2).map((p) => p[0].toUpperCase()).join();
  }

  /// Accepts several common key styles (snake_case and camelCase).
  factory Driver.fromJson(Map<String, dynamic> json) {
    return Driver(
      id: Json.str(json['id']) ?? '',
      name:
          Json.str(json['fullName']) ??
          Json.str(json['name']) ??
          Json.str(json['full_name']) ??
          Json.str(json['username']) ??
          'Driver',
      email: Json.str(json['email']),
      phone: Json.str(json['phone']) ?? Json.str(json['mobile']),
      employeeNo: Json.str(json['employee_no']) ?? Json.str(json['employeeNo']),
      licenseNo: Json.str(json['license_no']) ?? Json.str(json['licenseNo']),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'email': email,
    'phone': phone,
    'employee_no': employeeNo,
    'license_no': licenseNo,
  };
}
