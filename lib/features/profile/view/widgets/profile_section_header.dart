import 'package:ayar_app/theme/ayar_theme.dart';
import 'package:ayar_app/ui/ayar_material.dart';

class ProfileSectionHeader extends StatelessWidget {
  const ProfileSectionHeader({
    super.key,
    required this.icon,
    required this.title,
    this.actions = const <Widget>[],
  });

  final IconData icon;
  final String title;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        ProfileCircleButton(
          icon: Icons.arrow_back_ios_new,
          tooltip: 'Back',
          onTap: () => Navigator.of(context).maybePop(),
          backgroundColor: Colors.white.withOpacity(0.08),
          iconColor: Colors.white,
        ),
        const SizedBox(width: 12),
        _SectionIcon(icon: icon),
        const SizedBox(width: 12),
        const Spacer(),
        for (final action in actions) ...[const SizedBox(width: 12), action],
      ],
    );
  }
}

class ProfileCircleButton extends StatelessWidget {
  const ProfileCircleButton({
    super.key,
    required this.icon,
    this.onTap,
    this.tooltip,
    this.backgroundColor,
    this.iconColor,
  });

  final IconData icon;
  final VoidCallback? onTap;
  final String? tooltip;
  final Color? backgroundColor;
  final Color? iconColor;

  @override
  Widget build(BuildContext context) {
    // Figma uses a filled circle for back button
    final button = Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(24), // Circular
        child: Ink(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: backgroundColor ?? Colors.white.withOpacity(0.08),
            shape: BoxShape.circle,
            // Header buttons in Figma seem to be circles without border or with subtle border
          ),
          child: Center(
            child: Icon(
              icon,
              color: iconColor ?? AyarTheme.textPrimary,
              size: 20,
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

class _SectionIcon extends StatelessWidget {
  const _SectionIcon({required this.icon});

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 52,
      height: 52,
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white.withOpacity(0.08)),
      ),
      child: Icon(icon, color: AyarTheme.gold, size: 26),
    );
  }
}
