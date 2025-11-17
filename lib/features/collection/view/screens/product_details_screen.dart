import 'package:ayar_app/features/collection/controller/cart_controller.dart';
import 'package:ayar_app/features/collection/data/collection_static_data.dart';
import 'package:ayar_app/features/collection/view/screens/cart_screen.dart';
import 'package:ayar_app/features/collection/view/widgets/collection_section_scaffold.dart';
import 'package:ayar_app/features/collection/view/widgets/quantity_selector.dart';
import 'package:ayar_app/theme/ayar_theme.dart';
import 'package:ayar_app/ui/ayar_material.dart';

class ProductDetailsScreen extends StatefulWidget {
  const ProductDetailsScreen({super.key, required this.product});

  final Product product;

  @override
  State<ProductDetailsScreen> createState() => _ProductDetailsScreenState();
}

class _ProductDetailsScreenState extends State<ProductDetailsScreen> {
  int _qty = 1;

  @override
  Widget build(BuildContext context) {
    final product = widget.product;
    final bool exists = cartController.items.any(
      (item) => item.product.id == product.id,
    );

    return CollectionSectionScaffold(
      showBackButton: false,
      actions: [
        IconButton(
          onPressed: () {
            Navigator.of(
              context,
            ).push(MaterialPageRoute(builder: (_) => const CartScreen()));
          },
          icon: Stack(
            children: [
              const Icon(Icons.shopping_cart_outlined, color: Colors.white),
              if (!cartController.isEmpty)
                Positioned(
                  right: 0,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(
                      color: AyarTheme.gold,
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      cartController.totalItems.toString(),
                      style: AyarTheme.hint.copyWith(
                        color: AyarTheme.charcoal,
                        fontSize: 10,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
      child: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      IconButton(
                        onPressed: () => Navigator.of(context).maybePop(),
                        icon: const Icon(
                          Icons.arrow_back_ios_new,
                          color: Colors.white,
                        ),
                      ),
                      const Spacer(),
                      IconButton(
                        onPressed: () {},
                        icon: const Icon(Icons.search, color: Colors.white70),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  _ProductHero(product: product),
                  const SizedBox(height: 16),
                  Text(
                    product.name,
                    style: AyarTheme.title.copyWith(fontSize: 20),
                  ),
                  const SizedBox(height: 8),
                  Text(product.description, style: AyarTheme.body),
                  const SizedBox(height: 16),
                  _InfoGrid(product: product),
                  const SizedBox(height: 16),
                  _PriceRow(
                    price: product.price,
                    child: QuantitySelector(
                      value:
                          exists
                              ? cartController.items
                                  .firstWhere(
                                    (item) => item.product.id == product.id,
                                  )
                                  .quantity
                              : _qty,
                      onIncrement: () {
                        if (exists) {
                          cartController.increment(product);
                          setState(() {});
                        } else {
                          setState(() => _qty++);
                        }
                      },
                      onDecrement: () {
                        if (exists) {
                          cartController.decrement(product);
                          setState(() {});
                        } else if (_qty > 1) {
                          setState(() => _qty--);
                        }
                      },
                    ),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
          _BottomButton(
            label: exists ? 'Go to Cart' : 'Add to Cart',
            price: product.price * (exists ? 1 : _qty),
            onTap: () {
              if (exists) {
                Navigator.of(
                  context,
                ).push(MaterialPageRoute(builder: (_) => const CartScreen()));
              } else {
                cartController.add(product, quantity: _qty);
                setState(() {});
              }
            },
          ),
        ],
      ),
    );
  }
}

class _ProductHero extends StatelessWidget {
  const _ProductHero({required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(26),
      child: AspectRatio(
        aspectRatio: 1,
        child: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFFF7E3A0), Color(0xFFE2BE70)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: const Center(
            child: Icon(Icons.auto_awesome, size: 72, color: Colors.white),
          ),
        ),
      ),
    );
  }
}

class _InfoGrid extends StatelessWidget {
  const _InfoGrid({required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    final items = [
      {'label': 'Product ID', 'value': product.id},
      {'label': 'Weight', 'value': '${product.weight.toStringAsFixed(2)} Gm'},
      {'label': 'Karat', 'value': product.karat},
    ];

    return Row(
      children: List.generate(items.length, (index) {
        final entry = items[index];
        return Expanded(
          child: Container(
            margin: EdgeInsets.only(right: index == items.length - 1 ? 0 : 10),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: AyarTheme.surface,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: Colors.white.withOpacity(0.08)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  entry['label']!,
                  style: AyarTheme.hint.copyWith(color: Colors.white70),
                ),
                const SizedBox(height: 4),
                Text(
                  entry['value']!,
                  style: AyarTheme.body.copyWith(color: Colors.white),
                ),
              ],
            ),
          ),
        );
      }),
    );
  }
}

class _PriceRow extends StatelessWidget {
  const _PriceRow({required this.price, required this.child});

  final double price;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AyarTheme.surface,
        borderRadius: BorderRadius.circular(26),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Price', style: AyarTheme.hint),
                const SizedBox(height: 4),
                Text(
                  '${price.toStringAsFixed(3)} KWD',
                  style: AyarTheme.title.copyWith(fontSize: 20),
                ),
              ],
            ),
          ),
          child,
        ],
      ),
    );
  }
}

class _BottomButton extends StatelessWidget {
  const _BottomButton({
    required this.label,
    required this.onTap,
    required this.price,
  });

  final String label;
  final VoidCallback onTap;
  final double price;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12, top: 12),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Total', style: AyarTheme.hint),
                Text('${price.toStringAsFixed(3)} KWD', style: AyarTheme.title),
              ],
            ),
          ),
          ElevatedButton(
            onPressed: onTap,
            style: ElevatedButton.styleFrom(
              backgroundColor: AyarTheme.gold,
              foregroundColor: AyarTheme.charcoal,
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
              ),
            ),
            child: Text(label, style: AyarTheme.title.copyWith(fontSize: 16)),
          ),
        ],
      ),
    );
  }
}
