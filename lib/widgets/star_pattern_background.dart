import 'package:ayar_app/theme/ayar_theme.dart';
import 'package:ayar_app/ui/ayar_material.dart';

class StarPatternBackground extends StatelessWidget {
  const StarPatternBackground({
    super.key,
    this.child,
    this.gradientColors,
    this.patternColor,
  });

  final Widget? child;
  final List<Color>? gradientColors;
  final Color? patternColor;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors:
              gradientColors ?? const [Color(0xFF2B2B2B), Color(0xFF1E1E1E)],
        ),
      ),
      child: CustomPaint(
        painter: _StarPatternPainter(
          color: patternColor ?? AyarTheme.textPrimary.withOpacity(0.06),
        ),
        child: child ?? const SizedBox.expand(),
      ),
    );
  }
}

class _StarPatternPainter extends CustomPainter {
  const _StarPatternPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint =
        Paint()
          ..color = color
          ..strokeWidth = 0.6;

    const double cell = 32;
    for (double y = 0; y < size.height; y += cell) {
      for (double x = 0; x < size.width; x += cell) {
        _drawStar(canvas, paint, Offset(x + cell / 2, y + cell / 2), cell / 4);
      }
    }
  }

  void _drawStar(Canvas canvas, Paint paint, Offset center, double radius) {
    final offsets = <Offset>[
      Offset(center.dx, center.dy - radius),
      Offset(center.dx + radius, center.dy),
      Offset(center.dx, center.dy + radius),
      Offset(center.dx - radius, center.dy),
    ];
    canvas.drawLine(offsets[0], offsets[2], paint);
    canvas.drawLine(offsets[1], offsets[3], paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
