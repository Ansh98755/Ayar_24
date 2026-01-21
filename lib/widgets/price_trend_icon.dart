import 'package:ayar_app/ui/ayar_material.dart';

/// Renders the price up/down arrow using branded assets.
class PriceTrendIcon extends StatelessWidget {
  const PriceTrendIcon({super.key, this.up = true, this.size = 18});

  final bool up;
  final double size;

  @override
  Widget build(BuildContext context) {
    final asset =
        up
            ? 'assets/icons/price_up_icon.png'
            : 'assets/icons/price_down_icon.png';
    return Image.asset(
      asset,
      width: size,
      height: size,
      fit: BoxFit.contain,
      errorBuilder:
          (_, __, ___) =>
              Icon(up ? Icons.trending_up : Icons.trending_down, size: size),
    );
  }
}
