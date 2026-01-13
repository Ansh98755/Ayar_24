import 'package:ayar_app/theme/ayar_theme.dart';
import 'package:ayar_app/ui/ayar_material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class FlagPrefix extends StatelessWidget {
  const FlagPrefix({
    super.key,
    this.dialCode = '+965',
    this.isoCode = 'KW',
    this.onTap,
    this.loading = false,
    this.showDialCode = true,
  });

  final String dialCode;
  final String isoCode;
  final VoidCallback? onTap;
  final bool loading;
  final bool showDialCode;

  @override
  Widget build(BuildContext context) {
    final flag = _buildFlag();
    final content = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        flag,
        if (showDialCode) ...[
          const SizedBox(width: 8),
          Text(
            dialCode,
            style: AyarTheme.body.copyWith(color: AyarTheme.textPrimary),
          ),
        ],
        if (onTap != null) ...[
          const SizedBox(width: 6),
          Icon(Icons.keyboard_arrow_down, color: AyarTheme.textSecondary),
        ],
      ],
    );

    if (onTap == null) return content;
    return InkWell(
      onTap: loading ? null : onTap,
      borderRadius: BorderRadius.circular(8),
      child: content,
    );
  }

  Widget _buildFlag() {
    if (loading) {
      return const SizedBox(
        width: 28,
        height: 18,
        child: Center(
          child: SizedBox(
            width: 14,
            height: 14,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: AyarTheme.textSecondary,
            ),
          ),
        ),
      );
    }
    final upperIso = isoCode.toUpperCase();
    
    // Use image assets for UK and Kuwait flags
    if (upperIso == 'KW') {
      return ClipRRect(
        borderRadius: BorderRadius.circular(4),
        child: Image.asset(
          'assets/icons/flag_kuwait.png',
          width: 28,
          height: 18,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => const _KuwaitFlag(width: 28, height: 18),
        ),
      );
    }
    
    if (upperIso == 'GB' || upperIso == 'UK') {
      return ClipRRect(
        borderRadius: BorderRadius.circular(4),
        child: Image.asset(
          'assets/icons/flag_uk.png',
          width: 28,
          height: 18,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) {
            final emoji = _isoToEmoji(upperIso);
            if (emoji != null) {
              return Text(emoji, style: const TextStyle(fontSize: 20));
            }
            return _IsoBadge(iso: upperIso);
          },
        ),
      );
    }
    
    final emoji = _isoToEmoji(upperIso);
    if (emoji != null) {
      return Text(
        emoji,
        style: const TextStyle(fontSize: 20),
      );
    }
    return _IsoBadge(iso: upperIso);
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

class _IsoBadge extends StatelessWidget {
  const _IsoBadge({required this.iso});

  final String iso;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 28,
      height: 18,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AyarTheme.outline.withOpacity(0.2),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        iso,
        style: AyarTheme.hint.copyWith(
          fontSize: 14.sp, // Increased from 10 to 14.sp for better visibility
          color: AyarTheme.textPrimary,
        ),
      ),
    );
  }
}

String? _isoToEmoji(String isoCode) {
  if (isoCode.length != 2) return null;
  final first = isoCode.codeUnitAt(0);
  final second = isoCode.codeUnitAt(1);
  const base = 0x1F1E6;
  if (!_isUpperAlpha(first) || !_isUpperAlpha(second)) return null;
  return String.fromCharCodes([
    base + first - 0x41,
    base + second - 0x41,
  ]);
}

bool _isUpperAlpha(int code) => code >= 0x41 && code <= 0x5A;
