import 'package:ayar_app/features/home/controller/metal_price_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Exposes the shared 15s refresh countdown from the metal price controller so
/// any AyarAppBar can display the ticking timer without duplicating logic.
final refreshCountdownProvider = Provider<int>((ref) {
  return ref.watch(
    metalPriceControllerProvider.select((state) => state.secondsLeft),
  );
});
