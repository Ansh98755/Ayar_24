import 'package:ayar_app/theme/ayar_theme.dart';
import 'package:ayar_app/ui/ayar_material.dart';

class AyarShimmer extends StatefulWidget {
  const AyarShimmer({super.key, required this.child});

  final Widget child;

  static Widget box({double? height, double? width, BorderRadius? radius}) {
    return AyarShimmer(
      child: Container(
        height: height,
        width: width,
        decoration: BoxDecoration(
          color: AyarTheme.outline.withOpacity(0.12),
          borderRadius: radius ?? BorderRadius.circular(AyarRadii.lg),
        ),
      ),
    );
  }

  @override
  State<AyarShimmer> createState() => _AyarShimmerState();
}

class _AyarShimmerState extends State<AyarShimmer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: AyarDurations.shimmer,
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      child: widget.child,
      builder: (context, child) {
        return ShaderMask(
          shaderCallback: (bounds) {
            final shimmerWidth = bounds.width * 0.6;
            final dx =
                (bounds.width + shimmerWidth) * _controller.value -
                shimmerWidth;
            return LinearGradient(
              // Use non-directional alignment so this works
              // even when no TextDirection is available.
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
              colors: [
                AyarTheme.surface.withOpacity(0.1),
                AyarTheme.surface.withOpacity(0.35),
                AyarTheme.surface.withOpacity(0.1),
              ],
              stops: const [0.0, 0.5, 1.0],
              transform: GradientTranslation(dx),
            ).createShader(bounds);
          },
          blendMode: BlendMode.srcATop,
          child: child,
        );
      },
    );
  }
}

class GradientTranslation extends GradientTransform {
  const GradientTranslation(this.dx);
  final double dx;

  @override
  Matrix4? transform(Rect bounds, {TextDirection? textDirection}) {
    return Matrix4.identity()..translate(dx);
  }
}
