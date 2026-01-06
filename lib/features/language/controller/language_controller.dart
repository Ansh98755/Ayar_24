import 'package:ayar_app/features/language/repository/language_repository.dart';
import 'package:ayar_app/utils/i18n.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';

part 'language_controller.g.dart';

/// Key used for persisting language preference
const String _kLanguageKey = 'app_language';

@Riverpod(keepAlive: true)
class LanguageController extends _$LanguageController {
  @override
  AppLang build() {
    // Load saved language preference asynchronously
    _loadSavedLanguage();
    return AppLang.en; // Default to English
  }

  /// Load saved language from SharedPreferences
  Future<void> _loadSavedLanguage() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedCode = prefs.getString(_kLanguageKey);
      if (savedCode != null) {
        final lang = savedCode == 'ar' ? AppLang.ar : AppLang.en;
        if (state != lang) {
          state = lang;
          debugPrint('[LANGUAGE] Loaded saved language: ${lang.label}');
        }
      }
    } catch (e) {
      debugPrint('[LANGUAGE] Error loading saved language: $e');
    }
  }

  /// Select and persist a new language
  Future<void> select(AppLang lang) async {
    if (state == lang) return;
    
    final previousLang = state;
    state = lang;
    debugPrint('[LANGUAGE] Language changed: ${previousLang.label} → ${lang.label}');

    // Persist to local storage
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_kLanguageKey, lang == AppLang.ar ? 'ar' : 'en');
      debugPrint('[LANGUAGE] Language persisted to storage');
    } catch (e) {
      debugPrint('[LANGUAGE] Error persisting language: $e');
    }

    // Sync with backend (best-effort, doesn't block UI)
    try {
      final repo = ref.read(languageRepositoryProvider);
      await repo.setLanguage(lang);
      debugPrint('[LANGUAGE] Language synced with backend');
    } catch (e) {
      debugPrint('[LANGUAGE] Error syncing language with backend: $e');
      // Ignore failures here; the local language is already applied.
    }
  }

  /// Toggle between English and Arabic
  void toggle() {
    select(state == AppLang.en ? AppLang.ar : AppLang.en);
  }

  /// Check if current language is RTL
  bool get isRtl => state.isRtl;

  /// Get current locale
  Locale get locale => state.locale;
}
