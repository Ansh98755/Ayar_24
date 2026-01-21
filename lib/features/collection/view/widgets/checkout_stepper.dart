import 'package:ayar_app/theme/ayar_theme.dart';
import 'package:ayar_app/ui/ayar_material.dart';

class CheckoutStepper extends StatelessWidget {
  const CheckoutStepper({super.key, required this.activeStep});

  final int activeStep;

  static const List<String> _labels = ['Delivery', 'Payment', 'Order Placed'];
  static const List<String> _icons = [
    'assets/images/payment/delivery_icon.png',
    'assets/images/payment/payment_icon.png',
    'assets/images/payment/order_placed_icon.png',
  ];

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 0.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: List.generate(_labels.length * 2 - 1, (index) {
          final isConnector = index.isOdd;
          final stepIndex = index ~/ 2;
          final isActive = stepIndex <= activeStep;

          if (isConnector) {
            return Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const SizedBox(height: 16),
                    _Connector(highlight: activeStep > stepIndex),
                  ],
                ),
              ),
            );
          } else {
            return Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Center(
                    child: _StepIcon(
                      isActive: isActive,
                      assetPath: _icons[stepIndex],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _labels[stepIndex],
                    textAlign: TextAlign.center,
                    style: AyarTheme.body.copyWith(
                      color:
                          isActive
                              ? const Color(0xFFFCEEA3)
                              : const Color(0xFF9E9E9E),
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            );
          }
        }),
      ),
    );
  }
}

class _StepIcon extends StatelessWidget {
  const _StepIcon({required this.isActive, required this.assetPath});

  final bool isActive;
  final String assetPath;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 32,
      height: 32,
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: isActive ? const Color(0xFFFCEEA3) : const Color(0xFF9E9E9E),
        shape: BoxShape.circle,
      ),
      child: Image.asset(assetPath, color: const Color(0xFF1A1A1A)),
    );
  }
}

class _Connector extends StatelessWidget {
  const _Connector({required this.highlight});

  final bool highlight;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 4,
      child: LayoutBuilder(
        builder: (context, constraints) {
          return CustomPaint(
            size: Size(constraints.maxWidth, 2),
            painter: _DashedLinePainter(
              color:
                  highlight ? const Color(0xFFFCEEA3) : const Color(0xFF9E9E9E),
            ),
          );
        },
      ),
    );
  }
}

class _DashedLinePainter extends CustomPainter {
  _DashedLinePainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint =
        Paint()
          ..color = color
          ..strokeWidth = 2
          ..style = PaintingStyle.stroke;

    const double dashWidth = 10;
    const double dashSpace = 6;
    double startX = 0;

    while (startX < size.width) {
      canvas.drawLine(Offset(startX, 0), Offset(startX + dashWidth, 0), paint);
      startX += dashWidth + dashSpace;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
