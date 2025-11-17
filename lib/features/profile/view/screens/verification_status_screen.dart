import 'package:ayar_app/features/profile/view/widgets/profile_section_scaffold.dart';
import 'package:ayar_app/theme/ayar_theme.dart';
import 'package:ayar_app/widgets/ayar_button.dart';
import 'package:ayar_app/widgets/star_pattern_background.dart';
import 'package:ayar_app/ui/ayar_material.dart';

class VerificationStatusScreen extends StatelessWidget {
  const VerificationStatusScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ProfileSectionScaffold(
      title: 'Verification Status',
      icon: Icons.verified_user_outlined,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(32),
        child: StarPatternBackground(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                const _TierBadge(),
                const SizedBox(height: 28),
                const _VerificationDetail(
                  icon: Icons.flag,
                  label: 'Nationality',
                  value: 'Kuwaiti',
                ),
                const SizedBox(height: 18),
                const _VerificationDetail(
                  icon: Icons.phone_android,
                  label: 'Phone',
                  value: '+965 12345678',
                ),
                const SizedBox(height: 18),
                const _VerificationDetail(
                  icon: Icons.email_outlined,
                  label: 'Email',
                  value: 'mhakimkwt@gmail.com',
                ),
                const SizedBox(height: 28),
                AyarButton(
                  label: 'Proceed to Tier 2 Verification',
                  onPressed: () {},
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TierBadge extends StatelessWidget {
  const _TierBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 32),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: Colors.white.withOpacity(0.12)),
        gradient: const LinearGradient(
          colors: [Color(0xFF3A3630), Color(0xFF1F1E1E)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.shield_moon_outlined, size: 48, color: AyarTheme.gold),
          const SizedBox(height: 16),
          Text('TIER 1', style: AyarTheme.title.copyWith(letterSpacing: 2)),
          const SizedBox(height: 6),
          Text(
            'VERIFIED',
            style: AyarTheme.body.copyWith(
              color: AyarTheme.gold,
              letterSpacing: 1.2,
            ),
          ),
        ],
      ),
    );
  }
}

class _VerificationDetail extends StatelessWidget {
  const _VerificationDetail({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        color: Colors.black.withOpacity(0.25),
        border: Border.all(color: Colors.white.withOpacity(0.08)),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              color: Colors.white.withOpacity(0.05),
            ),
            child: Icon(icon, color: AyarTheme.gold),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: AyarTheme.hint),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: AyarTheme.body.copyWith(color: Colors.white),
                ),
              ],
            ),
          ),
          const Icon(Icons.check_circle, color: AyarTheme.gold),
        ],
      ),
    );
  }
}
