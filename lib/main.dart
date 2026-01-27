import 'package:ayar_app/core/providers/app_router_provider.dart';
import 'package:ayar_app/features/home/view/home_orchestrator.dart';
import 'package:ayar_app/features/language/controller/language_controller.dart';
import 'package:ayar_app/features/notifications/service/onesignal_service.dart';
import 'package:ayar_app/theme/ayar_theme.dart';
import 'package:ayar_app/ui/ayar_material.dart';
import 'package:ayar_app/utils/i18n.dart';
import 'package:device_preview/device_preview.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize OneSignal before runApp
  await OneSignalService.instance.initialize();
  
  const overlay = SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
    statusBarBrightness: Brightness.dark,
    systemNavigationBarColor: AyarTheme.charcoal,
    systemNavigationBarIconBrightness: Brightness.light,
  );
  SystemChrome.setSystemUIOverlayStyle(overlay);

  runApp(
    DevicePreview(
      enabled: false, // Enable only in debug mode
      builder: (context) => const ProviderScope(child: AyarApp()),
    ),
  );
}

class AyarApp extends ConsumerWidget {
  const AyarApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);
    final lang = ref.watch(languageControllerProvider);
    return ScreenUtilInit(
      // Design size - Figma design layout (440x956)
      // This matches the exact Figma design specifications
      designSize: const Size(440, 956),
      // Minimum text adapt - enables font scaling
      minTextAdapt: true,
      // Split screen mode - better for tablets
      splitScreenMode: true,
      // Use builder to wrap MaterialApp
      builder: (context, child) {
        // Debug: Log ScreenUtil initialization
        if (kDebugMode) {
          final screenWidth = MediaQuery.of(context).size.width;
          final screenHeight = MediaQuery.of(context).size.height;
          final scaleWidth = screenWidth / 440.0;
          final scaleHeight = screenHeight / 956.0;
          print('═══════════════════════════════════════════════════════════');
          print('[ScreenUtilInit] INITIALIZATION:');
          print('  Screen Width: $screenWidth');
          print('  Screen Height: $screenHeight');
          print('  Design Size: 440x956 (Figma)');
          print('  Scale Width: $scaleWidth');
          print('  Scale Height: $scaleHeight');
          print('  Example 12.sp = ${12.sp}');
          print('  Example 24.sp = ${24.sp}');
          print('  Example 28.sp = ${28.sp}');
          print('═══════════════════════════════════════════════════════════');
        }
        return MaterialApp(
          useInheritedMediaQuery: true,
          locale: DevicePreview.locale(context) ?? lang.locale,
          builder: (context, child) {
            // Apply DevicePreview builder first
            final devicePreviewChild = DevicePreview.appBuilder(context, child);
            // Then wrap with SystemUiOverlayStyle
            return AnnotatedRegion<SystemUiOverlayStyle>(
              value: const SystemUiOverlayStyle(
                statusBarColor: Colors.transparent,
                statusBarIconBrightness: Brightness.light,
                statusBarBrightness: Brightness.dark,
                systemNavigationBarColor: AyarTheme.charcoal,
                systemNavigationBarIconBrightness: Brightness.light,
              ),
              child: devicePreviewChild,
            );
          },
          debugShowCheckedModeBanner: false,
          title: 'Ayar',
          theme: AyarTheme.theme,
          supportedLocales: AyarLocalizations.supportedLocales,
          localizationsDelegates: const [
            AyarLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          home: HomeOrchestrator(router: router),
        );
      },
    );
  }
}
