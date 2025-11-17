import 'package:ayar_app/utils/i18n.dart';
import 'package:flutter/widgets.dart';

class AyarLocalizations {
  AyarLocalizations(this.locale);

  final Locale locale;

  static const List<Locale> supportedLocales = [Locale('en'), Locale('ar')];

  static const LocalizationsDelegate<AyarLocalizations> delegate =
      _AyarLocalizationsDelegate();

  static AyarLocalizations of(BuildContext context) {
    final localizations = maybeOf(context);
    assert(
      localizations != null,
      'AyarLocalizations.of() called with a context that does not contain localization data.',
    );
    return localizations!;
  }

  static AyarLocalizations? maybeOf(BuildContext context) {
    return Localizations.of<AyarLocalizations>(context, AyarLocalizations);
  }

  TextDirection get textDirection =>
      locale.languageCode == 'ar' ? TextDirection.rtl : TextDirection.ltr;

  String translate(String key) {
    final normalized = key.trim();
    final translations = _localizedValues[normalized];
    if (translations == null) return key;
    final code = locale.languageCode;
    return translations[code] ??
        translations[AppLang.en.locale.languageCode] ??
        key;
  }

  InlineSpan translateSpan(InlineSpan span) {
    if (span case TextSpan(:final text, :final children)) {
      return TextSpan(
        text: text == null ? null : translate(text),
        style: span.style,
        locale: span.locale,
        spellOut: span.spellOut,
        semanticsLabel:
            span.semanticsLabel == null
                ? null
                : translate(span.semanticsLabel!),
        children: children?.map(translateSpan).toList(),
        mouseCursor: span.mouseCursor,
        onEnter: span.onEnter,
        onExit: span.onExit,
        recognizer: span.recognizer,
      );
    }
    return span;
  }
}

extension LocalizationContext on BuildContext {
  AyarLocalizations get l10n => AyarLocalizations.of(this);
  String tr(String key) => l10n.translate(key);
}

class _AyarLocalizationsDelegate
    extends LocalizationsDelegate<AyarLocalizations> {
  const _AyarLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) => AyarLocalizations.supportedLocales.any(
    (supported) => supported.languageCode == locale.languageCode,
  );

  @override
  Future<AyarLocalizations> load(Locale locale) async {
    return AyarLocalizations(locale);
  }

  @override
  bool shouldReload(covariant LocalizationsDelegate<AyarLocalizations> old) =>
      false;
}

const Map<String, Map<String, String>> _localizedValues = {
  'Home': {'en': 'Home', 'ar': 'الرئيسية'},
  'Collection': {'en': 'Collection', 'ar': 'المجموعة'},
  'Vault': {'en': 'Vault', 'ar': 'الخزنة'},
  'Me': {'en': 'Me', 'ar': 'حسابي'},
  'My Profile': {'en': 'My Profile', 'ar': 'ملفي'},
  'Order History': {'en': 'Order History', 'ar': 'سجل الطلبات'},
  'Verification Status': {'en': 'Verification Status', 'ar': 'حالة التحقق'},
  'My Bank Accounts': {'en': 'My Bank Accounts', 'ar': 'حساباتي البنكية'},
  'Addresses': {'en': 'Addresses', 'ar': 'العناوين'},
  'Delivery Delegates': {'en': 'Delivery Delegates', 'ar': 'مندوبو التوصيل'},
  'Ayar24 Accounts': {'en': 'Ayar24 Accounts', 'ar': 'حسابات آيار24'},
  'Price Calculator': {'en': 'Price Calculator', 'ar': 'حاسبة الأسعار'},
  'About Us': {'en': 'About Us', 'ar': 'معلومات عنا'},
  'FAQs': {'en': 'FAQs', 'ar': 'الأسئلة الشائعة'},
  'Terms & Conditions': {'en': 'Terms & Conditions', 'ar': 'الشروط والأحكام'},
  'Privacy Policy': {'en': 'Privacy Policy', 'ar': 'سياسة الخصوصية'},
  'Language': {'en': 'Language', 'ar': 'اللغة'},
  'Security': {'en': 'Security', 'ar': 'الأمان'},
  'Switch Language': {'en': 'Switch Language', 'ar': 'تبديل اللغة'},
  'Add Account': {'en': 'Add Account', 'ar': 'إضافة حساب'},
  'Save Changes': {'en': 'Save Changes', 'ar': 'حفظ التغييرات'},
  'Add New Bank Account': {
    'en': 'Add New Bank Account',
    'ar': 'إضافة حساب بنكي جديد',
  },
  'Edit Bank Account': {'en': 'Edit Bank Account', 'ar': 'تعديل الحساب البنكي'},
  'Add Funds': {'en': 'Add Funds', 'ar': 'إضافة أموال'},
  'Withdraw Funds': {'en': 'Withdraw Funds', 'ar': 'سحب الأموال'},
  'Buy Gold': {'en': 'Buy Gold', 'ar': 'شراء الذهب'},
  'Sell Gold': {'en': 'Sell Gold', 'ar': 'بيع الذهب'},
  'Buy Silver': {'en': 'Buy Silver', 'ar': 'شراء الفضة'},
  'Sell Silver': {'en': 'Sell Silver', 'ar': 'بيع الفضة'},
  'Remove': {'en': 'Remove', 'ar': 'إزالة'},
  'Remove Address': {'en': 'Remove Address', 'ar': 'حذف العنوان'},
  'Edit': {'en': 'Edit', 'ar': 'تعديل'},
  'Edit Here': {'en': 'Edit Here', 'ar': 'تعديل الرقم'},
  'Enter OTP': {'en': 'Enter OTP', 'ar': 'أدخل رمز التحقق'},
  'Continue': {'en': 'Continue', 'ar': 'متابعة'},
  'Next': {'en': 'Next', 'ar': 'التالي'},
  'Switch': {'en': 'Switch', 'ar': 'تبديل'},
  'No Devices Found': {
    'en': 'No Devices Found',
    'ar': 'لا توجد أجهزة متصلة',
  },
  'Your Ayar account is not linked to any devices.': {
    'en': 'Your Ayar account is not linked to any devices.',
    'ar': 'حساب آيار الخاص بك غير مرتبط بأي أجهزة.',
  },
  'Refreshed Prices in 15 Secs': {
    'en': 'Refreshed Prices in 15 Secs',
    'ar': 'تحديث الأسعار خلال 15 ثانية',
  },
  'WORLD OF GOLD?': {'en': 'WORLD OF GOLD?', 'ar': 'عالم الذهب؟'},
  'In what language would like to experience the': {
    'en': 'In what language would like to experience the',
    'ar': 'بأي لغة ترغب بتجربة',
  },
  'I accept to the': {
    'en': 'I accept to the ',
    'ar': 'أوافق على ',
  },
  'terms & conditions': {
    'en': 'terms & conditions',
    'ar': 'الشروط والأحكام',
  },
  'for adding delivery delegates.': {
    'en': ' for adding delivery delegates.',
    'ar': ' لإضافة مندوبي التوصيل.',
  },
};
