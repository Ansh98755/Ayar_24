import 'package:ayar_app/theme/ayar_theme.dart';
import 'package:ayar_app/ui/ayar_material.dart';

class CollectionCategory {
  const CollectionCategory({
    required this.id,
    required this.name,
    required this.thumbnail,
    required this.products,
  });

  final String id;
  final String name;
  final String thumbnail;
  final List<Product> products;
}

class Product {
  const Product({
    required this.id,
    required this.name,
    required this.price,
    required this.weight,
    required this.karat,
    required this.description,
    required this.image,
  });

  final String id;
  final String name;
  final double price;
  final double weight;
  final String karat;
  final String description;
  final String image;
}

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

const _description =
    'Plated pearl bangles are elegant wrist accessories featuring pearls set in metal, combining classic charm with modern style.';

const List<CollectionCategory> kCollections = [
  CollectionCategory(
    id: 'half-set',
    name: 'Half Set',
    thumbnail: '',
    products: [
      Product(
        id: 'BN-123432',
        name: 'Pearl Bangles',
        price: 120.445,
        weight: 24.44,
        karat: '18K',
        description: _description,
        image: '',
      ),
      Product(
        id: 'BN-123433',
        name: 'Golden Studs',
        price: 342.55,
        weight: 30.22,
        karat: '18K',
        description: _description,
        image: '',
      ),
    ],
  ),
  CollectionCategory(
    id: 'earrings',
    name: 'Earrings',
    thumbnail: '',
    products: [
      Product(
        id: 'ER-2222',
        name: 'Classic Earrings',
        price: 210.77,
        weight: 12.3,
        karat: '22K',
        description: _description,
        image: '',
      ),
      Product(
        id: 'ER-3333',
        name: 'Elegant Drops',
        price: 198.45,
        weight: 10.2,
        karat: '18K',
        description: _description,
        image: '',
      ),
    ],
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
