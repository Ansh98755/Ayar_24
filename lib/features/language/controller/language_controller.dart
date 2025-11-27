import 'package:ayar_app/features/language/repository/language_repository.dart';
import 'package:ayar_app/utils/i18n.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'language_controller.g.dart';

@Riverpod(keepAlive: true)
class LanguageController extends _$LanguageController {
  @override
  AppLang build() => AppLang.en;

  Future<void> select(AppLang lang) async {
    if (state == lang) return;
    state = lang;
    // Best-effort sync with backend; UI language is updated immediately
    // regardless of network result.
    try {
      final repo = ref.read(languageRepositoryProvider);
      await repo.setLanguage(lang);
    } catch (_) {
      // Ignore failures here; the local language is already applied.
    }
  }
}
