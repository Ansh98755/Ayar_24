import 'package:ayar_app/features/main_screen/controller/main_navigation_controller.dart';
import 'package:ayar_app/features/main_screen/tabs/collection_tab.dart';
import 'package:ayar_app/features/main_screen/tabs/home_tab.dart';
import 'package:ayar_app/features/main_screen/tabs/profile_tab.dart';
import 'package:ayar_app/features/main_screen/tabs/vault_tab.dart';
import 'package:ayar_app/l10n/ayar_localizations.dart';
import 'package:ayar_app/theme/ayar_theme.dart';
import 'package:ayar_app/ui/ayar_material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class MainScreen extends ConsumerWidget {
  const MainScreen({super.key});

  static const _tabs = [HomeTab(), CollectionTab(), VaultTab(), ProfileTab()];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final index = ref.watch(mainNavigationControllerProvider);
    final notifier = ref.read(mainNavigationControllerProvider.notifier);
    return Scaffold(
      backgroundColor: AyarTheme.charcoal,
      body: IndexedStack(index: index, children: _tabs),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 10.w), // Responsive padding
          child: Material(
            color: AyarTheme.surface,
            borderRadius: BorderRadius.circular(16.r), // Responsive border radius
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
                        borderRadius: BorderRadius.circular(16.r), // Responsive border radius
                        splashColor: Colors.transparent,
                        highlightColor: Colors.transparent,
                        child: Center(
                          child: Image.asset(
                            active ? item.activeAssetPath : item.inactiveAssetPath,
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
  _NavItem('assets/icons/active_cart.png', 'assets/icons/cart.png', 'Collection'),
  _NavItem('assets/icons/active_vault.png', 'assets/icons/vault.png', 'Vault'),
  _NavItem('assets/icons/active_profile.png', 'assets/icons/profile.png', 'Me'),
];
