import 'package:ayar_app/theme/ayar_theme.dart';
import 'package:ayar_app/ui/ayar_material.dart';

class AyarButton extends StatelessWidget {
  const AyarButton({
    super.key,
    required this.label,
    this.onPressed,
    this.loading = false,
    this.expanded = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool loading;
  final bool expanded;

  @override
  Widget build(BuildContext context) {
    final bool enabled = onPressed != null && !loading;
    final button = SizedBox(
      height: 52,
      width: expanded ? double.infinity : null,
      child: ElevatedButton(
        onPressed: enabled ? onPressed : null,
        style: ElevatedButton.styleFrom(
          elevation: 0,
          backgroundColor: AyarTheme.gold,
          disabledBackgroundColor: AyarTheme.gold.withOpacity(0.4),
          foregroundColor: AyarTheme.charcoal,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          padding: EdgeInsets.zero,
        ),
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 200),
          child: loading
              ? const SizedBox(
                  key: ValueKey('spinner'),
                  height: 24,
                  width: 24,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.5,
                    valueColor: AlwaysStoppedAnimation(AyarTheme.charcoal),
                  ),
                )
              : Text(
                  label,
                  key: const ValueKey('label'),
                  style: AyarTheme.title.copyWith(
                    fontSize: 16,
                    color: AyarTheme.charcoal,
                  ),
                ),
        ),
      ),
    );

    return AnimatedOpacity(
      duration: const Duration(milliseconds: 150),
      opacity: enabled || loading ? 1 : 0.6,
      child: button,
    );
  }
}
