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

  bool get isRtl => locale.languageCode == 'ar';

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
  bool get isRtl => l10n.isRtl;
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

/// All localized strings for the app
/// Format: 'key': {'en': 'English text', 'ar': 'Arabic text'}
const Map<String, Map<String, String>> _localizedValues = {
  // ═══════════════════════════════════════════════════════════════════════════
  // NAVIGATION & TABS
  // ═══════════════════════════════════════════════════════════════════════════
  'Home': {'en': 'Home', 'ar': 'الرئيسية'},
  'Collection': {'en': 'Collection', 'ar': 'المجموعة'},
  'Vault': {'en': 'Vault', 'ar': 'الخزنة'},
  'Me': {'en': 'Me', 'ar': 'حسابي'},
  'Profile': {'en': 'Profile', 'ar': 'الملف الشخصي'},

  // ═══════════════════════════════════════════════════════════════════════════
  // PROFILE MENU ITEMS
  // ═══════════════════════════════════════════════════════════════════════════
  'My Profile': {'en': 'My Profile', 'ar': 'ملفي الشخصي'},
  'Order History': {'en': 'Order History', 'ar': 'سجل الطلبات'},
  'Verification Status': {'en': 'Verification Status', 'ar': 'حالة التحقق'},
  'My Bank Accounts': {'en': 'My Bank Accounts', 'ar': 'حساباتي البنكية'},
  'Addresses': {'en': 'Addresses', 'ar': 'العناوين'},
  'Delivery Delegates': {'en': 'Delivery Delegates', 'ar': 'مندوبو التوصيل'},
  'Ayar24 Accounts': {'en': 'Ayar24 Accounts', 'ar': 'حسابات آيار24'},
  'Price Calculator': {'en': 'Price Calculator', 'ar': 'حاسبة الأسعار'},
  'About Us': {'en': 'About Us', 'ar': 'من نحن'},
  'FAQs': {'en': 'FAQs', 'ar': 'الأسئلة الشائعة'},
  'Terms & Conditions': {'en': 'Terms & Conditions', 'ar': 'الشروط والأحكام'},
  'Privacy Policy': {'en': 'Privacy Policy', 'ar': 'سياسة الخصوصية'},
  'Language': {'en': 'Language', 'ar': 'اللغة'},
  'Security': {'en': 'Security', 'ar': 'الأمان'},
  'Devices': {'en': 'Devices', 'ar': 'الأجهزة'},
  'Log Out': {'en': 'Log Out', 'ar': 'تسجيل الخروج'},

  // ═══════════════════════════════════════════════════════════════════════════
  // LANGUAGE SCREEN
  // ═══════════════════════════════════════════════════════════════════════════
  'Switch Language': {'en': 'Switch Language', 'ar': 'تبديل اللغة'},
  'Switch': {'en': 'Switch', 'ar': 'تبديل'},
  'WORLD OF GOLD?': {'en': 'WORLD OF GOLD?', 'ar': 'عالم الذهب؟'},
  'In what language would like to experience the': {
    'en': 'In what language would like to experience the',
    'ar': 'بأي لغة ترغب بتجربة',
  },
  'English': {'en': 'English', 'ar': 'الإنجليزية'},
  'Arabic': {'en': 'Arabic', 'ar': 'العربية'},

  // ═══════════════════════════════════════════════════════════════════════════
  // VAULT & WALLET
  // ═══════════════════════════════════════════════════════════════════════════
  'Fund Wallet': {'en': 'Fund Wallet', 'ar': 'محفظة الأموال'},
  'Gold Wallet': {'en': 'Gold Wallet', 'ar': 'محفظة الذهب'},
  'Silver Wallet': {'en': 'Silver Wallet', 'ar': 'محفظة الفضة'},
  'Balance': {'en': 'Balance', 'ar': 'الرصيد'},
  'Gold Balance': {'en': 'Gold Balance', 'ar': 'رصيد الذهب'},
  'Silver Balance': {'en': 'Silver Balance', 'ar': 'رصيد الفضة'},
  'Add Funds': {'en': 'Add Funds', 'ar': 'إضافة أموال'},
  'Withdraw': {'en': 'Withdraw', 'ar': 'سحب'},
  'Withdraw Funds': {'en': 'Withdraw Funds', 'ar': 'سحب الأموال'},
  'Buy': {'en': 'Buy', 'ar': 'شراء'},
  'Sell': {'en': 'Sell', 'ar': 'بيع'},
  'Buy Gold': {'en': 'Buy Gold', 'ar': 'شراء الذهب'},
  'Sell Gold': {'en': 'Sell Gold', 'ar': 'بيع الذهب'},
  'Buy Silver': {'en': 'Buy Silver', 'ar': 'شراء الفضة'},
  'Sell Silver': {'en': 'Sell Silver', 'ar': 'بيع الفضة'},
  'Buy Price': {'en': 'Buy Price', 'ar': 'سعر الشراء'},
  'Sell Price': {'en': 'Sell Price', 'ar': 'سعر البيع'},
  'Transactions': {'en': 'Transactions', 'ar': 'المعاملات'},
  'No transactions found': {'en': 'No transactions found', 'ar': 'لا توجد معاملات'},
  'Weight': {'en': 'Weight', 'ar': 'الوزن'},
  'Value': {'en': 'Value', 'ar': 'القيمة'},
  'Rate': {'en': 'Rate', 'ar': 'السعر'},
  'Date & Time': {'en': 'Date & Time', 'ar': 'التاريخ والوقت'},
  'Status': {'en': 'Status', 'ar': 'الحالة'},
  'Amount': {'en': 'Amount', 'ar': 'المبلغ'},
  'Description': {'en': 'Description', 'ar': 'الوصف'},

  // ═══════════════════════════════════════════════════════════════════════════
  // HOME SCREEN
  // ═══════════════════════════════════════════════════════════════════════════
  'Welcome': {'en': 'Welcome', 'ar': 'مرحباً'},
  'Good Morning': {'en': 'Good Morning', 'ar': 'صباح الخير'},
  'Good Afternoon': {'en': 'Good Afternoon', 'ar': 'مساء الخير'},
  'Good Evening': {'en': 'Good Evening', 'ar': 'مساء الخير'},
  'Live Prices': {'en': 'Live Prices', 'ar': 'الأسعار المباشرة'},
  'Gold': {'en': 'Gold', 'ar': 'ذهب'},
  'Silver': {'en': 'Silver', 'ar': 'فضة'},
  'Gold Prices': {'en': 'Gold Prices', 'ar': 'أسعار الذهب'},
  'Silver Prices': {'en': 'Silver Prices', 'ar': 'أسعار الفضة'},
  'Per Gram': {'en': 'Per Gram', 'ar': 'للجرام'},
  'Per Ounce': {'en': 'Per Ounce', 'ar': 'للأونصة'},
  '1D': {'en': '1D', 'ar': '١ي'},
  '1W': {'en': '1W', 'ar': '١أ'},
  '1M': {'en': '1M', 'ar': '١ش'},
  '3M': {'en': '3M', 'ar': '٣ش'},
  '6M': {'en': '6M', 'ar': '٦ش'},
  '1Y': {'en': '1Y', 'ar': '١س'},

  // ═══════════════════════════════════════════════════════════════════════════
  // AUTHENTICATION
  // ═══════════════════════════════════════════════════════════════════════════
  'Login': {'en': 'Login', 'ar': 'تسجيل الدخول'},
  'Sign Up': {'en': 'Sign Up', 'ar': 'إنشاء حساب'},
  'Register': {'en': 'Register', 'ar': 'التسجيل'},
  'Phone Number': {'en': 'Phone Number', 'ar': 'رقم الهاتف'},
  'Email': {'en': 'Email', 'ar': 'البريد الإلكتروني'},
  'Password': {'en': 'Password', 'ar': 'كلمة المرور'},
  'Confirm Password': {'en': 'Confirm Password', 'ar': 'تأكيد كلمة المرور'},
  'Forgot Password?': {'en': 'Forgot Password?', 'ar': 'نسيت كلمة المرور؟'},
  'Enter OTP': {'en': 'Enter OTP', 'ar': 'أدخل رمز التحقق'},
  'Verify': {'en': 'Verify', 'ar': 'تحقق'},
  'Resend OTP': {'en': 'Resend OTP', 'ar': 'إعادة إرسال الرمز'},
  'OTP sent successfully': {'en': 'OTP sent successfully', 'ar': 'تم إرسال رمز التحقق بنجاح'},

  // ═══════════════════════════════════════════════════════════════════════════
  // COMMON ACTIONS
  // ═══════════════════════════════════════════════════════════════════════════
  'Continue': {'en': 'Continue', 'ar': 'متابعة'},
  'Next': {'en': 'Next', 'ar': 'التالي'},
  'Back': {'en': 'Back', 'ar': 'رجوع'},
  'Cancel': {'en': 'Cancel', 'ar': 'إلغاء'},
  'Confirm': {'en': 'Confirm', 'ar': 'تأكيد'},
  'Save': {'en': 'Save', 'ar': 'حفظ'},
  'Save Changes': {'en': 'Save Changes', 'ar': 'حفظ التغييرات'},
  'Delete': {'en': 'Delete', 'ar': 'حذف'},
  'Edit': {'en': 'Edit', 'ar': 'تعديل'},
  'Edit Here': {'en': 'Edit Here', 'ar': 'تعديل هنا'},
  'Remove': {'en': 'Remove', 'ar': 'إزالة'},
  'Add': {'en': 'Add', 'ar': 'إضافة'},
  'Submit': {'en': 'Submit', 'ar': 'إرسال'},
  'Done': {'en': 'Done', 'ar': 'تم'},
  'Close': {'en': 'Close', 'ar': 'إغلاق'},
  'Yes': {'en': 'Yes', 'ar': 'نعم'},
  'No': {'en': 'No', 'ar': 'لا'},
  'OK': {'en': 'OK', 'ar': 'حسناً'},
  'Retry': {'en': 'Retry', 'ar': 'إعادة المحاولة'},
  'Refresh': {'en': 'Refresh', 'ar': 'تحديث'},
  'Search': {'en': 'Search', 'ar': 'بحث'},
  'Filter': {'en': 'Filter', 'ar': 'تصفية'},
  'Sort': {'en': 'Sort', 'ar': 'ترتيب'},
  'View All': {'en': 'View All', 'ar': 'عرض الكل'},
  'See More': {'en': 'See More', 'ar': 'المزيد'},
  'Copy': {'en': 'Copy', 'ar': 'نسخ'},
  'Copied!': {'en': 'Copied!', 'ar': 'تم النسخ!'},

  // ═══════════════════════════════════════════════════════════════════════════
  // BANK ACCOUNTS
  // ═══════════════════════════════════════════════════════════════════════════
  'Add Account': {'en': 'Add Account', 'ar': 'إضافة حساب'},
  'Add New Bank Account': {'en': 'Add New Bank Account', 'ar': 'إضافة حساب بنكي جديد'},
  'Edit Bank Account': {'en': 'Edit Bank Account', 'ar': 'تعديل الحساب البنكي'},
  'Bank': {'en': 'Bank', 'ar': 'البنك'},
  'Bank Name': {'en': 'Bank Name', 'ar': 'اسم البنك'},
  'Account Holder': {'en': 'Account Holder', 'ar': 'صاحب الحساب'},
  'Account Number': {'en': 'Account Number', 'ar': 'رقم الحساب'},
  'Account No.': {'en': 'Account No.', 'ar': 'رقم الحساب'},
  'IBAN': {'en': 'IBAN', 'ar': 'الآيبان'},
  'Swift Code': {'en': 'Swift Code', 'ar': 'رمز السويفت'},
  'Beneficiary Name': {'en': 'Beneficiary Name', 'ar': 'اسم المستفيد'},
  'Default Account': {'en': 'Default Account', 'ar': 'الحساب الافتراضي'},
  'Set as Default': {'en': 'Set as Default', 'ar': 'تعيين كافتراضي'},
  'No Bank Account Found!': {'en': 'No Bank Account Found!', 'ar': 'لم يتم العثور على حساب بنكي!'},
  'Oops!': {'en': 'Oops!', 'ar': 'عذراً!'},

  // ═══════════════════════════════════════════════════════════════════════════
  // ADDRESSES
  // ═══════════════════════════════════════════════════════════════════════════
  'Add Address': {'en': 'Add Address', 'ar': 'إضافة عنوان'},
  'Edit Address': {'en': 'Edit Address', 'ar': 'تعديل العنوان'},
  'Remove Address': {'en': 'Remove Address', 'ar': 'حذف العنوان'},
  'Address': {'en': 'Address', 'ar': 'العنوان'},
  'Name': {'en': 'Name', 'ar': 'الاسم'},
  'Phone': {'en': 'Phone', 'ar': 'الهاتف'},
  'City': {'en': 'City', 'ar': 'المدينة'},
  'Area': {'en': 'Area', 'ar': 'المنطقة'},
  'Block': {'en': 'Block', 'ar': 'القطعة'},
  'Street': {'en': 'Street', 'ar': 'الشارع'},
  'Building': {'en': 'Building', 'ar': 'المبنى'},
  'Floor': {'en': 'Floor', 'ar': 'الطابق'},
  'Apartment': {'en': 'Apartment', 'ar': 'الشقة'},
  'No Addresses Found!': {'en': 'No Addresses Found!', 'ar': 'لم يتم العثور على عناوين!'},
  'Default Address': {'en': 'Default Address', 'ar': 'العنوان الافتراضي'},

  // ═══════════════════════════════════════════════════════════════════════════
  // DELIVERY DELEGATES
  // ═══════════════════════════════════════════════════════════════════════════
  'Add Delegate': {'en': 'Add Delegate', 'ar': 'إضافة مندوب'},
  'Edit Delegate': {'en': 'Edit Delegate', 'ar': 'تعديل المندوب'},
  'Remove Delegate': {'en': 'Remove Delegate', 'ar': 'حذف المندوب'},
  'Primary Delegate': {'en': 'Primary Delegate', 'ar': 'المندوب الرئيسي'},
  'Delivery Delegate': {'en': 'Delivery Delegate', 'ar': 'مندوب التوصيل'},
  'No Delegates Found!': {'en': 'No Delegates Found!', 'ar': 'لم يتم العثور على مندوبين!'},
  'Civil ID': {'en': 'Civil ID', 'ar': 'البطاقة المدنية'},
  'ID Document': {'en': 'ID Document', 'ar': 'وثيقة الهوية'},
  'I accept to the': {'en': 'I accept to the ', 'ar': 'أوافق على '},
  'terms & conditions': {'en': 'terms & conditions', 'ar': 'الشروط والأحكام'},
  'for adding delivery delegates.': {
    'en': ' for adding delivery delegates.',
    'ar': ' لإضافة مندوبي التوصيل.',
  },

  // ═══════════════════════════════════════════════════════════════════════════
  // VERIFICATION
  // ═══════════════════════════════════════════════════════════════════════════
  'Verified': {'en': 'Verified', 'ar': 'تم التحقق'},
  'Pending': {'en': 'Pending', 'ar': 'قيد الانتظار'},
  'Approved': {'en': 'Approved', 'ar': 'تمت الموافقة'},
  'Rejected': {'en': 'Rejected', 'ar': 'مرفوض'},
  'Requested': {'en': 'Requested', 'ar': 'تم الطلب'},
  'Tier 1': {'en': 'Tier 1', 'ar': 'المستوى ١'},
  'Tier 2': {'en': 'Tier 2', 'ar': 'المستوى ٢'},
  'Tier 3': {'en': 'Tier 3', 'ar': 'المستوى ٣'},
  'Proceed to Tier 2 Verification': {
    'en': 'Proceed to Tier 2 Verification',
    'ar': 'المتابعة للتحقق من المستوى ٢',
  },

  // ═══════════════════════════════════════════════════════════════════════════
  // SECURITY
  // ═══════════════════════════════════════════════════════════════════════════
  'Face ID / Biometrics': {'en': 'Face ID / Biometrics', 'ar': 'بصمة الوجه / البيومترية'},
  'App Startup': {'en': 'App Startup', 'ar': 'بدء التطبيق'},
  'Vault Accessibility': {'en': 'Vault Accessibility', 'ar': 'الوصول للخزنة'},
  'OTP Verification': {'en': 'OTP Verification', 'ar': 'التحقق برمز OTP'},
  'Jewellery Checkout': {'en': 'Jewellery Checkout', 'ar': 'شراء المجوهرات'},

  // ═══════════════════════════════════════════════════════════════════════════
  // DEVICES
  // ═══════════════════════════════════════════════════════════════════════════
  'No Devices Found': {'en': 'No Devices Found', 'ar': 'لا توجد أجهزة'},
  'Your Ayar account is not linked to any devices.': {
    'en': 'Your Ayar account is not linked to any devices.',
    'ar': 'حساب آيار الخاص بك غير مرتبط بأي أجهزة.',
  },
  'This Device': {'en': 'This Device', 'ar': 'هذا الجهاز'},
  'Last Activity': {'en': 'Last Activity', 'ar': 'آخر نشاط'},
  'Location': {'en': 'Location', 'ar': 'الموقع'},

  // ═══════════════════════════════════════════════════════════════════════════
  // MY PROFILE
  // ═══════════════════════════════════════════════════════════════════════════
  'Full Name': {'en': 'Full Name', 'ar': 'الاسم الكامل'},
  'Contact': {'en': 'Contact', 'ar': 'التواصل'},
  'Civil ID Number': {'en': 'Civil ID Number', 'ar': 'رقم البطاقة المدنية'},
  'Civil ID Image': {'en': 'Civil ID Image', 'ar': 'صورة البطاقة المدنية'},

  // ═══════════════════════════════════════════════════════════════════════════
  // COLLECTION
  // ═══════════════════════════════════════════════════════════════════════════
  'Jewellery': {'en': 'Jewellery', 'ar': 'المجوهرات'},
  'All': {'en': 'All', 'ar': 'الكل'},
  'Rings': {'en': 'Rings', 'ar': 'الخواتم'},
  'Necklaces': {'en': 'Necklaces', 'ar': 'القلائد'},
  'Bracelets': {'en': 'Bracelets', 'ar': 'الأساور'},
  'Earrings': {'en': 'Earrings', 'ar': 'الأقراط'},
  'Add to Cart': {'en': 'Add to Cart', 'ar': 'أضف للسلة'},
  'Buy Now': {'en': 'Buy Now', 'ar': 'اشتري الآن'},
  'Out of Stock': {'en': 'Out of Stock', 'ar': 'نفذ المخزون'},
  'In Stock': {'en': 'In Stock', 'ar': 'متوفر'},
  'Product Details': {'en': 'Product Details', 'ar': 'تفاصيل المنتج'},
  'Reviews': {'en': 'Reviews', 'ar': 'التقييمات'},

  // ═══════════════════════════════════════════════════════════════════════════
  // ORDERS
  // ═══════════════════════════════════════════════════════════════════════════
  'Order': {'en': 'Order', 'ar': 'الطلب'},
  'Order ID': {'en': 'Order ID', 'ar': 'رقم الطلب'},
  'Order Type': {'en': 'Order Type', 'ar': 'نوع الطلب'},
  'Order Status': {'en': 'Order Status', 'ar': 'حالة الطلب'},
  'Order Date': {'en': 'Order Date', 'ar': 'تاريخ الطلب'},
  'Completed': {'en': 'Completed', 'ar': 'مكتمل'},
  'Processing': {'en': 'Processing', 'ar': 'قيد المعالجة'},
  'Shipped': {'en': 'Shipped', 'ar': 'تم الشحن'},
  'Delivered': {'en': 'Delivered', 'ar': 'تم التوصيل'},
  'Cancelled': {'en': 'Cancelled', 'ar': 'ملغي'},
  'No orders found': {'en': 'No orders found', 'ar': 'لا توجد طلبات'},

  // ═══════════════════════════════════════════════════════════════════════════
  // ERRORS & MESSAGES
  // ═══════════════════════════════════════════════════════════════════════════
  'Error': {'en': 'Error', 'ar': 'خطأ'},
  'Success': {'en': 'Success', 'ar': 'نجاح'},
  'Warning': {'en': 'Warning', 'ar': 'تحذير'},
  'Info': {'en': 'Info', 'ar': 'معلومات'},
  'Loading...': {'en': 'Loading...', 'ar': 'جاري التحميل...'},
  'Please wait...': {'en': 'Please wait...', 'ar': 'الرجاء الانتظار...'},
  'Something went wrong': {'en': 'Something went wrong', 'ar': 'حدث خطأ ما'},
  'No internet connection': {'en': 'No internet connection', 'ar': 'لا يوجد اتصال بالإنترنت'},
  'Please try again': {'en': 'Please try again', 'ar': 'الرجاء المحاولة مرة أخرى'},
  'Session expired': {'en': 'Session expired', 'ar': 'انتهت الجلسة'},
  'Please login again': {'en': 'Please login again', 'ar': 'الرجاء تسجيل الدخول مرة أخرى'},
  'Insufficient balance': {'en': 'Insufficient balance', 'ar': 'رصيد غير كافٍ'},
  'Please enter an amount': {'en': 'Please enter an amount', 'ar': 'الرجاء إدخال المبلغ'},
  'Please enter a valid amount': {'en': 'Please enter a valid amount', 'ar': 'الرجاء إدخال مبلغ صحيح'},
  'Please enter weight': {'en': 'Please enter weight', 'ar': 'الرجاء إدخال الوزن'},
  'Please enter weight to buy': {'en': 'Please enter weight to buy', 'ar': 'الرجاء إدخال الوزن للشراء'},
  'Please enter weight to sell': {'en': 'Please enter weight to sell', 'ar': 'الرجاء إدخال الوزن للبيع'},

  // ═══════════════════════════════════════════════════════════════════════════
  // PRICE CALCULATOR
  // ═══════════════════════════════════════════════════════════════════════════
  'Calculate': {'en': 'Calculate', 'ar': 'احسب'},
  'Enter Weight': {'en': 'Enter Weight', 'ar': 'أدخل الوزن'},
  'Karat': {'en': 'Karat', 'ar': 'القيراط'},
  '24K': {'en': '24K', 'ar': '٢٤ قيراط'},
  '22K': {'en': '22K', 'ar': '٢٢ قيراط'},
  '21K': {'en': '21K', 'ar': '٢١ قيراط'},
  '18K': {'en': '18K', 'ar': '١٨ قيراط'},

  // ═══════════════════════════════════════════════════════════════════════════
  // COUNTDOWN & REFRESH
  // ═══════════════════════════════════════════════════════════════════════════
  'Refreshed Prices in 15 Secs': {
    'en': 'Refreshed Prices in 15 Secs',
    'ar': 'تحديث الأسعار خلال 15 ثانية',
  },
  'Refreshing...': {'en': 'Refreshing...', 'ar': 'جاري التحديث...'},
  'Updated': {'en': 'Updated', 'ar': 'تم التحديث'},

  // ═══════════════════════════════════════════════════════════════════════════
  // PAYMENT
  // ═══════════════════════════════════════════════════════════════════════════
  'Payment': {'en': 'Payment', 'ar': 'الدفع'},
  'Payment Successful': {'en': 'Payment Successful', 'ar': 'تم الدفع بنجاح'},
  'Payment Failed': {'en': 'Payment Failed', 'ar': 'فشل الدفع'},
  'Payment Processing': {'en': 'Payment Processing', 'ar': 'جاري معالجة الدفع'},
  'Total': {'en': 'Total', 'ar': 'الإجمالي'},
  'Subtotal': {'en': 'Subtotal', 'ar': 'المجموع الفرعي'},
  'Tax': {'en': 'Tax', 'ar': 'الضريبة'},
  'Discount': {'en': 'Discount', 'ar': 'الخصم'},

  // ═══════════════════════════════════════════════════════════════════════════
  // MISC
  // ═══════════════════════════════════════════════════════════════════════════
  'KD': {'en': 'KD', 'ar': 'د.ك'},
  'gm': {'en': 'gm', 'ar': 'جم'},
  'Grams': {'en': 'Grams', 'ar': 'جرام'},
  'oz': {'en': 'oz', 'ar': 'أونصة'},
  'Our Story': {'en': 'Our Story', 'ar': 'قصتنا'},
  'Please login to continue': {'en': 'Please login to continue', 'ar': 'الرجاء تسجيل الدخول للمتابعة'},
  'Guest': {'en': 'Guest', 'ar': 'زائر'},
};
