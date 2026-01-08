import 'package:ayar_app/features/language/controller/language_controller.dart';
import 'package:ayar_app/features/profile/view/widgets/profile_section_scaffold.dart';
import 'package:ayar_app/l10n/ayar_localizations.dart';
import 'package:ayar_app/theme/ayar_theme.dart';
import 'package:ayar_app/utils/i18n.dart';
import 'package:ayar_app/widgets/ayar_button.dart';
import 'package:flutter/material.dart' hide Text;
import 'package:ayar_app/ui/ayar_material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class LanguageScreen extends ConsumerStatefulWidget {
  const LanguageScreen({super.key});

  @override
  ConsumerState<LanguageScreen> createState() => _LanguageScreenState();
}

class _LanguageScreenState extends ConsumerState<LanguageScreen> {
  late AppLang _selected;

  @override
  void initState() {
    super.initState();
    // Initialize with current language from controller
    _selected = ref.read(languageControllerProvider);
  }

  void _onSwitch() async {
    final controller = ref.read(languageControllerProvider.notifier);
    await controller.select(_selected);
    
    if (mounted) {
      final label = _selected == AppLang.ar ? 'العربي' : 'English';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _selected == AppLang.ar 
                ? 'تم تغيير اللغة إلى $label'
                : 'Language switched to $label',
          ),
          duration: const Duration(seconds: 2),
          behavior: SnackBarBehavior.floating,
          backgroundColor: AyarTheme.gold,
        ),
      );
      // Pop back to profile after switching
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    // Watch for external language changes
    final currentLang = ref.watch(languageControllerProvider);
    final l10n = context.l10n;
    
    return ProfileSectionScaffold(
      title: l10n.translate('Switch Language'),
      iconAssetPath: 'assets/icons/profile/switch_language.png',
      child: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Column(
                children: [
                  const SizedBox(height: 40),
                  // English text
                  Text(
                    l10n.translate('In what language would like to experience the'),
                    style: AyarTheme.body.copyWith(
                      color: Colors.white70,
                      fontSize: 16,
                      height: 1.5,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    l10n.translate('WORLD OF GOLD?'),
                    style: AyarTheme.title.copyWith(
                      color: AyarTheme.gold,
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 1.5,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),
                  // Arabic text (always show in Arabic)
                  Text(
                    'بأي لغة ترغب بتجربة',
                    style: AyarTheme.body.copyWith(
                      color: Colors.white70,
                      fontSize: 16,
                      height: 1.5,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'عالم الذهب؟',
                    style: AyarTheme.title.copyWith(
                      color: AyarTheme.gold,
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 56),
                  // Language options - show all languages
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _LanguageOption(
                          label: 'English',
                          asset: 'assets/icons/flag_uk.png',
                          fallback: const _UkFlag(),
                          selected: _selected == AppLang.en,
                          onTap: () => setState(() {
                            _selected = AppLang.en;
                          }),
                        ),
                        const SizedBox(width: 50),
                        _LanguageOption(
                          label: 'العربي',
                          asset: 'assets/icons/flag_kuwait.png',
                          fallback: const _KuwaitFlag(),
                          selected: _selected == AppLang.ar,
                          onTap: () => setState(() {
                            _selected = AppLang.ar;
                          }),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          // Switch button at bottom
          Padding(
            padding: const EdgeInsets.fromLTRB(40, 16, 40, 32),
            child: SizedBox(
              width: double.infinity,
              child: AyarButton(
                label: l10n.translate('Switch'),
                onPressed: _selected != currentLang ? _onSwitch : null,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LanguageOption extends StatelessWidget {
  const _LanguageOption({
    required this.label,
    required this.selected,
    required this.onTap,
    required this.asset,
    required this.fallback,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final String asset;
  final Widget fallback;

  @override
  Widget build(BuildContext context) {
    final borderColor =
        selected ? AyarTheme.gold : AyarTheme.gold.withOpacity(0.6);
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            width: 108,
            height: 108,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color:
                  selected
                      ? AyarTheme.gold
                      : AyarTheme.surface.withOpacity(0.3),
              border: Border.all(color: borderColor, width: selected ? 2 : 1.2),
              boxShadow:
                  selected
                      ? [
                        BoxShadow(
                          color: AyarTheme.gold.withOpacity(0.25),
                          blurRadius: 16,
                          spreadRadius: 1,
                        ),
                      ]
                      : [],
            ),
            child: Center(child: _FlagImage(asset: asset, fallback: fallback)),
          ),
          const SizedBox(height: 12),
          Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily:
                  label == 'English'
                      ? AyarTheme
                          .primaryFontFamily // Sakkal Majalla for English
                      : null, // System font for Arabic (Swissra-Bold fallback)
              fontWeight:
                  label == 'English' ? FontWeight.w700 : FontWeight.w400,
              fontSize: label == 'English' ? 24 : 16,
              height: 1.0, // 100% line-height
              letterSpacing: 0,
              color: AyarTheme.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

class _FlagImage extends StatelessWidget {
  const _FlagImage({required this.asset, required this.fallback});

  final String asset;
  final Widget fallback;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 72,
      height: 48,
      child: Image.asset(
        asset,
        fit: BoxFit.contain,
        errorBuilder: (_, __, ___) => fallback,
      ),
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
