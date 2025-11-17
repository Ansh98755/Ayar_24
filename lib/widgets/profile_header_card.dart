import 'package:ayar_app/theme/ayar_theme.dart';
import 'package:ayar_app/ui/ayar_material.dart';

class ProfileHeaderCard extends StatelessWidget {
  const ProfileHeaderCard({
    super.key,
    required this.name,
    required this.subtitle,
    this.badges = const ['✔', '⚙', '⭐'],
  });

  final String name;
  final String subtitle;
  final List<String> badges;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AyarTheme.surface,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 32,
            backgroundColor: AyarTheme.gold.withOpacity(0.2),
            child: const Icon(Icons.person, color: AyarTheme.gold),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: AyarTheme.title.copyWith(fontSize: 18)),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Text(subtitle, style: AyarTheme.body),
                    const SizedBox(width: 8),
                    for (final badge in badges)
                      Padding(
                        padding: const EdgeInsets.only(right: 4),
                        child: Text(badge, style: AyarTheme.body),
                      ),
                  ],
                ),
              ],
            ),
          )
        ],
      ),
    );
  }
}
