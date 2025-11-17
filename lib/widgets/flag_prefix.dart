import 'package:ayar_app/theme/ayar_theme.dart';
import 'package:ayar_app/ui/ayar_material.dart';

class FlagPrefix extends StatelessWidget {
  const FlagPrefix({super.key, this.dialCode = '+965'});

  final String dialCode;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AyarTheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AyarTheme.outline.withOpacity(0.4)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const _KuwaitFlag(width: 28, height: 18),
          const SizedBox(width: 8),
          Text(
            dialCode,
            style: AyarTheme.body.copyWith(color: AyarTheme.textPrimary),
          ),
        ],
      ),
    );
  }
}

class _KuwaitFlag extends StatelessWidget {
  const _KuwaitFlag({required this.width, required this.height});

  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(4),
      child: CustomPaint(
        size: Size(width, height),
        painter: _KuwaitFlagPainter(),
      ),
    );
  }
}

class _KuwaitFlagPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;
    final stripeHeight = size.height / 3;

    paint.color = const Color(0xFF009E49);
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, stripeHeight), paint);

    paint.color = Colors.white;
    canvas.drawRect(Rect.fromLTWH(0, stripeHeight, size.width, stripeHeight), paint);

    paint.color = const Color(0xFFD21034);
    canvas.drawRect(Rect.fromLTWH(0, stripeHeight * 2, size.width, stripeHeight), paint);

    paint.color = const Color(0xFF000000);
    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width * 0.32, stripeHeight)
      ..lineTo(size.width * 0.32, stripeHeight * 2)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
