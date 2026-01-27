import 'package:ayar_app/theme/ayar_theme.dart';
import 'package:ayar_app/ui/ayar_material.dart';

class ProfileSectionHeader extends StatelessWidget {
  const ProfileSectionHeader({
    super.key,
    this.icon,
    this.iconAssetPath,
    required this.title,
    this.actions = const <Widget>[],
  }) : assert(
         icon != null || iconAssetPath != null,
         'Either icon or iconAssetPath must be provided',
       );

  final IconData? icon;
  final String? iconAssetPath;
  final String title;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          // Back button
          ProfileCircleButton(
            icon: Icons.chevron_left,
            tooltip: 'Back',
            onTap: () => Navigator.of(context).maybePop(),
            backgroundColor: Colors.white.withOpacity(0.08),
            iconColor: Colors.white,
            size: 40,
            iconSize: 28,
          ),
          const Spacer(),
          // Section icon and title grouped together and centered
          Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Section icon (asset image or icon) - standardized size
              if (iconAssetPath != null)
                SizedBox(
                  width: 24,
                  height: 24,
                  child: Image.asset(
                    iconAssetPath!,
                    fit: BoxFit.contain,
                    errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                  ),
                )
              else if (icon != null)
                SizedBox(
                  width: 28,
                  height: 28,
                  child: Icon(icon, color: Colors.white70, size: 24),
                ),
              const SizedBox(width: 10),
              // Title text with updated typography
              Align(
                alignment: Alignment.center,
                child: Text(
                  title,
                  style: TextStyle(
                    fontFamily: AyarTheme.primaryFontFamily,
                    fontSize: 28,
                    fontWeight: FontWeight.w800, // Extra Bold
                    color: Colors.white,
                    height: 34 / 28, // line-height: 34px / font-size: 28px
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ],
          ),
          const Spacer(),
          // Action buttons
          for (final action in actions) ...[action, const SizedBox(width: 8)],
        ],
      ),
    );
  }
}

class ProfileCircleButton extends StatelessWidget {
  const ProfileCircleButton({
    super.key,
    this.icon,
    this.assetPath,
    this.onTap,
    this.tooltip,
    this.backgroundColor,
    this.iconColor,
    this.size = 44,
    this.iconSize = 24,
  }) : assert(
         icon != null || assetPath != null,
         'Either icon or assetPath must be provided',
       );

  final IconData? icon;
  final String? assetPath;
  final VoidCallback? onTap;
  final String? tooltip;
  final Color? backgroundColor;
  final Color? iconColor;
  final double size;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    final button = Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(size / 2),
        child: Ink(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: backgroundColor ?? Colors.white.withOpacity(0.08),
            shape: BoxShape.circle,
          ),
          child: Center(
            child:
                assetPath != null
                    ? Image.asset(
                      assetPath!,
                      width: iconSize,
                      height: iconSize,
                      fit: BoxFit.contain,
                      errorBuilder: (context, error, stackTrace) {
                        // Fallback to icon if asset fails to load
                        if (icon != null) {
                          return Icon(
                            icon,
                            color: iconColor ?? AyarTheme.textPrimary,
                            size: iconSize,
                          );
                        }
                        return Icon(
                          Icons.error_outline,
                          color: iconColor ?? AyarTheme.textPrimary,
                          size: iconSize,
                        );
                      },
                    )
                    : Icon(
                      icon!,
                      color: iconColor ?? AyarTheme.textPrimary,
                      size: iconSize,
                    ),
          ),
        ),
      ),
    );

    if (tooltip != null) {
      return Tooltip(message: tooltip!, child: button);
    }
    return button;
  }
}
