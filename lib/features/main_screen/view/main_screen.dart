import 'package:ayar_app/features/main_screen/controller/main_navigation_controller.dart';
import 'package:ayar_app/features/main_screen/tabs/collection_tab.dart';
import 'package:ayar_app/features/main_screen/tabs/home_tab.dart';
import 'package:ayar_app/features/main_screen/tabs/profile_tab.dart';
import 'package:ayar_app/features/main_screen/tabs/vault_tab.dart';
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
        minimum: const EdgeInsets.all(16),
        child: Material(
          color: AyarTheme.surface,
          borderRadius: BorderRadius.circular(32),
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
                    label: item.label,
                    button: true,
                    child: InkWell(
                      onTap: () => notifier.setIndex(i),
                      borderRadius: BorderRadius.circular(32),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(item.iconFor(direction), color: color),
                            const SizedBox(height: 4),
                            Text(
                              item.label,
                              style: AyarTheme.hint.copyWith(color: color),
                            ),
                          ],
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
