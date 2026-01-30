import 'package:ayar_app/features/main_screen/controller/main_navigation_controller.dart';
import 'package:ayar_app/features/main_screen/tabs/collection_tab.dart';
import 'package:ayar_app/features/main_screen/tabs/home_tab.dart';
import 'package:ayar_app/features/main_screen/tabs/profile_tab.dart';
import 'package:ayar_app/features/main_screen/tabs/vault_tab.dart';
import 'package:ayar_app/features/collection/providers/category_providers.dart';
import 'package:ayar_app/l10n/ayar_localizations.dart';
import 'package:ayar_app/theme/ayar_theme.dart';
import 'package:ayar_app/ui/ayar_material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class MainScreen extends ConsumerWidget {
  const MainScreen({super.key});

  static const _tabs = [HomeTab(), CollectionTab(), VaultTab(), ProfileTab()];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final index = ref.watch(mainNavigationControllerProvider);
    final notifier = ref.read(mainNavigationControllerProvider.notifier);

    return WillPopScope(
      onWillPop: () async {
        debugPrint(
          '[HARDWARE_BACK] ════════════════════════════════════════════════════',
        );
        debugPrint(
          '[HARDWARE_BACK] Hardware back button pressed in MainScreen',
        );

        // Check current state when back button is pressed
        final currentIndex = ref.read(mainNavigationControllerProvider);
        final currentSelectedCategory = ref.read(
          selectedCollectionCategoryProvider,
        );

        debugPrint('[HARDWARE_BACK] Current tab index: $currentIndex');
        debugPrint(
          '[HARDWARE_BACK] Is Collection tab (index 1): ${currentIndex == 1}',
        );
        debugPrint(
          '[HARDWARE_BACK] Selected category: ${currentSelectedCategory?.name ?? "null"}',
        );
        debugPrint(
          '[HARDWARE_BACK] Has selected category: ${currentSelectedCategory != null}',
        );

        // Handle hardware back button when on Collection tab (index 1) with selected category
        if (currentIndex == 1 && currentSelectedCategory != null) {
          debugPrint(
            '[HARDWARE_BACK] ✓ Condition met: On Collection tab with selected category',
          );
          debugPrint(
            '[HARDWARE_BACK] Clearing selected category to return to category grid',
          );

          // Clear the selected category to go back to category grid
          ref.read(selectedCollectionCategoryProvider.notifier).state = null;

          debugPrint('[HARDWARE_BACK] Selected category cleared');
          debugPrint(
            '[HARDWARE_BACK] Returning false to prevent app minimization',
          );
          debugPrint(
            '[HARDWARE_BACK] ════════════════════════════════════════════════════',
          );

          return false; // Prevent default back behavior since we handled it
        }

        debugPrint(
          '[HARDWARE_BACK] ✗ Condition not met: Not handling back button',
        );
        debugPrint(
          '[HARDWARE_BACK] Returning true to allow default back behavior',
        );
        debugPrint(
          '[HARDWARE_BACK] ════════════════════════════════════════════════════',
        );

        // Allow default back behavior (app will minimize if at root)
        return true;
      },
      child: Scaffold(
        backgroundColor: AyarTheme.charcoal,
        body: IndexedStack(index: index, children: _tabs),
        bottomNavigationBar: SafeArea(
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: 10.w,
            ), // Responsive padding
            child: Material(
              color: AyarTheme.surface,
              borderRadius: BorderRadius.circular(
                16.r,
              ), // Responsive border radius
              clipBehavior: Clip.antiAlias,
              child: SizedBox(
                height: 72.h, // Responsive height
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: List.generate(_navItems.length, (i) {
                    final item = _navItems[i];
                    final active = i == index;
                    final iconSize = 24.w; // Responsive icon size
                    return Expanded(
                      child: Semantics(
                        selected: active,
                        label: context.tr(item.label),
                        button: true,
                        child: InkWell(
                          onTap: () => notifier.setIndex(i),
                          borderRadius: BorderRadius.circular(
                            16.r,
                          ), // Responsive border radius
                          splashColor: Colors.transparent,
                          highlightColor: Colors.transparent,
                          child: Center(
                            child: Image.asset(
                              active
                                  ? item.activeAssetPath
                                  : item.inactiveAssetPath,
                              width: iconSize,
                              height: iconSize,
                              fit: BoxFit.contain,
                            ),
                          ),
                        ),
                      ),
                    );
                  }),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItem {
  const _NavItem(this.activeAssetPath, this.inactiveAssetPath, this.label);

  final String activeAssetPath;
  final String inactiveAssetPath;
  final String label;
}

const _navItems = [
  _NavItem('assets/icons/active_home.png', 'assets/icons/home.png', 'Home'),
  _NavItem(
    'assets/icons/active_cart.png',
    'assets/icons/cart.png',
    'Collection',
  ),
  _NavItem('assets/icons/active_vault.png', 'assets/icons/vault.png', 'Vault'),
  _NavItem('assets/icons/active_profile.png', 'assets/icons/profile.png', 'Me'),
];
