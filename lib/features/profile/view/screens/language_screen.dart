import 'package:ayar_app/features/language/controller/language_controller.dart';
import 'package:ayar_app/features/profile/view/widgets/profile_section_scaffold.dart';
import 'package:ayar_app/l10n/ayar_localizations.dart';
import 'package:ayar_app/theme/ayar_theme.dart';
import 'package:ayar_app/ui/ayar_material.dart';
import 'package:ayar_app/utils/i18n.dart';
import 'package:ayar_app/widgets/ayar_button.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class LanguageScreen extends ConsumerStatefulWidget {
  const LanguageScreen({super.key});

  @override
  ConsumerState<LanguageScreen> createState() => _LanguageScreenState();
}

class _LanguageChoice {
  const _LanguageChoice({
    required this.lang,
    required this.flag,
    required this.label,
  });

  final AppLang lang;
  final String flag;
  final String label;
}

const List<_LanguageChoice> _languageChoices = [
  _LanguageChoice(lang: AppLang.en, flag: '🇬🇧', label: 'English'),
  _LanguageChoice(lang: AppLang.ar, flag: '🇰🇼', label: 'العربي'),
];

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
      final selectedChoice = _languageChoices.firstWhere(
        (choice) => choice.lang == _selected,
    );
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
          content: Text(
            _selected == AppLang.ar 
                ? 'تم تغيير اللغة إلى ${selectedChoice.label}'
                : 'Language switched to ${selectedChoice.label}',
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
                  // Language options
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _LanguageOptionButton(
                        option: _languageChoices[0],
                        selected: _selected == _languageChoices[0].lang,
                        onTap: () => setState(() {
                          _selected = _languageChoices[0].lang;
                        }),
                    ),
                      const SizedBox(width: 48),
                      _LanguageOptionButton(
                        option: _languageChoices[1],
                        selected: _selected == _languageChoices[1].lang,
                        onTap: () => setState(() {
                          _selected = _languageChoices[1].lang;
                        }),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  // Current language indicator
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.05),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      currentLang == AppLang.ar 
                          ? 'اللغة الحالية: ${currentLang.label}'
                          : 'Current: ${currentLang.label}',
                      style: AyarTheme.body.copyWith(
                        color: Colors.white54,
                        fontSize: 13,
                      ),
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
            width: 130,
            height: 130,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: const Color(0xFF2A2A2A),
              border: Border.all(
                color: selected ? AyarTheme.gold : const Color(0xFF3A3A3A),
                width: 3,
              ),
              boxShadow: selected
                      ? [
                        BoxShadow(
                        color: AyarTheme.gold.withOpacity(0.25),
                        blurRadius: 20,
                        spreadRadius: 2,
                        ),
                      ]
                      : null,
            ),
            child: Center(
              child: Text(
                option.flag,
                style: const TextStyle(fontSize: 64),
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          option.label,
          textAlign: TextAlign.center,
          style: AyarTheme.body.copyWith(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}
