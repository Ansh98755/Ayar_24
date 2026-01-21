import 'package:ayar_app/theme/ayar_theme.dart';
import 'package:ayar_app/ui/ayar_material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

enum AyarButtonVariant { solid, outline }

class AyarButton extends StatelessWidget {
  const AyarButton({
    super.key,
    required this.label,
    this.onPressed,
    this.loading = false,
    this.expanded = true,
    this.variant = AyarButtonVariant.solid,
    this.textStyle,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool loading;
  final bool expanded;
  final AyarButtonVariant variant;
  final TextStyle? textStyle;

  @override
  Widget build(BuildContext context) {
    final bool enabled = onPressed != null && !loading;
    final radius = BorderRadius.circular(18);
    final outline = variant == AyarButtonVariant.outline;

    final Widget baseButton =
        outline
            ? OutlinedButton(
              onPressed: enabled ? onPressed : null,
              style: OutlinedButton.styleFrom(
                side: BorderSide(
                  color:
                      enabled
                          ? AyarTheme.gold.withOpacity(0.9)
                          : AyarTheme.gold.withOpacity(0.35),
                  width: 1.4,
                ),
                foregroundColor:
                    enabled ? AyarTheme.textPrimary : AyarTheme.textSecondary,
                backgroundColor: Colors.transparent,
                shape: RoundedRectangleBorder(borderRadius: radius),
                padding: EdgeInsets.zero,
              ).copyWith(
                overlayColor: MaterialStateProperty.resolveWith((states) {
                  if (states.contains(MaterialState.pressed)) {
                    return AyarTheme.gold.withOpacity(0.18);
                  }
                  if (states.contains(MaterialState.hovered) ||
                      states.contains(MaterialState.focused)) {
                    return AyarTheme.gold.withOpacity(0.12);
                  }
                  return AyarTheme.gold.withOpacity(0.08);
                }),
              ),
              child: _ButtonPadding(
                child: _AnimatedLabel(
                  label: label,
                  loading: loading,
                  color: AyarTheme.textPrimary,
                  textStyle: textStyle,
                  spinnerColor: AyarTheme.gold,
                ),
              ),
            )
            : ElevatedButton(
              onPressed: enabled ? onPressed : null,
              style: ElevatedButton.styleFrom(
                elevation: 0,
                backgroundColor: const Color(0xFFFBE896),
                disabledBackgroundColor: const Color(
                  0xFFFBE896,
                ).withOpacity(0.5),
                foregroundColor: AyarTheme.charcoal,
                shape: RoundedRectangleBorder(borderRadius: radius),
                padding: EdgeInsets.zero,
              ),
              child: _ButtonPadding(
                child: _AnimatedLabel(
                  label: label,
                  loading: loading,
                  color: AyarTheme.charcoal,
                  textStyle: textStyle,
                  spinnerColor: AyarTheme.charcoal,
                ),
              ),
            );

    final button = SizedBox(
      height: 45,
      width: expanded ? double.infinity : null,
      child: baseButton,
    );

    return AnimatedOpacity(
      duration: const Duration(milliseconds: 150),
      opacity: enabled || loading ? 1 : 0.6,
      child: button,
    );
  }
}

class _AnimatedLabel extends StatelessWidget {
  const _AnimatedLabel({
    required this.label,
    required this.loading,
    required this.color,
    required this.spinnerColor,
    this.textStyle,
  });

  final String label;
  final bool loading;
  final Color color;
  final Color spinnerColor;
  final TextStyle? textStyle;

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 200),
      child:
          loading
              ? SizedBox(
                key: const ValueKey('spinner'),
                height: 24,
                width: 24,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  valueColor: AlwaysStoppedAnimation(spinnerColor),
                ),
              )
              : Text(
                label,
                key: const ValueKey('label'),
                textAlign: TextAlign.center,
                style:
                    textStyle?.copyWith(color: color) ??
                    AyarTheme.title.copyWith(
                      fontSize: 24.sp, // Responsive font size
                      fontWeight: FontWeight.w700,
                      height: 18 / 24,
                      color: color,
                    ),
              ),
    );
  }
}

class _ButtonPadding extends StatelessWidget {
  const _ButtonPadding({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 10),
      child: child,
    );
  }
}
