import 'package:ayar_app/features/language/controller/language_controller.dart';
import 'package:ayar_app/router/app_router.dart';
import 'package:ayar_app/theme/ayar_theme.dart';
import 'package:ayar_app/utils/i18n.dart';
import 'package:ayar_app/widgets/ayar_button.dart';
import 'package:ayar_app/ui/ayar_material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class LanguageScreen extends ConsumerStatefulWidget {
  const LanguageScreen({super.key});

  @override
  ConsumerState<LanguageScreen> createState() => _LanguageScreenState();
}

class _LanguageScreenState extends ConsumerState<LanguageScreen> {
  AppLang _selected = AppLang.en;

  @override
  void initState() {
    super.initState();
    _selected = ref.read(languageControllerProvider);
  }

  void _goNext() {
    ref.read(languageControllerProvider.notifier).select(_selected);
    Navigator.of(context).pushNamed(AppRouter.onboardingOne);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AyarTheme.charcoal,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final panelWidth = (constraints.maxWidth * 0.88).clamp(
              320.0,
              520.0,
            );
            final panelHeight = (constraints.maxHeight * 0.82).clamp(
              520.0,
              700.0,
            );
            return Center(
              child: Container(
                width: panelWidth,
                height: panelHeight,
                padding: const EdgeInsets.symmetric(
                  horizontal: 32,
                  vertical: 36,
                ),
                decoration: AyarTheme.panelDecoration(borderRadius: 60),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      children: [
                        Text(
                          'WELCOME TO',
                          style: AyarTheme.hint.copyWith(
                            letterSpacing: 2.4,
                            color: AyarTheme.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'Ayar',
                          style: AyarTheme.display.copyWith(
                            color: AyarTheme.gold,
                            fontSize: 36,
                          ),
                        ),
                        const SizedBox(height: 24),
                        Text(
                          'In what language would like to experience the',
                          textAlign: TextAlign.center,
                          style: AyarTheme.body,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'WORLD OF GOLD?',
                          textAlign: TextAlign.center,
                          style: AyarTheme.title.copyWith(
                            color: AyarTheme.gold,
                            fontSize: 18,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'بأي لغة ترغب في تجربة عالم الذهب؟',
                          textAlign: TextAlign.center,
                          style: AyarTheme.body.copyWith(
                            color: AyarTheme.gold,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _LanguageOption(
                          label: 'English',
                          selected: _selected == AppLang.en,
                          onTap: () => setState(() => _selected = AppLang.en),
                          flag: const _UkFlag(),
                        ),
                        const SizedBox(width: 24),
                        _LanguageOption(
                          label: 'العربي',
                          selected: _selected == AppLang.ar,
                          onTap: () => setState(() => _selected = AppLang.ar),
                          flag: const _KuwaitFlag(),
                        ),
                      ],
                    ),
                    Column(
                      children: [
                        AyarButton(label: 'Next', onPressed: _goNext),
                        const SizedBox(height: 12),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _LanguageOption extends StatelessWidget {
  const _LanguageOption({
    required this.label,
    required this.selected,
    required this.onTap,
    required this.flag,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final Widget flag;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        GestureDetector(
          onTap: onTap,
          child: Stack(
            alignment: Alignment.center,
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: 104,
                height: 104,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AyarTheme.surface,
                  border: Border.all(
                    color: AyarTheme.gold.withOpacity(selected ? 1 : 0.6),
                    width: selected ? 4 : 1.5,
                  ),
                ),
                child: ClipOval(child: SizedBox.expand(child: flag)),
              ),
              if (selected)
                const Positioned(
                  bottom: 8,
                  right: 12,
                  child: CircleAvatar(
                    backgroundColor: AyarTheme.gold,
                    radius: 12,
                    child: Icon(
                      Icons.check,
                      size: 16,
                      color: AyarTheme.charcoal,
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Text(
          label,
          style: AyarTheme.body.copyWith(color: AyarTheme.textPrimary),
        ),
      ],
    );
  }
}

class _UkFlag extends StatelessWidget {
  const _UkFlag();

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _UkFlagPainter(),
      child: const SizedBox.expand(),
    );
  }
}

class _UkFlagPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final blue = Paint()..color = const Color(0xFF00247D);
    canvas.drawRect(Offset.zero & size, blue);

    final white =
        Paint()
          ..color = Colors.white
          ..strokeWidth = size.height * 0.2
          ..strokeCap = StrokeCap.square;
    final red =
        Paint()
          ..color = const Color(0xFFCF142B)
          ..strokeWidth = size.height * 0.1
          ..strokeCap = StrokeCap.square;

    // Horizontal & vertical crosses
    canvas.drawRect(
      Rect.fromLTWH(0, size.height * 0.4, size.width, size.height * 0.2),
      white,
    );
    canvas.drawRect(
      Rect.fromLTWH(size.width * 0.4, 0, size.width * 0.2, size.height),
      white,
    );
    canvas.drawRect(
      Rect.fromLTWH(0, size.height * 0.45, size.width, size.height * 0.1),
      red,
    );
    canvas.drawRect(
      Rect.fromLTWH(size.width * 0.45, 0, size.width * 0.1, size.height),
      red,
    );

    final whiteDiagonal =
        Paint()
          ..color = Colors.white
          ..style = PaintingStyle.stroke
          ..strokeWidth = size.height * 0.15;
    final redDiagonal =
        Paint()
          ..color = const Color(0xFFCF142B)
          ..style = PaintingStyle.stroke
          ..strokeWidth = size.height * 0.07;

    canvas.drawLine(
      Offset.zero,
      Offset(size.width, size.height),
      whiteDiagonal,
    );
    canvas.drawLine(
      Offset(size.width, 0),
      Offset(0, size.height),
      whiteDiagonal,
    );
    canvas.drawLine(
      Offset(size.width * 0.05, 0),
      Offset(size.width, size.height * 0.95),
      redDiagonal,
    );
    canvas.drawLine(
      Offset(size.width * 0.95, 0),
      Offset(0, size.height * 0.95),
      redDiagonal,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _KuwaitFlag extends StatelessWidget {
  const _KuwaitFlag();

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _KuwaitFlagPainter(),
      child: const SizedBox.expand(),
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
    canvas.drawRect(
      Rect.fromLTWH(0, stripeHeight, size.width, stripeHeight),
      paint,
    );

    paint.color = const Color(0xFFD21034);
    canvas.drawRect(
      Rect.fromLTWH(0, stripeHeight * 2, size.width, stripeHeight),
      paint,
    );

    paint.color = Colors.black;
    final path =
        Path()
          ..moveTo(0, 0)
          ..lineTo(size.width * 0.35, stripeHeight)
          ..lineTo(size.width * 0.35, stripeHeight * 2)
          ..lineTo(0, size.height)
          ..close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
