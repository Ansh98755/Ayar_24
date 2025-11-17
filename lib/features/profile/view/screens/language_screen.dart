import 'package:ayar_app/features/profile/view/widgets/profile_section_scaffold.dart';
import 'package:ayar_app/theme/ayar_theme.dart';
import 'package:ayar_app/ui/ayar_material.dart';

class LanguageScreen extends StatefulWidget {
  const LanguageScreen({super.key});

  @override
  State<LanguageScreen> createState() => _LanguageScreenState();
}

class _LanguageChoice {
  const _LanguageChoice({
    required this.code,
    required this.flag,
    required this.label,
  });

  final String code;
  final String flag;
  final String label;
}

const List<_LanguageChoice> _languageChoices = [
  _LanguageChoice(code: 'en', flag: '🇬🇧', label: 'English'),
  _LanguageChoice(code: 'ar', flag: '🇰🇼', label: 'العربي'),
];

class _LanguageScreenState extends State<LanguageScreen> {
  String _selected = _languageChoices.first.code;

  void _onSwitch() {
    final selected = _languageChoices.firstWhere(
      (choice) => choice.code == _selected,
    );
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Language switched to ${selected.label}'),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ProfileSectionScaffold(
      title: 'Switch Language',
      icon: Icons.translate,
      child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(12, 16, 12, 40),
        child: Column(
          children: [
            const SizedBox(height: 8),
            RichText(
              textAlign: TextAlign.center,
              text: context.l10n.translateSpan(
                TextSpan(
                  style: AyarTheme.body.copyWith(
                    color: Colors.white70,
                    height: 1.6,
                  ),
                  children: [
                    const TextSpan(
                      text: 'In what language would like to experience the\n',
                    ),
                    TextSpan(
                      text: 'WORLD OF GOLD?\n',
                      style: AyarTheme.title.copyWith(
                        color: AyarTheme.gold,
                        letterSpacing: 1,
                      ),
                    ),
                    const TextSpan(text: 'بأي لغة ترغب في تجربة\n'),
                    TextSpan(
                      text: 'عالم الذهب؟',
                      style: AyarTheme.body.copyWith(
                        color: AyarTheme.gold,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 32),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (int i = 0; i < _languageChoices.length; i++) ...[
                  _LanguageOptionButton(
                    option: _languageChoices[i],
                    selected: _selected == _languageChoices[i].code,
                    onTap:
                        () => setState(() {
                          _selected = _languageChoices[i].code;
                        }),
                  ),
                  if (i + 1 < _languageChoices.length)
                    const SizedBox(width: 32),
                ],
              ],
            ),
            const SizedBox(height: 40),
            SizedBox(
              width: 180,
              child: ElevatedButton(
                onPressed: _onSwitch,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFF5D67B),
                  foregroundColor: AyarTheme.charcoal,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(22),
                  ),
                ),
                child: Text(
                  'Switch',
                  style: AyarTheme.title.copyWith(
                    fontSize: 16,
                    color: AyarTheme.charcoal,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LanguageOptionButton extends StatelessWidget {
  const _LanguageOptionButton({
    required this.option,
    required this.selected,
    required this.onTap,
  });

  final _LanguageChoice option;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        GestureDetector(
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            width: 96,
            height: 96,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: const Color(0xFF2F2F32),
              border: Border.all(
                color: selected ? AyarTheme.gold : Colors.white24,
                width: 2.5,
              ),
              boxShadow:
                  selected
                      ? [
                        BoxShadow(
                          color: AyarTheme.gold.withOpacity(0.35),
                          blurRadius: 18,
                          offset: const Offset(0, 12),
                        ),
                      ]
                      : null,
            ),
            child: Center(
              child: Text(option.flag, style: const TextStyle(fontSize: 40)),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Text(
          option.label,
          textAlign: TextAlign.center,
          style: AyarTheme.body.copyWith(
            color: Colors.white,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
