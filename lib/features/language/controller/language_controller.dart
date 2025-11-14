import 'package:ayar_app/utils/i18n.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'language_controller.g.dart';

@Riverpod(keepAlive: true)
class LanguageController extends _$LanguageController {
  @override
  AppLang build() => AppLang.en;

  void select(AppLang lang) {
    if (state == lang) return;
    state = lang;
  }
}
