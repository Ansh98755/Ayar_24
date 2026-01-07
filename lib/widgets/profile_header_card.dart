import 'package:ayar_app/theme/ayar_theme.dart';
import 'package:ayar_app/ui/ayar_material.dart';

class ProfileHeaderCard extends StatelessWidget {
  const ProfileHeaderCard({
    super.key,
    required this.name,
    this.subtitle,
    this.badges = const [],
    this.avatarUrl,
    this.trailing,
    this.tier1Verified = false,
    this.tier2Verified = false,
    this.tier3Approved = false,
  });

  final String name;
  final String? subtitle;
  final List<String> badges;
  final String? avatarUrl;
  final Widget? trailing;
  final bool tier1Verified;
  final bool tier2Verified;
  final bool tier3Approved;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AyarTheme.surface,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 32,
            backgroundColor: AyarTheme.gold.withOpacity(0.2),
            backgroundImage:
                avatarUrl != null && avatarUrl!.isNotEmpty
                    ? NetworkImage(avatarUrl!)
                    : null,
            onBackgroundImageError:
                avatarUrl != null ? (_, __) {} : null, // fall back to icon
            child:
                avatarUrl == null || avatarUrl!.isEmpty
                    ? const Icon(Icons.person, color: AyarTheme.gold)
                    : null,
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // User Name with 28px font size
                Text(
                  name,
                  style: TextStyle(
                    fontFamily: AyarTheme.primaryFontFamily,
                    fontSize: 28,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                // Verification Status with Icons
                if (tier1Verified || tier2Verified || tier3Approved) ...[
                  const SizedBox(height: 8),
                  _VerificationStatus(
                    tier1Verified: tier1Verified,
                    tier2Verified: tier2Verified,
                    tier3Approved: tier3Approved,
                  ),
                ],
                if (subtitle != null && subtitle!.isNotEmpty && !tier1Verified && !tier2Verified && !tier3Approved) ...[
                  const SizedBox(height: 6),
                  Text(
                    subtitle!,
                    style: AyarTheme.body,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
                if (badges.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children:
                        badges
                            .where((badge) => badge.trim().isNotEmpty)
                            .map((badge) => _Badge(label: badge.trim()))
                            .toList(),
                  ),
                ],
              ],
            ),
          ),
          if (trailing != null) ...[
            const SizedBox(width: 12),
            trailing!,
          ],
        ],
      ),
    );
  }
}

class _VerificationStatus extends StatelessWidget {
  const _VerificationStatus({
    required this.tier1Verified,
    required this.tier2Verified,
    required this.tier3Approved,
  });

  final bool tier1Verified;
  final bool tier2Verified;
  final bool tier3Approved;

  String get _verificationText {
    if (tier3Approved) return 'Tier 3 Verified';
    if (tier2Verified) return 'Tier 2 Verified';
    if (tier1Verified) return 'Tier 1 Verified';
    return '';
  }

  List<String> get _tierIcons {
    final icons = <String>[];
    if (tier1Verified) icons.add('assets/icons/tier1.png');
    if (tier2Verified) icons.add('assets/icons/tier2.png');
    if (tier3Approved) icons.add('assets/icons/tier3.png');
    return icons;
  }

  @override
  Widget build(BuildContext context) {
    final icons = _tierIcons;
    if (icons.isEmpty) return const SizedBox.shrink();

    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        // Verification Text
        Text(
          _verificationText,
          style: TextStyle(
            fontFamily: AyarTheme.primaryFontFamily,
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: Colors.white,
          ),
        ),
        // Tier Icons
        if (icons.isNotEmpty) ...[
          const SizedBox(width: 8),
          ...icons.map((iconPath) => Padding(
                padding: const EdgeInsets.only(right: 4),
                child: Image.asset(
                  iconPath,
                  width: 24,
                  height: 24,
                  errorBuilder: (_, __, ___) => const SizedBox(
                    width: 24,
                    height: 24,
                  ),
                ),
              )),
        ],
      ],
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AyarTheme.gold.withOpacity(0.12),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AyarTheme.gold.withOpacity(0.5)),
      ),
      child: Text(
        label,
        style: AyarTheme.body.copyWith(
          color: AyarTheme.textPrimary,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
