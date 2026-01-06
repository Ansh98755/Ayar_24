import 'package:ayar_app/features/main_screen/controller/main_navigation_controller.dart';
import 'package:ayar_app/features/main_screen/tabs/collection_tab.dart';
import 'package:ayar_app/features/main_screen/tabs/home_tab.dart';
import 'package:ayar_app/features/main_screen/tabs/profile_tab.dart';
import 'package:ayar_app/features/main_screen/tabs/vault_tab.dart';
import 'package:ayar_app/l10n/ayar_localizations.dart';
import 'package:ayar_app/theme/ayar_theme.dart';
import 'package:ayar_app/ui/ayar_material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class MainScreen extends ConsumerWidget {
  const MainScreen({super.key});

  static const _tabs = [HomeTab(), CollectionTab(), VaultTab(), ProfileTab()];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final index = ref.watch(mainNavigationControllerProvider);
    final direction = Directionality.of(context);
    final notifier = ref.read(mainNavigationControllerProvider.notifier);
    return Scaffold(
      backgroundColor: AyarTheme.charcoal,
      body: IndexedStack(index: index, children: _tabs),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: Material(
            color: AyarTheme.surface,
            borderRadius: BorderRadius.circular(16),
            clipBehavior: Clip.antiAlias,
            child: SizedBox(
              height: 72,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: List.generate(_navItems.length, (i) {
                  final item = _navItems[i];
                  final active = i == index;
                  final color = active ? AyarTheme.gold : AyarTheme.textSecondary;
                  return Expanded(
                    child: Semantics(
                      selected: active,
                      label: context.tr(item.label),
                      button: true,
                      child: InkWell(
                        onTap: () => notifier.setIndex(i),
                        borderRadius: BorderRadius.circular(16),
                        splashColor: Colors.transparent,
                        highlightColor: Colors.transparent,
                        child: Center(
                          child: Icon(
                            item.iconFor(direction),
                            color: color,
                            size: active ? 32 : 28,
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
  const _NavItem(this.icon, this.label);

  final IconData icon;
  final String label;

  IconData iconFor(TextDirection direction) => icon;
}

const _navItems = [
  _NavItem(Icons.home_filled, 'Home'),
  _NavItem(Icons.shopping_cart_outlined, 'Collection'),
  _NavItem(Icons.lock_outline, 'Vault'),
  _NavItem(Icons.person_outline, 'Me'),
];
