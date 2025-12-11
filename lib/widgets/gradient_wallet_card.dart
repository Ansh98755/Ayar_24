import 'package:ayar_app/theme/ayar_theme.dart';
import 'package:ayar_app/ui/ayar_material.dart';
import 'package:ayar_app/widgets/price_trend_icon.dart';

class GradientWalletCard extends StatelessWidget {
  const GradientWalletCard({
    super.key,
    required this.title,
    required this.available,
    required this.perOunce,
    required this.onViewDetails,
    required this.gradient,
    this.icon,
  });

  final String title;
  final String available;
  final String perOunce;
  final VoidCallback onViewDetails;
  final Gradient gradient;
  final Widget? icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: gradient,
        borderRadius: BorderRadius.circular(28),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: AyarTheme.title.copyWith(color: AyarTheme.charcoal),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '$available Available',
                      style: AyarTheme.body.copyWith(color: AyarTheme.charcoal),
                    ),
                  ],
                ),
              ),
              TextButton(
                onPressed: onViewDetails,
                style: TextButton.styleFrom(
                  foregroundColor: AyarTheme.charcoal,
                  backgroundColor: Colors.white.withOpacity(0.5),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                ),
                child: const Text('View Details'),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text('Per Ounce', style: AyarTheme.body.copyWith(color: AyarTheme.charcoal)),
          const SizedBox(height: 4),
          Row(
            children: [
              Text(
                perOunce,
                style:
                    AyarTheme.title.copyWith(
                      color: AyarTheme.charcoal,
                      fontSize: 22,
                    ),
              ),
              const SizedBox(width: 8),
              const PriceTrendIcon(up: true, size: 18),
            ],
          ),
          const SizedBox(height: 12),
          icon ?? const SizedBox.shrink(),
        ],
      ),
    );
  }
}
