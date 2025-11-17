import 'dart:math' as math;

import 'package:ayar_app/theme/ayar_theme.dart';
import 'package:ayar_app/ui/ayar_material.dart';

class ChartPoint {
  const ChartPoint(this.label, this.value);

  final String label;
  final double value;
}

class AyarLineChart extends StatefulWidget {
  const AyarLineChart({
    super.key,
    required this.points,
    this.insets = AyarInsets.chart,
  }) : assert(points.length > 1, 'Chart requires at least 2 points');

  final List<ChartPoint> points;
  final EdgeInsets insets;

  @override
  State<AyarLineChart> createState() => _AyarLineChartState();
}

class _AyarLineChartState extends State<AyarLineChart>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: AyarDurations.med)
      ..forward();
  }

  @override
  void didUpdateWidget(covariant AyarLineChart oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.points != widget.points) {
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return CustomPaint(
          painter: _LineChartPainter(
            points: widget.points,
            progress: Curves.easeOut.transform(_controller.value),
            insets: widget.insets,
          ),
        );
      },
    );
  }
}

class _LineChartPainter extends CustomPainter {
  _LineChartPainter({
    required this.points,
    required this.progress,
    required this.insets,
  });

  final List<ChartPoint> points;
  final double progress;
  final EdgeInsets insets;

  @override
  void paint(Canvas canvas, Size size) {
    final Rect chartRect = Rect.fromLTWH(
      insets.left,
      insets.top,
      size.width - insets.horizontal,
      size.height - insets.vertical,
    );

    _drawGrid(canvas, chartRect);
    _drawAxes(canvas, chartRect);
    _drawYAxisLabels(canvas, chartRect);
    _drawXAxisLabels(canvas, chartRect);
    _drawLine(canvas, chartRect);
  }

  void _drawGrid(Canvas canvas, Rect rect) {
    final Paint gridPaint =
        Paint()
          ..color = AyarTheme.outline.withOpacity(0.18)
          ..strokeWidth = 1;

    const horizontalLines = 4;
    for (int i = 0; i <= horizontalLines; i++) {
      final double dy = rect.top + (rect.height / horizontalLines) * i;
      canvas.drawLine(Offset(rect.left, dy), Offset(rect.right, dy), gridPaint);
    }

    final int verticalLines = math.max(points.length - 1, 1);
    for (int i = 0; i <= verticalLines; i++) {
      final double dx = rect.left + (rect.width / verticalLines) * i;
      canvas.drawLine(Offset(dx, rect.top), Offset(dx, rect.bottom), gridPaint);
    }
  }

  void _drawAxes(Canvas canvas, Rect rect) {
    final axisPaint =
        Paint()
          ..color = Colors.white.withOpacity(0.4)
          ..strokeWidth = 1.2;

    canvas.drawLine(rect.bottomLeft, rect.bottomRight, axisPaint);
    canvas.drawLine(rect.bottomLeft, rect.topLeft, axisPaint);
  }

  void _drawYAxisLabels(Canvas canvas, Rect rect) {
    final double minY = points.map((e) => e.value).reduce(math.min);
    final double maxY = points.map((e) => e.value).reduce(math.max);
    final double padding = (maxY - minY) * 0.1;
    final double range = (maxY - minY + padding).clamp(0.01, double.infinity);
    final double topValue = maxY + padding / 2;

    final textStyle = AyarTheme.hint.copyWith(
      fontSize: 12,
      color: AyarTheme.textSecondary.withOpacity(0.9),
    );

    const ticks = 4;
    for (int i = 0; i <= ticks; i++) {
      final double value = topValue - (range / ticks) * i;
      final String label = '${value.toStringAsFixed(3)} KD';
      final TextPainter painter = TextPainter(
        text: TextSpan(text: label, style: textStyle),
        textDirection: TextDirection.ltr,
      )..layout();

      final double dy =
          rect.top + (rect.height / ticks) * i - painter.height / 2;
      painter.paint(
        canvas,
        Offset(rect.left - painter.width - AyarSpacing.xs, dy),
      );
    }
  }

  void _drawXAxisLabels(Canvas canvas, Rect rect) {
    final textStyle = AyarTheme.hint.copyWith(
      fontSize: 12,
      color: AyarTheme.textSecondary,
    );
    final double segmentWidth = rect.width / (points.length - 1);

    for (int i = 0; i < points.length; i++) {
      final String label = points[i].label;
      final TextPainter painter = TextPainter(
        text: TextSpan(text: label, style: textStyle),
        textDirection: TextDirection.ltr,
      )..layout();

      final double dx = rect.left + segmentWidth * i;
      final double dy = rect.bottom + AyarSpacing.sm;

      canvas.save();
      canvas.translate(dx, dy + painter.height / 2);
      canvas.rotate(-math.pi / 4);
      painter.paint(canvas, Offset(-painter.width / 2, -painter.height / 2));
      canvas.restore();
    }
  }

  void _drawLine(Canvas canvas, Rect rect) {
    final double minY = points.map((e) => e.value).reduce(math.min);
    final double maxY = points.map((e) => e.value).reduce(math.max);
    final double range = (maxY - minY).clamp(0.01, double.infinity);

    final Path path = Path();

    final int segments = points.length - 1;
    final double animatedSegment = progress * segments;
    final int fullSegments = animatedSegment.floor();
    final double partial = animatedSegment - fullSegments;

    for (int i = 0; i < points.length; i++) {
      if (i > fullSegments + 1) break;
      final dx = rect.left + (rect.width / segments) * i;
      final dy = rect.bottom - ((points[i].value - minY) / range) * rect.height;
      if (i == 0) {
        path.moveTo(dx, dy);
      } else {
        path.lineTo(dx, dy);
      }
    }

    if (fullSegments < segments) {
      final int startIndex = fullSegments;
      final int endIndex = startIndex + 1;

      final Offset start = _offsetForIndex(rect, startIndex, minY, range);
      final Offset end = _offsetForIndex(rect, endIndex, minY, range);

      final double dx = start.dx + (end.dx - start.dx) * partial;
      final double dy = start.dy + (end.dy - start.dy) * partial;
      path.lineTo(dx, dy);
    }

    final glow =
        Paint()
          ..color = AyarTheme.goldDim.withOpacity(0.4)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 4
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);
    canvas.drawPath(path, glow);

    final linePaint =
        Paint()
          ..color = AyarTheme.gold
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..strokeCap = StrokeCap.round;
    canvas.drawPath(path, linePaint);
  }

  Offset _offsetForIndex(Rect rect, int index, double minY, double range) {
    final segments = points.length - 1;
    final dx = rect.left + (rect.width / segments) * index;
    final dy =
        rect.bottom - ((points[index].value - minY) / range) * rect.height;
    return Offset(dx, dy);
  }

  @override
  bool shouldRepaint(covariant _LineChartPainter oldDelegate) {
    return oldDelegate.points != points || oldDelegate.progress != progress;
  }
}
