class Bank {
  const Bank({
    required this.id,
    required this.name,
  });

  final int id;
  final String name;

  factory Bank.fromJson(Map<String, dynamic> json) {
    return Bank(
      id: (json['Id'] as num?)?.toInt() ?? 0,
      name: json['Name'] as String? ?? '',
    );
  }
}

class BankAccount {
  const BankAccount({
    required this.id,
    required this.customerId,
    required this.bankId,
    required this.bankName,
    required this.accountHolderName,
    required this.accountNumber,
    required this.iban,
    required this.swiftCode,
    required this.isDefault,
  });

  final int id;
  final int customerId;
  final int bankId;
  final String bankName;
  final String accountHolderName;
  final String accountNumber;
  final String iban;
  final String swiftCode;
  final bool isDefault;

  factory BankAccount.fromJson(Map<String, dynamic> json) {
    return BankAccount(
      id: (json['Id'] as num?)?.toInt() ?? 0,
      customerId: (json['CustomerId'] as num?)?.toInt() ?? 0,
      bankId: (json['BankId'] as num?)?.toInt() ?? 0,
      bankName: json['BankName'] as String? ?? '',
      accountHolderName: json['AccountHolderName'] as String? ?? '',
      accountNumber: json['AccountNumber'] as String? ?? '',
      iban: json['IBAN'] as String? ?? '',
      swiftCode: json['SwiftCode'] as String? ?? '',
      isDefault: json['IsDefault'] as bool? ?? false,
    );
  }
}

class CompanyBankAccount {
  const CompanyBankAccount({
    required this.bankId,
    required this.bankName,
    required this.beneficiaryName,
    required this.accountNumber,
    required this.iban,
    required this.swiftCode,
  });

  final int bankId;
  final String bankName;
  final String beneficiaryName;
  final String accountNumber;
  final String iban;
  final String swiftCode;

  factory CompanyBankAccount.fromJson(Map<String, dynamic> json) {
    return CompanyBankAccount(
      bankId: (json['BankId'] as num?)?.toInt() ?? 0,
      bankName: json['BankName'] as String? ?? '',
      beneficiaryName: json['BeneficiaryName'] as String? ?? '',
      accountNumber: json['AccountNumber'] as String? ?? '',
      iban: json['IBAN'] as String? ?? '',
      swiftCode: json['SwiftCode'] as String? ?? '',
    );
  }
}

class BankAccountListResponse {
  const BankAccountListResponse({
    required this.success,
    required this.data,
    this.message,
  });

  final bool success;
  final List<BankAccount> data;
  final String? message;

  factory BankAccountListResponse.fromJson(Map<String, dynamic> json) {
    final items = json['data'];
    return BankAccountListResponse(
      success: json['success'] as bool? ?? false,
      message:
          (json['message'] ?? json['Message']) != null
              ? (json['message'] ?? json['Message']) as String
              : null,
      data:
          items is List
              ? items
                  .whereType<Map<String, dynamic>>()
                  .map(BankAccount.fromJson)
                  .toList(growable: false)
              : const <BankAccount>[],
    );
  }
}

class CompanyBankListResponse {
  const CompanyBankListResponse({
    required this.success,
    required this.data,
    this.message,
  });

  final bool success;
  final List<CompanyBankAccount> data;
  final String? message;

  factory CompanyBankListResponse.fromJson(Map<String, dynamic> json) {
    final items = json['data'];
    return CompanyBankListResponse(
      success: json['success'] as bool? ?? false,
      message:
          (json['message'] ?? json['Message']) != null
              ? (json['message'] ?? json['Message']) as String
              : null,
      data:
          items is List
              ? items
                  .whereType<Map<String, dynamic>>()
                  .map(CompanyBankAccount.fromJson)
                  .toList(growable: false)
              : const <CompanyBankAccount>[],
    );
  }
}

class BankAccountResponse {
  const BankAccountResponse({
    required this.success,
    required this.data,
    this.message,
  });

  final bool success;
  final BankAccount? data;
  final String? message;

  factory BankAccountResponse.fromJson(Map<String, dynamic> json) {
    final dataJson = json['data'];
    return BankAccountResponse(
      success: json['success'] as bool? ?? false,
      message:
          (json['message'] ?? json['Message']) != null
              ? (json['message'] ?? json['Message']) as String
              : null,
      data:
          dataJson is Map<String, dynamic>
              ? BankAccount.fromJson(dataJson)
              : null,
    );
  }
}
