import 'package:ayar_app/core/providers/refresh_countdown_provider.dart';
import 'package:ayar_app/features/chat/view/gold_gpt_bottom_sheet.dart';
import 'package:ayar_app/features/collection/controller/cart_controller.dart';
import 'package:ayar_app/features/collection/view/screens/cart_screen.dart';
import 'package:ayar_app/theme/ayar_theme.dart';
import 'package:ayar_app/ui/ayar_material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class AyarAppBar extends ConsumerWidget {
  const AyarAppBar({
    super.key,
    this.onRefresh,
    this.onCartTap,
    this.onGoldTap,
    this.refreshLabel = 'Refreshed Prices in 15 Secs',
    this.countdownSeconds,
    this.showCartIcon = true,
    this.showGoldGptIcon = true,
  });

  final VoidCallback? onRefresh;
  final VoidCallback? onCartTap;
  final VoidCallback? onGoldTap;
  final String refreshLabel;
  final int? countdownSeconds;
  final bool showCartIcon;
  final bool showGoldGptIcon;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final seconds =
        countdownSeconds ?? ref.watch(refreshCountdownProvider).clamp(0, 99);
    final padded = seconds.toString().padLeft(2, '0');
    String pillLabel = refreshLabel.replaceFirst(RegExp(r'\d+'), padded);
    if (pillLabel == refreshLabel) {
      pillLabel = 'Refreshed Prices in $padded Secs';
    }

    final cart = ref.watch(cartControllerProvider);
    final cartBadgeCount = cart.isEmpty ? null : cart.totalItems;

    // Get status bar height to add padding inside content
    final statusBarHeight =
        (MediaQuery.of(context).viewPadding.top - 20).clamp(0.0, double.infinity);

    // Use shorter label on very small screens for better fit
    final screenWidth = MediaQuery.of(context).size.width;
    final displayLabel = screenWidth < 360
        ? 'Refreshed in $padded Sec'
        : pillLabel;

    return Padding(
      padding: const EdgeInsetsDirectional.only(
        top: 0, // No top padding - extends to top
        bottom: AyarSpacing.xs,
      ),
      child: _AppBarSurface(
        statusBarHeight: statusBarHeight,
        child: Row(
          children: [
            _LogoLockup(),
            SizedBox(width: 12.w),
            Expanded(
              child: Center(
                child: _RefreshPill(label: displayLabel, onTap: onRefresh),
              ),
            ),
            if (showCartIcon) ...[
              SizedBox(width: 12.w),
              _AppBarCartButton(
                badgeCount: cartBadgeCount,
                onTap: onCartTap ?? () => _openCart(context),
              ),
            ],
            SizedBox(width: 12.w),
            if (showGoldGptIcon)
              _GoldGptButton(
                onTap: onGoldTap ?? () => GoldGptBottomSheet.show(context),
              ),
          ],
        ),
      ),
    );
  }

  static void _openCart(BuildContext context) {
    Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => const CartScreen()));
  }
}

class _LogoLockup extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Image.asset(
      'assets/images/Ayar-24 Logo.png',
      height: 75.h,
      width: 80.w,
      fit: BoxFit.contain,
      filterQuality: FilterQuality.high,
    );
  }
}

class _RefreshPill extends StatefulWidget {
  const _RefreshPill({required this.label, this.onTap});

  final String label;
  final VoidCallback? onTap;

  @override
  State<_RefreshPill> createState() => _RefreshPillState();
}

class _RefreshPillState extends State<_RefreshPill> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final _LabelParts parts = _labelParts(widget.label);

    return Semantics(
      button: true,
      label: widget.label,
      child: GestureDetector(
        onTapDown: (_) => setState(() => _pressed = true),
        onTapCancel: () => setState(() => _pressed = false),
        onTapUp: (_) => setState(() => _pressed = false),
        onTap: () {
          Feedback.forTap(context);
          widget.onTap?.call();
        },
        child: AnimatedContainer(
          duration: AyarDurations.fast,
          padding: EdgeInsetsDirectional.symmetric(
            horizontal: 20.w,
            vertical: 6.h,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(30.r),
            color: const Color(0xFF404040),
            border: Border.all(
              color: Colors.white,
              width: 0.5,
            ), // Reduced stroke width
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.max,
            children: [
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text.rich(
                    TextSpan(
                      style: AyarTheme.hint.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w400,
                        letterSpacing: 0.2,
                        fontSize: 20.sp,
                      ),
                      children: [
                        TextSpan(text: '${parts.prefix} '),
                        if (parts.highlight.isNotEmpty)
                          TextSpan(
                            text: parts.highlight,
                            style: AyarTheme.title.copyWith(
                              fontSize: 20.sp,
                              color: AyarTheme.gold,
                            ),
                          ),
                      ],
                    ),
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  _LabelParts _labelParts(String value) {
    final match = RegExp(r'(\d+.*)$').firstMatch(value);
    if (match == null) {
      return _LabelParts(prefix: value.trim(), highlight: '');
    }
    final prefix = value.substring(0, match.start).trim();
    final highlight = match.group(0)!.trim();
    return _LabelParts(prefix: prefix, highlight: highlight);
  }
}

class _LabelParts {
  const _LabelParts({required this.prefix, required this.highlight});
  final String prefix;
  final String highlight;
}

class _AppBarCartButton extends StatelessWidget {
  const _AppBarCartButton({required this.onTap, this.badgeCount});

  final VoidCallback? onTap;
  final int? badgeCount;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Cart',
      child: InkResponse(
        onTap: onTap,
        radius: 18,
        customBorder: const CircleBorder(),
        child: SizedBox(
          // Slightly larger tap/visual area for the app bar cart
          width: 26.w,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Center(
                child: Image.asset(
                  'assets/icons/cart.png',
                  width: 22.w,
                  height: 22.h,
                  color: AyarTheme.gold,
                ),
              ),
              if ((badgeCount ?? 0) > 0)
                Positioned(
                  right: -1,
                  top: -8,
                  child: Container(
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: AyarTheme.gold,
                      borderRadius: BorderRadius.circular(999.r),
                    ),
                    constraints: BoxConstraints(
                      minWidth: 15.w,
                      minHeight: 15.w,
                    ),
                    child: Text(
                      badgeCount! > 99 ? '99+' : '$badgeCount',
                      textAlign: TextAlign.center,
                      translate: false,
                      textHeightBehavior: const TextHeightBehavior(
                        applyHeightToFirstAscent: false,
                        applyHeightToLastDescent: false,
                      ),
                      style: AyarTheme.hint.copyWith(
                        fontSize: 16.h,
                        // height: 1.0,
                        color: AyarTheme.charcoal,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GoldGptButton extends StatelessWidget {
  const _GoldGptButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Gold GPT',
      child: InkResponse(
        onTap: onTap,
        radius: 26,
        customBorder: const CircleBorder(),
        child: SizedBox(
          width: 38.w,
          height: 38.h,
          child: Center(
            child: Image.asset(
              'assets/icons/gold_gpt_icon.png',
              height: 36.h,
              fit: BoxFit.contain,
              filterQuality: FilterQuality.high,
            ),
          ),
        ),
      ),
    );
  }
}

class _AppBarSurface extends StatelessWidget {
  const _AppBarSurface({required this.child, required this.statusBarHeight});
  final Widget child;
  final double statusBarHeight;

  @override
  Widget build(BuildContext context) {
    return Container(
      // Extend to top of screen - no top margin/padding
      padding: EdgeInsetsDirectional.only(
        top: statusBarHeight + AyarSpacing.xs,
        bottom: AyarSpacing.xs,
        start: 20.w,
        end: 20.w,
      ),
      decoration: BoxDecoration(
        color: const Color(0xFF404040),
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(24),
          bottomRight: Radius.circular(24),
        ),
      ),
      child: child,
    );
  }
}

Color _opacity(Color color, double opacity) {
  final clamped = opacity.clamp(0.0, 1.0);
  return color.withAlpha((clamped * 255).round());
}
