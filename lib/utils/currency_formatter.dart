import 'package:flutter/material.dart';

/// Formats currency strings to match the current language
/// Replaces Arabic currency text with English when language is English
String formatCurrencyForLanguage(BuildContext context, String? formattedValue) {
  if (formattedValue == null || formattedValue.isEmpty) {
    return '';
  }

  final locale = Localizations.localeOf(context);
  final isEnglish = locale.languageCode == 'en';

  if (!isEnglish) {
    // For Arabic, return as is
    return formattedValue;
  }

  // For English, replace Arabic currency text with English
  String result = formattedValue;

  // Replace Arabic currency symbols and text with English equivalents
  // ك.د -> KWD
  result = result.replaceAll('ك.د', 'KWD');
  result = result.replaceAll('ك.د.', 'KWD');
  result = result.replaceAll('د.ك', 'KWD');
  result = result.replaceAll('د.ك.', 'KWD');
  
  // Replace Arabic "جم" (gram) with "gm"
  result = result.replaceAll('جم', 'gm');
  result = result.replaceAll('جرام', 'gm');
  
  // Replace Arabic "كيلو" (kilo) with "kg"
  result = result.replaceAll('كيلو', 'kg');
  result = result.replaceAll('كجم', 'kg');
  
  // Replace Arabic "أونصة" (ounce) with "oz"
  result = result.replaceAll('أونصة', 'oz');
  result = result.replaceAll('أونصات', 'oz');
  
  // Replace any remaining Arabic numbers with English numbers
  result = result.replaceAll('٠', '0');
  result = result.replaceAll('١', '1');
  result = result.replaceAll('٢', '2');
  result = result.replaceAll('٣', '3');
  result = result.replaceAll('٤', '4');
  result = result.replaceAll('٥', '5');
  result = result.replaceAll('٦', '6');
  result = result.replaceAll('٧', '7');
  result = result.replaceAll('٨', '8');
  result = result.replaceAll('٩', '9');

  return result;
}

/// Formats a balance value with currency based on current language
String formatBalanceWithCurrency(BuildContext context, double balance, {String currency = 'KWD'}) {
  final locale = Localizations.localeOf(context);
  final isEnglish = locale.languageCode == 'en';
  
  final formattedBalance = balance.toStringAsFixed(3);
  
  if (isEnglish) {
    return '$formattedBalance $currency';
  } else {
    // For Arabic, use Arabic currency symbol
    return '$formattedBalance ك.د';
  }
}

