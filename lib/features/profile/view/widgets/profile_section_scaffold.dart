import 'package:ayar_app/features/chat/view/gold_gpt_bottom_sheet.dart';
import 'package:ayar_app/features/main_screen/widgets/main_screen_app_bar.dart';
import 'package:ayar_app/features/collection/view/screens/cart_screen.dart';
import 'package:ayar_app/theme/ayar_theme.dart';
import 'package:ayar_app/ui/ayar_material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'profile_section_header.dart';

class ProfileSectionScaffold extends StatelessWidget {
  const ProfileSectionScaffold({
    super.key,
    required this.title,
    this.icon,
    this.iconAssetPath,
    required this.child,
    this.onRefresh,
    this.refreshLabel,
    this.countdownSeconds,
    this.actions = const <Widget>[],
    this.backgroundImagePath,
  }) : assert(
         icon != null || iconAssetPath != null,
         'Either icon or iconAssetPath must be provided',
       );

  final String title;
  final IconData? icon;
  final String? iconAssetPath;
  final Widget child;
  final VoidCallback? onRefresh;
  final String? refreshLabel;
  final int? countdownSeconds;
  final List<Widget> actions;
  final String? backgroundImagePath;

  @override
  Widget build(BuildContext context) {
    // Debug logging
    if (kDebugMode) {
      print(
        '[ProfileSectionScaffold] Building with backgroundImagePath: $backgroundImagePath',
      );
      print(
        '[ProfileSectionScaffold] Scaffold backgroundColor: ${backgroundImagePath != null ? "transparent" : "charcoal"}',
      );
    }

    return Scaffold(
      backgroundColor:
          AyarTheme.charcoal, // Always charcoal to match other screens
      body: Stack(
        children: [
          // Background image covering full screen width and height (from SafeArea start)
          if (backgroundImagePath != null)
            Builder(
              builder: (context) {
                final screenWidth = MediaQuery.of(context).size.width;
                final screenHeight = MediaQuery.of(context).size.height;
                final safeAreaTop = MediaQuery.of(context).padding.top;

                if (kDebugMode) {
                  print(
                    '[ProfileSectionScaffold] Rendering background image: $backgroundImagePath',
                  );
                  print(
                    '[ProfileSectionScaffold] Screen size: ${screenWidth}x${screenHeight}, SafeArea top: $safeAreaTop',
                  );
                }

                return Positioned(
                  left: 0,
                  right: 0,
                  top: safeAreaTop,
                  bottom: 0,
                  child: Stack(
                    children: [
                      SizedBox(
                        width: screenWidth,
                        height: screenHeight - safeAreaTop,
                        child: Image.asset(
                          backgroundImagePath!,
                          fit: BoxFit.cover,
                          width: screenWidth,
                          height: screenHeight - safeAreaTop,
                          frameBuilder: (
                            context,
                            child,
                            frame,
                            wasSynchronouslyLoaded,
                          ) {
                            if (kDebugMode) {
                              if (wasSynchronouslyLoaded) {
                                print(
                                  '[ProfileSectionScaffold] Image loaded synchronously',
                                );
                              } else if (frame != null) {
                                print(
                                  '[ProfileSectionScaffold] Image frame loaded successfully',
                                );
                              } else {
                                print(
                                  '[ProfileSectionScaffold] Image frame is null (still loading)',
                                );
                              }
                            }
                            // Show image even while loading, or show a placeholder
                            if (frame == null && !wasSynchronouslyLoaded) {
                              return Container(
                                color: AyarTheme.charcoal.withOpacity(0.5),
                                child: Center(
                                  child: CircularProgressIndicator(
                                    color: AyarTheme.gold,
                                  ),
                                ),
                              );
                            }
                            return child;
                          },
                          errorBuilder: (context, error, stackTrace) {
                            if (kDebugMode) {
                              print(
                                '[ProfileSectionScaffold] ERROR loading image: $error',
                              );
                              print(
                                '[ProfileSectionScaffold] Image path: $backgroundImagePath',
                              );
                              print(
                                '[ProfileSectionScaffold] Error type: ${error.runtimeType}',
                              );
                              print(
                                '[ProfileSectionScaffold] Stack trace: $stackTrace',
                              );
                            }
                            return Container(
                              color: Colors.red.withOpacity(
                                0.3,
                              ), // Red tint to show error
                              child: Center(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.error,
                                      color: Colors.red,
                                      size: 48,
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      'Image Error',
                                      style: TextStyle(color: Colors.red),
                                    ),
                                    if (kDebugMode) ...[
                                      const SizedBox(height: 8),
                                      Padding(
                                        padding: const EdgeInsets.all(8.0),
                                        child: Text(
                                          'Path: $backgroundImagePath',
                                          style: TextStyle(
                                            color: Colors.red,
                                            fontSize: 14.sp,
                                          ), // Increased from 10 to 14.sp
                                          textAlign: TextAlign.center,
                                        ),
                                      ),
                                      Padding(
                                        padding: const EdgeInsets.all(8.0),
                                        child: Text(
                                          error.toString(),
                                          style: TextStyle(
                                            color: Colors.red,
                                            fontSize: 14.sp,
                                          ), // Increased from 10 to 14.sp
                                          textAlign: TextAlign.center,
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                      // Semi-transparent overlay to improve readability
                      Positioned.fill(
                        child: Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                AyarTheme.charcoal.withOpacity(0.3),
                                AyarTheme.charcoal.withOpacity(0.5),
                                AyarTheme.charcoal.withOpacity(0.7),
                              ],
                              stops: const [0.0, 0.5, 1.0],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          // Content above background
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // MainScreenAppBar - matches collection tab positioning exactly
              MainScreenAppBar(
                onRefresh: onRefresh,
                countdownSeconds: countdownSeconds,
                onCartTap: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const CartScreen()),
                ),
                onGoldTap: () => GoldGptBottomSheet.show(context),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 0),
                child: ProfileSectionHeader(
                  icon: icon,
                  iconAssetPath: iconAssetPath,
                  title: title,
                  actions: actions,
                ),
              ),

              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: child,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
