import 'package:ayar_app/theme/ayar_theme.dart';
import 'package:ayar_app/ui/ayar_material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class SubAppBar extends StatelessWidget {
  const SubAppBar({
    super.key,
    this.onBack,
    this.showFilter = true,
    this.showCart = true,
    this.onFilter,
    this.onCart,
    this.cartBadgeCount,
    this.centerContent,
    this.searchPlaceholder = 'Search',
  });

  final VoidCallback? onBack;
  final bool showFilter;
  final bool showCart;
  final VoidCallback? onFilter;
  final VoidCallback? onCart;
  final int? cartBadgeCount;
  final SubAppBarCenter? centerContent;
  final String searchPlaceholder;

  bool get _isCustomCenter => centerContent != null;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _CircleIconButton(
          icon: 'assets/images/search/back_icon.png',
          onTap:
              onBack ??
              () {
                debugPrint(
                  '[HARDWARE_BACK] SubAppBar back button tapped (default behavior)',
                );
                Navigator.of(context).maybePop();
              },
        ),
        const SizedBox(width: 12),
        Expanded(
          child:
              _isCustomCenter
                  ? _CustomCenterContent(content: centerContent!)
                  : _SearchField(placeholder: searchPlaceholder),
        ),
        if (showFilter) ...[
          const SizedBox(width: 12),
          _CircleIconButton(
            icon: 'assets/images/search/product_filter_icon.png',
            onTap: onFilter,
          ),
        ],
        if (showCart) ...[
          const SizedBox(width: 12),
          _CircleIconButton(
            icon: 'assets/images/search/cart_icon.png',
            onTap: onCart,
            badge: cartBadgeCount,
          ),
        ],
      ],
    );
  }
}

class SubAppBarCenter {
  const SubAppBarCenter({
    required this.title,
    this.leadingIcon,
    this.trailingWidget,
    this.subtitle,
    this.usePill = false,
  });

  final Widget? leadingIcon;
  final String title;
  final String? subtitle;
  final Widget? trailingWidget;
  final bool usePill;
}

class _SearchField extends StatelessWidget {
  const _SearchField({required this.placeholder});

  final String placeholder;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 46,
      decoration: BoxDecoration(
        color: AyarTheme.surface,
        borderRadius: BorderRadius.circular(24),
        // border: Border.all(color: Colors.white.withOpacity(0.08)),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Row(
        children: [
          const _SearchIcon(asset: 'assets/images/search/search.png'),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              placeholder,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AyarTheme.hint.copyWith(
                color: Colors.white.withOpacity(0.8),
                fontSize: 18,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CustomCenterContent extends StatelessWidget {
  const _CustomCenterContent({required this.content});

  final SubAppBarCenter content;

  @override
  Widget build(BuildContext context) {
    // If title is empty and leadingIcon is provided, it's a custom title widget
    final isCustomTitle = content.title.isEmpty && content.leadingIcon != null;

    final Widget inner =
        isCustomTitle
            ? Stack(
              alignment: Alignment.center,
              children: [
                // Custom title widget (e.g., Fund Wallet with icon and lines) - centered
                content.leadingIcon!,
                // Trailing widget positioned to the right
                if (content.trailingWidget != null)
                  Positioned(right: 0, child: content.trailingWidget!),
              ],
            )
            : Row(
              children: [
                // Standard title with optional leading icon
                if (content.leadingIcon != null) ...[
                  content.leadingIcon!,
                  const SizedBox(width: 8),
                ],
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        content.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                        style: AyarTheme.title.copyWith(fontSize: 28),
                      ),
                      if (content.subtitle != null)
                        Text(
                          content.subtitle!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AyarTheme.hint.copyWith(
                            fontSize: 14.sp,
                          ), // Increased from 11 to 14.sp for better visibility
                        ),
                    ],
                  ),
                ),
                if (content.trailingWidget != null) ...[
                  const SizedBox(width: 12),
                  content.trailingWidget!,
                ],
              ],
            );

    return Container(
      height: 46,
      padding:
          content.usePill
              ? const EdgeInsets.symmetric(horizontal: 12)
              : EdgeInsets.zero,
      decoration:
          content.usePill
              ? BoxDecoration(
                color: AyarTheme.surface,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: Colors.white.withOpacity(0.08)),
              )
              : const BoxDecoration(),
      alignment: Alignment.center,
      child: inner,
    );
  }
}

class _CircleIconButton extends StatelessWidget {
  const _CircleIconButton({required this.icon, this.onTap, this.badge});

  final String icon;
  final VoidCallback? onTap;
  final int? badge;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
// ... inside your _CircleIconButton build method
          Container(
            width: 40.w,
            height: 56.h,
            decoration: BoxDecoration(
              color: AyarTheme.surface,
              borderRadius: BorderRadius.circular(25.r),
            ),
            padding: const EdgeInsets.all(10),
            // Wrap in Center so the Image can actually be the small size you requested
            child: Center(
              child: Image.asset(
                icon,
                color: Colors.white,
                height: 14.h,
                fit: BoxFit.contain,
              ),
            ),
          ),
          if ((badge ?? 0) > 0)
            Positioned(
              right: 3,
              top: -10,
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: const BoxDecoration(
                  color: AyarTheme.gold,
                  shape: BoxShape.circle,
                ),
                child: Text(
                  '$badge',
                  style: AyarTheme.hint.copyWith(
                    fontSize: 18,
                    color: AyarTheme.charcoal,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _SearchIcon extends StatelessWidget {
  const _SearchIcon({required this.asset});

  final String asset;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: 20,
      child: Image.asset(asset, color: Colors.white),
    );
  }
}
