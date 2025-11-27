import 'package:ayar_app/ui/ayar_material.dart';

class PaymentMethodOption {
  const PaymentMethodOption({
    required this.id,
    required this.title,
    required this.subtitle,
    this.asset,
  });

  final String id;
  final String title;
  final String subtitle;
  final String? asset;
}

const List<PaymentMethodOption> kPaymentMethods = [
  PaymentMethodOption(
    id: 'knet',
    title: 'K-NET',
    subtitle: 'Pay using KNET payment gateway',
    asset: 'assets/images/knet_logo.png',
  ),
  PaymentMethodOption(
    id: 'wallet',
    title: 'Wallet Fund',
    subtitle: '540.325 KWD Available Funds / Insufficient Funds',
  ),
  PaymentMethodOption(
    id: 'bank',
    title: 'Bank Transfer',
    subtitle: 'Transfer from preferred bank account',
  ),
];

class DeliveryOption {
  const DeliveryOption({required this.title, required this.subtitle});

  final String title;
  final String subtitle;
}

const List<DeliveryOption> kDeliveryOptions = [
  DeliveryOption(
    title: 'Pick-up from store',
    subtitle: 'Collect from the nearest Ayar branch',
  ),
  DeliveryOption(
    title: 'Deliver at home',
    subtitle: 'Doorstep delivery with insurance',
  ),
];

class CartSummaryRow {
  CartSummaryRow({required this.label, required this.value, this.accent});

  final String label;
  final String value;
  final Color? accent;
}

List<CartSummaryRow> buildCartSummary(double subtotal, int totalItems) {
  return [
    CartSummaryRow(
      label: 'Cart Total',
      value: 'x $totalItems  ${subtotal.toStringAsFixed(3)} KWD',
    ),
    CartSummaryRow(label: 'Delivery', value: '-    5.000 KWD'),
  ];
}
