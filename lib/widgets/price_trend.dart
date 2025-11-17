import 'package:ayar_app/ui/ayar_material.dart';

enum PriceTrend { up, down }

extension PriceTrendX on PriceTrend {
  bool get isPositive => this == PriceTrend.up;

  IconData get icon =>
      this == PriceTrend.up ? Icons.arrow_drop_up : Icons.arrow_drop_down;
}
