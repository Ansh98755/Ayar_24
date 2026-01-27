import 'package:ayar_app/core/providers/refresh_countdown_provider.dart';
import 'package:ayar_app/features/chat/view/gold_gpt_bottom_sheet.dart';
import 'package:ayar_app/features/notifications/notification_launcher.dart';
import 'package:ayar_app/theme/ayar_theme.dart';
import 'package:ayar_app/ui/ayar_material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class AyarAppBar extends ConsumerWidget {
  const AyarAppBar({
    super.key,
    this.onRefresh,
    this.onBellTap,
    this.onGoldTap,
    this.refreshLabel = 'Refreshed Prices in 15 Secs',
    this.countdownSeconds,
    this.showBellIcon = true,
    this.showGoldGptIcon = true,
  });

  final VoidCallback? onRefresh;
  final VoidCallback? onBellTap;
  final VoidCallback? onGoldTap;
  final String refreshLabel;
  final int? countdownSeconds;
  final bool showBellIcon;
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

    // Get status bar height to add padding inside content
    final statusBarHeight = MediaQuery.of(context).viewPadding.top;

    return Padding(
      padding: const EdgeInsetsDirectional.only(
        top: 0, // No top padding - extends to top
        bottom: AyarSpacing.md,
      ),
      child: _AppBarSurface(
        statusBarHeight: statusBarHeight,
        child: Row(
          children: [
            _LogoLockup(),
            const SizedBox(width: 10),
            Expanded(child: _RefreshPill(label: pillLabel, onTap: onRefresh)),
            if (showBellIcon) ...[
              const SizedBox(width: 5),
              _AppBarIconButton(
                asset: 'assets/icons/notification_icon.svg',
                semanticLabel: 'Notifications',
                onTap: onBellTap ?? () => NotificationLauncher.open(context),
              ),
            ],
            if (showGoldGptIcon)
              _GoldGptButton(
                onTap: onGoldTap ?? () => GoldGptBottomSheet.show(context),
              ),
          ],
        ),
      ),
    );
  }
}

class _LogoLockup extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Image.asset(
      'assets/icons/ayar_logo.png',
      height: 88,
      width: 64,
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
          height: 44,
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: AyarSpacing.md,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(28),
            color: const Color(0xFF404040),
            border: Border.all(color: _opacity(Colors.white, 0.28)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(
                child: Text.rich(
                  TextSpan(
                    style: AyarTheme.hint.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.2,
                      fontSize: 21.sp,
                    ),
                    children: [
                      TextSpan(text: '${parts.prefix} '),
                      if (parts.highlight.isNotEmpty)
                        TextSpan(
                          text: parts.highlight,
                          style: AyarTheme.title.copyWith(
                            fontSize: 21.sp,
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

class _AppBarIconButton extends StatelessWidget {
  const _AppBarIconButton({
    required this.asset,
    required this.semanticLabel,
    this.onTap,
  });

  final String asset;
  final String semanticLabel;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: semanticLabel,
      child: InkResponse(
        onTap: onTap,
        radius: 28,
        customBorder: const CircleBorder(),
        child: SizedBox(
          width: 35,
          child: Center(child: SvgPicture.asset(asset, width: 28, height: 28)),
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
        radius: 30,
        customBorder: const CircleBorder(),
        child: SizedBox(
          width: 35,
          height: 35,
          child: Center(
            child: Image.asset(
              'assets/icons/gold_gpt_icon.png',
              height: 40,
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
  const _AppBarSurface({
    required this.child,
    required this.statusBarHeight,
  });
  final Widget child;
  final double statusBarHeight;

  @override
  Widget build(BuildContext context) {
    return Container(
      // Extend to top of screen - no top margin/padding
      padding: EdgeInsetsDirectional.only(
        top: statusBarHeight + AyarSpacing.sm, // Status bar + original top spacing
        bottom: AyarSpacing.md,
        start: AyarSpacing.lg,
        end: AyarSpacing.lg,
      ),
      decoration: BoxDecoration(
        color: const Color(0xFF404040),
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(36),
          bottomRight: Radius.circular(36),
        ),
        border: Border.all(color: _opacity(Colors.white, 0.06)),
      ),
      child: child,
    );
  }
}

Color _opacity(Color color, double opacity) {
  final clamped = opacity.clamp(0.0, 1.0);
  return color.withAlpha((clamped * 255).round());
}
