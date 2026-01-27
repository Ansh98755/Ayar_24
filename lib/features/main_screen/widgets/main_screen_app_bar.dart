import 'package:ayar_app/theme/ayar_theme.dart';
import 'package:ayar_app/widgets/ayar_app_bar.dart';
import 'package:ayar_app/ui/ayar_material.dart';
import 'package:flutter/material.dart';

class MainScreenAppBar extends StatelessWidget {
  const MainScreenAppBar({
    super.key,
    this.onRefresh,
    this.onBellTap,
    this.onGoldTap,
    this.countdownSeconds,
    this.topSpacing = AyarSpacing.md,
    this.bottomSpacing = 0,
    this.showBellIcon = true,
    this.showGoldGptIcon = true,
  });

  final VoidCallback? onRefresh;
  final VoidCallback? onBellTap;
  final VoidCallback? onGoldTap;
  final int? countdownSeconds;
  final double topSpacing;
  final double bottomSpacing;
  final bool showBellIcon;
  final bool showGoldGptIcon;

  @override
  Widget build(BuildContext context) {
    // No top padding - app bar extends to the very top of the screen
    return Padding(
      padding: EdgeInsetsDirectional.only(
        top: 0,
        bottom: bottomSpacing,
      ),
      child: AyarAppBar(
        onRefresh: onRefresh,
        onBellTap: onBellTap,
        onGoldTap: onGoldTap,
        countdownSeconds: countdownSeconds,
        showBellIcon: showBellIcon,
        showGoldGptIcon: showGoldGptIcon,
      ),
    );
  }
}
