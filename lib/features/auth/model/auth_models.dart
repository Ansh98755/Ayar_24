class SendOtpResponse {
  const SendOtpResponse({required this.success, required this.message});

  final bool success;
  final String message;

  factory SendOtpResponse.fromJson(Map<String, dynamic> json) {
    return SendOtpResponse(
      success: json['Success'] as bool? ?? false,
      message: json['Message'] as String? ?? '',
    );
  }
}

class AuthCustomer {
  const AuthCustomer({
    required this.id,
    required this.username,
    required this.email,
    required this.firstName,
    required this.lastName,
    required this.phone,
    required this.active,
    required this.roles,
  });

  final int id;
  final String username;
  final String? email;
  final String firstName;
  final String lastName;
  final String phone;
  final bool active;
  final List<String> roles;

  factory AuthCustomer.fromJson(Map<String, dynamic> json) {
    final rolesJson = json['Roles'];
    return AuthCustomer(
      id: (json['Id'] as num?)?.toInt() ?? 0,
      username: json['Username'] as String? ?? '',
      email: json['Email'] as String?,
      firstName: json['FirstName'] as String? ?? '',
      lastName: json['LastName'] as String? ?? '',
      phone: json['Phone'] as String? ?? '',
      active: json['Active'] as bool? ?? false,
      roles:
          rolesJson is List
              ? rolesJson.whereType<String>().toList(growable: false)
              : const <String>[],
    );
  }
}

class AuthTokenResponse {
  const AuthTokenResponse({
    required this.success,
    required this.token,
    required this.expiresAt,
    required this.customer,
    required this.message,
  });

  final bool success;
  final String token;
  final DateTime? expiresAt;
  final AuthCustomer? customer;
  final String message;

  factory AuthTokenResponse.fromJson(Map<String, dynamic> json) {
    final customerJson = json['Customer'];
    return AuthTokenResponse(
      success: json['Success'] as bool? ?? false,
      token: json['Token'] as String? ?? '',
      expiresAt:
          json['ExpiresAt'] != null
              ? DateTime.tryParse(json['ExpiresAt'] as String)
              : null,
      customer:
          customerJson is Map<String, dynamic>
              ? AuthCustomer.fromJson(customerJson)
              : null,
      message: json['Message'] as String? ?? '',
    );
  }
}

class ValidateTokenResponse {
  const ValidateTokenResponse({required this.valid, required this.customerId});

  final bool valid;
  final int customerId;

  factory ValidateTokenResponse.fromJson(Map<String, dynamic> json) {
    return ValidateTokenResponse(
      valid: json['valid'] as bool? ?? false,
      customerId: (json['customerId'] as num?)?.toInt() ?? 0,
    );
  }
}
