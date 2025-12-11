import 'package:ayar_app/features/home/model/metal_price_models.dart';

class CalculatedMetalPrice {
  const CalculatedMetalPrice({
    required this.label,
    required this.buyPrice,
    required this.sellPrice,
    required this.metal,
  });

  final String label;
  final double buyPrice;
  final double sellPrice;
  final MetalType metal;
}
