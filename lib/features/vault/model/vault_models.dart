import 'package:flutter/foundation.dart';

// Helper functions for parsing
int _int(dynamic value) =>
    value is num ? value.toInt() : int.tryParse('$value') ?? 0;

double _double(dynamic value) =>
    value is num ? value.toDouble() : double.tryParse('$value') ?? 0;

bool _bool(dynamic value) {
  if (value == null) return false;
  if (value is bool) return value;
  if (value is num) return value != 0;
  if (value is String) {
    final lower = value.toLowerCase();
    return lower == 'true' || lower == '1' || lower == 'yes';
  }
  return false;
}

String? _string(dynamic value) => value?.toString();

// Helper to parse numeric value from formatted price string like "24.568 KD"
double _parsePrice(String? priceString) {
  if (priceString == null || priceString.isEmpty) return 0.0;
  // Remove currency symbols, letters, and whitespace, keep only numbers and decimal point
  final numericString = priceString.replaceAll(RegExp(r'[^0-9.]'), '');
  return double.tryParse(numericString) ?? 0.0;
}

// Wallet Transaction DTO
class WalletTransactionDto {
  const WalletTransactionDto({
    required this.id,
    this.transactionAmount,
    this.quantity,
    this.metalRate,
    this.description,
    this.createdOn,
    this.status,
    this.transactionTypeId,
  });

  final int id;
  final double? transactionAmount;
  final double? quantity;
  final double? metalRate;
  final String? description;
  final String? createdOn;
  final String? status;
  final int? transactionTypeId;

  factory WalletTransactionDto.fromJson(Map<String, dynamic> json) {
    // Try multiple possible date field names
    final createdOn = _string(
      json['CreatedOn'] ??
          json['createdOn'] ??
          json['CreatedDate'] ??
          json['createdDate'] ??
          json['Date'] ??
          json['date'] ??
          json['TransactionDate'] ??
          json['transactionDate'] ??
          json['CreatedDateTime'] ??
          json['createdDateTime'],
    );

    return WalletTransactionDto(
      id: _int(json['Id'] ?? json['id']),
      transactionAmount:
          (json['TransactionAmount'] ?? json['transactionAmount']) != null
              ? _double(json['TransactionAmount'] ?? json['transactionAmount'])
              : null,
      quantity:
          (json['Quantity'] ?? json['quantity']) != null
              ? _double(json['Quantity'] ?? json['quantity'])
              : null,
      metalRate:
          (json['MetalRate'] ?? json['metalRate']) != null
              ? _double(json['MetalRate'] ?? json['metalRate'])
              : null,
      description: _string(json['Description'] ?? json['description']),
      createdOn: createdOn,
      status: _string(json['Status'] ?? json['status']),
      transactionTypeId:
          (json['TransactionTypeId'] ?? json['transactionTypeId']) != null
              ? _int(json['TransactionTypeId'] ?? json['transactionTypeId'])
              : null,
    );
  }
}

// Wallet DTO
class WalletDto {
  const WalletDto({
    required this.balance,
    this.balanceFormatted,
    this.totalCredit = 0,
    this.totalDebit = 0,
    this.buyPrice,
    this.buyPriceFormatted,
    this.sellPrice,
    this.sellPriceFormatted,
    this.hasPriceIncreased,
    this.recentTransactionAmount,
    this.recentTransactionType,
    this.transactions,
  });

  final double balance;
  final String? balanceFormatted;
  final double totalCredit;
  final double totalDebit;
  final double? buyPrice;
  final String? buyPriceFormatted;
  final double? sellPrice;
  final String? sellPriceFormatted;
  final bool? hasPriceIncreased;
  final double? recentTransactionAmount;
  final int? recentTransactionType;
  final List<WalletTransactionDto>? transactions;

  factory WalletDto.fromJson(Map<String, dynamic> json) {
    final buyPriceFormattedStr = _string(
      json['BuyPriceFormatted'] ?? json['buyPriceFormatted'],
    );
    final sellPriceFormattedStr = _string(
      json['SellPriceFormatted'] ?? json['sellPriceFormatted'],
    );

    // Try to parse buyPrice as a number, if it fails, try to parse from formatted string
    double? buyPriceValue;
    final buyPriceRaw = json['BuyPrice'] ?? json['buyPrice'];
    if (buyPriceRaw != null) {
      if (buyPriceRaw is num) {
        buyPriceValue = buyPriceRaw.toDouble();
      } else {
        buyPriceValue = double.tryParse('$buyPriceRaw');
        if (buyPriceValue == null || buyPriceValue == 0) {
          buyPriceValue = _parsePrice(buyPriceFormattedStr);
        }
      }
    }

    // Try to parse sellPrice as a number, if it fails, try to parse from formatted string
    double? sellPriceValue;
    final sellPriceRaw = json['SellPrice'] ?? json['sellPrice'];
    if (sellPriceRaw != null) {
      if (sellPriceRaw is num) {
        sellPriceValue = sellPriceRaw.toDouble();
      } else {
        sellPriceValue = double.tryParse('$sellPriceRaw');
        if (sellPriceValue == null || sellPriceValue == 0) {
          sellPriceValue = _parsePrice(sellPriceFormattedStr);
        }
      }
    }

    return WalletDto(
      balance: _double(json['Balance'] ?? json['balance']),
      balanceFormatted: _string(
        json['BalanceFormatted'] ?? json['balanceFormatted'],
      ),
      totalCredit: _double(json['TotalCredit'] ?? json['totalCredit']),
      totalDebit: _double(json['TotalDebit'] ?? json['totalDebit']),
      buyPrice: buyPriceValue,
      buyPriceFormatted: buyPriceFormattedStr,
      sellPrice: sellPriceValue,
      sellPriceFormatted: sellPriceFormattedStr,
      hasPriceIncreased:
          (json['HasPriceIncreased'] ?? json['hasPriceIncreased']) != null
              ? _bool(json['HasPriceIncreased'] ?? json['hasPriceIncreased'])
              : null,
      recentTransactionAmount:
          (json['RecentTransactionAmount'] ??
                      json['recentTransactionAmount']) !=
                  null
              ? _double(
                json['RecentTransactionAmount'] ??
                    json['recentTransactionAmount'],
              )
              : null,
      recentTransactionType:
          (json['RecentTransactionType'] ?? json['recentTransactionType']) !=
                  null
              ? _int(
                json['RecentTransactionType'] ?? json['recentTransactionType'],
              )
              : null,
      transactions: () {
        final transactionsData = json['Transactions'] ?? json['transactions'];
        if (transactionsData == null) return null;
        if (transactionsData is! List) return null;
        try {
          return transactionsData
              .whereType<Map<String, dynamic>>()
              .map((item) {
                try {
                  return WalletTransactionDto.fromJson(item);
                } catch (e) {
                  debugPrint('[WalletDto] Error parsing transaction: $e');
                  debugPrint('[WalletDto] Transaction data: $item');
                  return null;
                }
              })
              .whereType<WalletTransactionDto>()
              .toList();
        } catch (e) {
          debugPrint('[WalletDto] Error parsing transactions list: $e');
          debugPrint('[WalletDto] Transactions data: $transactionsData');
          return null;
        }
      }(),
    );
  }
}

// Vault DTO
class VaultDto {
  const VaultDto({
    required this.cashWallet,
    required this.goldWallet,
    required this.silverWallet,
    this.enableAddFundOtp = true,
    this.enableWithdrawFundOtp = true,
    this.enableBuyGoldOtp = true,
    this.enableSellGoldOtp = true,
    this.enableBuySilverOtp = true,
    this.enableSellSilverOtp = true,
  });

  final WalletDto cashWallet;
  final WalletDto goldWallet;
  final WalletDto silverWallet;
  final bool enableAddFundOtp;
  final bool enableWithdrawFundOtp;
  final bool enableBuyGoldOtp;
  final bool enableSellGoldOtp;
  final bool enableBuySilverOtp;
  final bool enableSellSilverOtp;

  factory VaultDto.fromJson(Map<String, dynamic> json) {
    return VaultDto(
      cashWallet: WalletDto.fromJson(
        json['CashWallet'] ?? json['cashWallet'] as Map<String, dynamic>,
      ),
      goldWallet: WalletDto.fromJson(
        json['GoldWallet'] ?? json['goldWallet'] as Map<String, dynamic>,
      ),
      silverWallet: WalletDto.fromJson(
        json['SilverWallet'] ?? json['silverWallet'] as Map<String, dynamic>,
      ),
      enableAddFundOtp: _bool(
        json['EnableAddFundOtp'] ?? json['enableAddFundOtp'] ?? true,
      ),
      enableWithdrawFundOtp: _bool(
        json['EnableWithdrawFundOtp'] ?? json['enableWithdrawFundOtp'] ?? true,
      ),
      enableBuyGoldOtp: _bool(
        json['EnableBuyGoldOtp'] ?? json['enableBuyGoldOtp'] ?? true,
      ),
      enableSellGoldOtp: _bool(
        json['EnableSellGoldOtp'] ?? json['enableSellGoldOtp'] ?? true,
      ),
      enableBuySilverOtp: _bool(
        json['EnableBuySilverOtp'] ?? json['enableBuySilverOtp'] ?? true,
      ),
      enableSellSilverOtp: _bool(
        json['EnableSellSilverOtp'] ?? json['enableSellSilverOtp'] ?? true,
      ),
    );
  }
}

// Metal Price Info DTO
class MetalPriceInfoDto {
  const MetalPriceInfoDto({
    this.buyPrice,
    this.sellPrice,
    required this.buyPriceValue,
    required this.sellPriceValue,
    required this.increased,
  });

  final String? buyPrice;
  final String? sellPrice;
  final double buyPriceValue;
  final double sellPriceValue;
  final bool increased;

  factory MetalPriceInfoDto.fromJson(Map<String, dynamic> json) {
    debugPrint(
      '╔══════════════════════════════════════════════════════════════',
    );
    debugPrint('║ [MetalPriceInfoDto] Parsing JSON');
    debugPrint('║ All keys: ${json.keys.toList()}');
    debugPrint('║ Full JSON: $json');
    debugPrint(
      '╚══════════════════════════════════════════════════════════════',
    );

    // Get formatted price strings (for display)
    final buyPriceStr = _string(
      json['BuyPrice'] ??
          json['buyPrice'] ??
          json['BuyPriceFormatted'] ??
          json['buyPriceFormatted'],
    );
    final sellPriceStr = _string(
      json['SellPrice'] ??
          json['sellPrice'] ??
          json['SellPriceFormatted'] ??
          json['sellPriceFormatted'],
    );
    debugPrint('[MetalPriceInfoDto] BuyPrice string: $buyPriceStr');
    debugPrint('[MetalPriceInfoDto] SellPrice string: $sellPriceStr');

    // Parse numeric buy price value - try all possible field names
    double buyValue = 0.0;
    final buyPriceValueRaw =
        json['BuyPriceValue'] ??
        json['buyPriceValue'] ??
        json['BuyPricePerGram'] ??
        json['buyPricePerGram'] ??
        json['BuyPricePerOunce'] ??
        json['buyPricePerOunce'] ??
        json['Buy'] ??
        json['buy'] ??
        json['BuyPrice'] ?? // Sometimes the numeric value is in BuyPrice
        json['buyPrice'];

    debugPrint(
      '[MetalPriceInfoDto] BuyPriceValue raw: $buyPriceValueRaw (type: ${buyPriceValueRaw?.runtimeType})',
    );

    if (buyPriceValueRaw != null) {
      if (buyPriceValueRaw is num) {
        buyValue = buyPriceValueRaw.toDouble();
        debugPrint('[MetalPriceInfoDto] BuyValue from num: $buyValue');
      } else {
        buyValue = _double(buyPriceValueRaw);
        debugPrint('[MetalPriceInfoDto] BuyValue from string: $buyValue');
      }
    }

    // If still 0, try parsing from formatted string
    if (buyValue == 0.0 && buyPriceStr != null && buyPriceStr.isNotEmpty) {
      final parsedFromString = _parsePrice(buyPriceStr);
      if (parsedFromString > 0) {
        buyValue = parsedFromString;
        debugPrint(
          '[MetalPriceInfoDto] BuyValue parsed from formatted string: $buyValue',
        );
      }
    }

    // Parse numeric sell price value - try all possible field names
    double sellValue = 0.0;
    final sellPriceValueRaw =
        json['SellPriceValue'] ??
        json['sellPriceValue'] ??
        json['SellPricePerGram'] ??
        json['sellPricePerGram'] ??
        json['SellPricePerOunce'] ??
        json['sellPricePerOunce'] ??
        json['Sell'] ??
        json['sell'] ??
        json['SellPrice'] ?? // Sometimes the numeric value is in SellPrice
        json['sellPrice'];

    debugPrint(
      '[MetalPriceInfoDto] SellPriceValue raw: $sellPriceValueRaw (type: ${sellPriceValueRaw?.runtimeType})',
    );

    if (sellPriceValueRaw != null) {
      if (sellPriceValueRaw is num) {
        sellValue = sellPriceValueRaw.toDouble();
        debugPrint('[MetalPriceInfoDto] SellValue from num: $sellValue');
      } else {
        sellValue = _double(sellPriceValueRaw);
        debugPrint('[MetalPriceInfoDto] SellValue from string: $sellValue');
      }
    }

    // If still 0, try parsing from formatted string
    if (sellValue == 0.0 && sellPriceStr != null && sellPriceStr.isNotEmpty) {
      final parsedFromString = _parsePrice(sellPriceStr);
      if (parsedFromString > 0) {
        sellValue = parsedFromString;
        debugPrint(
          '[MetalPriceInfoDto] SellValue parsed from formatted string: $sellValue',
        );
      }
    }

    final increased = _bool(
      json['Increased'] ??
          json['increased'] ??
          json['HasIncreased'] ??
          json['hasIncreased'] ??
          json['IsIncreased'] ??
          json['isIncreased'] ??
          false,
    );

    debugPrint(
      '╔══════════════════════════════════════════════════════════════',
    );
    debugPrint('║ [MetalPriceInfoDto] FINAL PARSED VALUES:');
    debugPrint('║ BuyPrice (string): $buyPriceStr');
    debugPrint('║ SellPrice (string): $sellPriceStr');
    debugPrint('║ BuyPriceValue (double): $buyValue');
    debugPrint('║ SellPriceValue (double): $sellValue');
    debugPrint('║ Increased: $increased');
    debugPrint(
      '╚══════════════════════════════════════════════════════════════',
    );

    return MetalPriceInfoDto(
      buyPrice: buyPriceStr,
      sellPrice: sellPriceStr,
      buyPriceValue: buyValue,
      sellPriceValue: sellValue,
      increased: increased,
    );
  }
}

// Live Metal Prices Response
class LiveMetalPricesResponse {
  const LiveMetalPricesResponse({
    required this.success,
    required this.gold,
    required this.silver,
    this.message,
  });

  final bool success;
  final MetalPriceInfoDto gold;
  final MetalPriceInfoDto silver;
  final String? message;

  factory LiveMetalPricesResponse.fromJson(Map<String, dynamic> json) {
    debugPrint('[LiveMetalPricesResponse] Parsing response...');
    debugPrint(
      '[LiveMetalPricesResponse] Top-level keys: ${json.keys.toList()}',
    );

    final success = _bool(
      json['Success'] ??
          json['success'] ??
          json['IsSuccess'] ??
          json['isSuccess'],
    );
    final message = _string(json['Message'] ?? json['message']);

    debugPrint('[LiveMetalPricesResponse] Success: $success');
    debugPrint('[LiveMetalPricesResponse] Message: $message');

    // Parse Gold data
    final goldData = json['Gold'] ?? json['gold'];
    debugPrint(
      '[LiveMetalPricesResponse] Gold data type: ${goldData?.runtimeType}',
    );
    debugPrint('[LiveMetalPricesResponse] Gold data: $goldData');

    MetalPriceInfoDto gold;
    if (goldData == null) {
      debugPrint(
        '[LiveMetalPricesResponse] ⚠️ Gold data is null, using defaults',
      );
      gold = const MetalPriceInfoDto(
        buyPriceValue: 0.0,
        sellPriceValue: 0.0,
        increased: false,
      );
    } else if (goldData is Map<String, dynamic>) {
      gold = MetalPriceInfoDto.fromJson(goldData);
    } else {
      debugPrint(
        '[LiveMetalPricesResponse] ⚠️ Gold data is not a Map, using defaults',
      );
      gold = const MetalPriceInfoDto(
        buyPriceValue: 0.0,
        sellPriceValue: 0.0,
        increased: false,
      );
    }

    // Parse Silver data
    final silverData = json['Silver'] ?? json['silver'];
    debugPrint(
      '[LiveMetalPricesResponse] Silver data type: ${silverData?.runtimeType}',
    );
    debugPrint('[LiveMetalPricesResponse] Silver data: $silverData');

    MetalPriceInfoDto silver;
    if (silverData == null) {
      debugPrint(
        '[LiveMetalPricesResponse] ⚠️ Silver data is null, using defaults',
      );
      silver = const MetalPriceInfoDto(
        buyPriceValue: 0.0,
        sellPriceValue: 0.0,
        increased: false,
      );
    } else if (silverData is Map<String, dynamic>) {
      silver = MetalPriceInfoDto.fromJson(silverData);
    } else {
      debugPrint(
        '[LiveMetalPricesResponse] ⚠️ Silver data is not a Map, using defaults',
      );
      silver = const MetalPriceInfoDto(
        buyPriceValue: 0.0,
        sellPriceValue: 0.0,
        increased: false,
      );
    }

    return LiveMetalPricesResponse(
      success: success,
      gold: gold,
      silver: silver,
      message: message,
    );
  }
}

// Buy Metal Request
class BuyMetalRequest {
  const BuyMetalRequest({required this.weight, this.paymentMethod, this.otp});

  final double weight;
  final String? paymentMethod;
  final String? otp;

  Map<String, dynamic> toJson() {
    return {'Weight': weight, 'PaymentMethod': paymentMethod, 'Otp': otp}
      ..removeWhere((_, value) => value == null);
  }
}

// Sell Metal Request
class SellMetalRequest {
  const SellMetalRequest({required this.weight, this.otp});

  final double weight;
  final String? otp;

  Map<String, dynamic> toJson() {
    return {'Weight': weight, 'Otp': otp}
      ..removeWhere((_, value) => value == null);
  }
}

// Add Fund Request
class AddFundRequest {
  const AddFundRequest({required this.amount, this.otp});

  final double amount;
  final String? otp;

  Map<String, dynamic> toJson() {
    return {'Amount': amount, 'Otp': otp}
      ..removeWhere((_, value) => value == null);
  }
}

// Withdraw Fund Request
class WithdrawFundRequest {
  const WithdrawFundRequest({
    required this.amount,
    this.bankAccountId,
    this.otp,
  });

  final double amount;
  final int? bankAccountId;
  final String? otp;

  Map<String, dynamic> toJson() {
    return {'Amount': amount, 'BankAccountId': bankAccountId, 'Otp': otp}
      ..removeWhere((_, value) => value == null);
  }
}

// Check Payment Status Request
class CheckPaymentStatusRequest {
  const CheckPaymentStatusRequest({this.trackId});

  final String? trackId;

  Map<String, dynamic> toJson() {
    return {'TrackId': trackId}..removeWhere((_, value) => value == null);
  }
}

// Vault API Response
class VaultApiResponse {
  const VaultApiResponse({
    required this.success,
    this.paymentStatus,
    this.message,
    this.transactionId,
    this.updatedBalance,
    this.paymentUrl,
    this.trackId,
  });

  final bool success;
  final bool? paymentStatus;
  final String? message;
  final int? transactionId;
  final double? updatedBalance;
  final String? paymentUrl;
  final String? trackId;

  factory VaultApiResponse.fromJson(Map<String, dynamic> json) {
    return VaultApiResponse(
      success: _bool(json['Success'] ?? json['success']),
      paymentStatus:
          (json['PaymentStatus'] ?? json['paymentStatus']) != null
              ? _bool(json['PaymentStatus'] ?? json['paymentStatus'])
              : null,
      message: _string(json['Message'] ?? json['message']),
      transactionId:
          (json['TransactionId'] ?? json['transactionId']) != null
              ? _int(json['TransactionId'] ?? json['transactionId'])
              : null,
      updatedBalance:
          (json['UpdatedBalance'] ?? json['updatedBalance']) != null
              ? _double(json['UpdatedBalance'] ?? json['updatedBalance'])
              : null,
      paymentUrl: _string(json['PaymentUrl'] ?? json['paymentUrl']),
      trackId: _string(json['TrackId'] ?? json['trackId']),
    );
  }
}

// Payment Option DTO
class PaymentOptionDto {
  const PaymentOptionDto({
    this.paymentMethod,
    this.name,
    this.description,
    required this.isAvailable,
    this.walletBalance,
    this.walletBalanceFormatted,
  });

  final String? paymentMethod;
  final String? name;
  final String? description;
  final bool isAvailable;
  final double? walletBalance;
  final String? walletBalanceFormatted;

  factory PaymentOptionDto.fromJson(Map<String, dynamic> json) {
    return PaymentOptionDto(
      paymentMethod: _string(json['PaymentMethod'] ?? json['paymentMethod']),
      name: _string(json['Name'] ?? json['name']),
      description: _string(json['Description'] ?? json['description']),
      isAvailable:
          (json['IsAvailable'] ?? json['isAvailable']) != null
              ? _bool(json['IsAvailable'] ?? json['isAvailable'])
              : false,
      walletBalance:
          (json['WalletBalance'] ?? json['walletBalance']) != null
              ? _double(json['WalletBalance'] ?? json['walletBalance'])
              : null,
      walletBalanceFormatted: _string(
        json['WalletBalanceFormatted'] ?? json['walletBalanceFormatted'],
      ),
    );
  }
}

// Payment Options Response
class PaymentOptionsResponse {
  const PaymentOptionsResponse({
    required this.success,
    this.message,
    this.paymentOptions,
  });

  final bool success;
  final String? message;
  final List<PaymentOptionDto>? paymentOptions;

  factory PaymentOptionsResponse.fromJson(Map<String, dynamic> json) {
    List<PaymentOptionDto>? paymentOptionsList;
    final paymentOptionsData = json['PaymentOptions'] ?? json['paymentOptions'];

    if (paymentOptionsData != null && paymentOptionsData is List) {
      try {
        paymentOptionsList =
            paymentOptionsData
                .map((item) {
                  // Convert Map<dynamic, dynamic> to Map<String, dynamic>
                  if (item is Map) {
                    return Map<String, dynamic>.from(item);
                  }
                  return null;
                })
                .whereType<Map<String, dynamic>>()
                .map(PaymentOptionDto.fromJson)
                .toList();
      } catch (e) {
        debugPrint('Error parsing PaymentOptions: $e');
        debugPrint('PaymentOptions data: $paymentOptionsData');
        paymentOptionsList = null;
      }
    }

    return PaymentOptionsResponse(
      success: _bool(json['Success'] ?? json['success']),
      message: _string(json['Message'] ?? json['message']),
      paymentOptions: paymentOptionsList,
    );
  }
}

// Get Transactions Request
class GetTransactionsRequest {
  const GetTransactionsRequest({
    required this.walletTypeId,
    required this.pageIndex,
    required this.pageSize,
  });

  final int walletTypeId;
  final int pageIndex;
  final int pageSize;

  Map<String, dynamic> toJson() {
    return {
      'WalletTypeId': walletTypeId,
      'PageIndex': pageIndex,
      'PageSize': pageSize,
    };
  }
}

// Transactions Response
class TransactionsResponse {
  const TransactionsResponse({
    this.transactions,
    this.totalCount = 0,
    this.pageIndex = 0,
    this.pageSize = 0,
  });

  final List<WalletTransactionDto>? transactions;
  final int totalCount;
  final int pageIndex;
  final int pageSize;

  factory TransactionsResponse.fromJson(Map<String, dynamic> json) {
    List<WalletTransactionDto>? transactionsList;
    try {
      final transactionsData = json['Transactions'] ?? json['transactions'];
      if (transactionsData is List) {
        transactionsList =
            transactionsData
                .whereType<Map<String, dynamic>>()
                .map<WalletTransactionDto>((item) {
                  try {
                    return WalletTransactionDto.fromJson(item);
                  } catch (e, stackTrace) {
                    debugPrint('Error parsing individual transaction: $e');
                    debugPrint('Transaction data: $item');
                    debugPrint('Stack trace: $stackTrace');
                    rethrow;
                  }
                })
                .toList();
      } else {
        debugPrint(
          'Transactions data is not a List. Type: ${transactionsData.runtimeType}, Value: $transactionsData',
        );
      }
    } catch (e, stackTrace) {
      debugPrint('Error parsing transactions list: $e');
      debugPrint('Stack trace: $stackTrace');
      debugPrint('Full JSON response: $json');
      transactionsList = null;
    }

    return TransactionsResponse(
      transactions: transactionsList,
      totalCount:
          (json['TotalCount'] ?? json['totalCount']) != null
              ? _int(json['TotalCount'] ?? json['totalCount'])
              : 0,
      pageIndex:
          (json['PageIndex'] ?? json['pageIndex']) != null
              ? _int(json['PageIndex'] ?? json['pageIndex'])
              : 0,
      pageSize:
          (json['PageSize'] ?? json['pageSize']) != null
              ? _int(json['PageSize'] ?? json['pageSize'])
              : 0,
    );
  }
}

// Send Vault OTP Request (if needed)
class SendVaultOtpRequest {
  const SendVaultOtpRequest();

  Map<String, dynamic> toJson() => {};
}
