import 'package:ayar_app/core/providers/app_router_provider.dart';
import 'package:ayar_app/features/home/view/home_orchestrator.dart';
import 'package:ayar_app/features/language/controller/language_controller.dart';
import 'package:ayar_app/l10n/ayar_localizations.dart';
import 'package:ayar_app/theme/ayar_theme.dart';
import 'package:ayar_app/ui/ayar_material.dart';
import 'package:ayar_app/utils/i18n.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  const overlay = SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
    statusBarBrightness: Brightness.dark,
    systemNavigationBarColor: AyarTheme.charcoal,
    systemNavigationBarIconBrightness: Brightness.light,
  );
  SystemChrome.setSystemUIOverlayStyle(overlay);
  runApp(const ProviderScope(child: AyarApp()));
}

class AyarApp extends ConsumerWidget {
  const AyarApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);
    final lang = ref.watch(languageControllerProvider);
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Ayar',
      theme: AyarTheme.theme,
      locale: lang.locale,
      supportedLocales: AyarLocalizations.supportedLocales,
      localizationsDelegates: const [
        AyarLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: HomeOrchestrator(router: router),
      builder:
          (context, child) => AnnotatedRegion<SystemUiOverlayStyle>(
            value: const SystemUiOverlayStyle(
              statusBarColor: Colors.transparent,
              statusBarIconBrightness: Brightness.light,
              statusBarBrightness: Brightness.dark,
              systemNavigationBarColor: AyarTheme.charcoal,
              systemNavigationBarIconBrightness: Brightness.light,
            ),
            child: child ?? const SizedBox.shrink(),
          ),
    );
  }
}
