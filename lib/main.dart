import 'package:ayar_app/features/home/view/home_orchestrator.dart';
import 'package:ayar_app/router/app_router.dart';
import 'package:ayar_app/theme/ayar_theme.dart';
import 'package:ayar_app/utils/i18n.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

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
  runApp(const AyarApp());
}

class AyarApp extends StatefulWidget {
  const AyarApp({super.key});

  @override
  State<AyarApp> createState() => _AyarAppState();
}

class _AyarAppState extends State<AyarApp> {
  late final AppRouter _router;
  late final LanguageController _languageController;

  @override
  void initState() {
    super.initState();
    _router = AppRouter();
    _languageController = LanguageController();
  }

  @override
  void dispose() {
    _languageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _languageController,
      builder: (context, _) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'Ayar',
          theme: AyarTheme.theme,
          home: HomeOrchestrator(
            router: _router,
            languageController: _languageController,
          ),
          builder: (context, child) => AnnotatedRegion<SystemUiOverlayStyle>(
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
      },
    );
  }
}
