import 'package:flutter/widgets.dart';

enum AppLang { en, ar }

extension AppLangX on AppLang {
  TextDirection get textDirection => this == AppLang.ar ? TextDirection.rtl : TextDirection.ltr;
  Locale get locale => this == AppLang.ar ? const Locale('ar') : const Locale('en');
  bool get isRtl => this == AppLang.ar;
  String get label => this == AppLang.ar ? 'العربي' : 'English';
  String get secondaryLabel => this == AppLang.ar ? 'العربي' : 'English';
}

class LanguageController extends ValueNotifier<AppLang> {
  LanguageController([AppLang initial = AppLang.en]) : super(initial);

  void select(AppLang lang) {
    if (value == lang) return;
    value = lang;
  }
}
