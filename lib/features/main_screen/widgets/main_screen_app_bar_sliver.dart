import 'package:ayar_app/theme/ayar_theme.dart';
import 'package:ayar_app/widgets/ayar_app_bar.dart';
import 'package:ayar_app/ui/ayar_material.dart';

class MainScreenAppBarSliver extends StatelessWidget {
  const MainScreenAppBarSliver({
    super.key,
    this.onRefresh,
    this.onBellTap,
    this.onGoldTap,
    this.countdownSeconds,
    this.topSpacing = AyarSpacing.md,
    this.bottomSpacing = 0,
  });

  final VoidCallback? onRefresh;
  final VoidCallback? onBellTap;
  final VoidCallback? onGoldTap;
  final int? countdownSeconds;
  final double topSpacing;
  final double bottomSpacing;

  @override
  Widget build(BuildContext context) {
    return SliverToBoxAdapter(
      child: Padding(
        padding: EdgeInsetsDirectional.only(
          top: topSpacing,
          bottom: bottomSpacing,
        ),
        child: AyarAppBar(
          onRefresh: onRefresh,
          onBellTap: onBellTap,
          onGoldTap: onGoldTap,
          countdownSeconds: countdownSeconds,
        ),
      ),
    );
  }
}
