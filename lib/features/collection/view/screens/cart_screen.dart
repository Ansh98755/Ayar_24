import 'package:ayar_app/features/collection/controller/cart_controller.dart';
import 'package:ayar_app/features/collection/view/screens/delivery_screen.dart';
import 'package:ayar_app/features/collection/view/widgets/collection_section_scaffold.dart';
import 'package:ayar_app/features/collection/view/widgets/quantity_selector.dart';
import 'package:ayar_app/theme/ayar_theme.dart';
import 'package:ayar_app/ui/ayar_material.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  @override
  void initState() {
    super.initState();
    cartController.addListener(_listener);
  }

  @override
  void dispose() {
    cartController.removeListener(_listener);
    super.dispose();
  }

  void _listener() => setState(() {});

  @override
  Widget build(BuildContext context) {
    return CollectionSectionScaffold(
      title: 'My Cart',
      child: Column(
        children: [
          Expanded(
            child: ListView.separated(
              itemCount: cartController.items.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final item = cartController.items[index];
                return _CartItemTile(item: item);
              },
            ),
          ),
          const SizedBox(height: 16),
          _CartSummary(subtotal: cartController.subtotal),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed:
                  cartController.isEmpty
                      ? null
                      : () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const DeliveryScreen(),
                        ),
                      ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AyarTheme.gold,
                foregroundColor: AyarTheme.charcoal,
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 16,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24),
                ),
              ),
              child: Text(
                'Complete Order >>>',
                style: AyarTheme.title.copyWith(fontSize: 16),
              ),
            ),
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}

class _CartItemTile extends StatelessWidget {
  const _CartItemTile({required this.item});

  final CartItem item;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AyarTheme.surface,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(18),
            child: Container(
              width: 72,
              height: 72,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFFF7E3A0), Color(0xFFE2BE70)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: const Icon(Icons.auto_awesome, color: Colors.white),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${item.product.name} | ${item.product.karat}',
                  style: AyarTheme.title.copyWith(fontSize: 16),
                ),
                Text('Product ID ${item.product.id}', style: AyarTheme.hint),
                Text(
                  'Weight ${item.product.weight.toStringAsFixed(2)} Gm',
                  style: AyarTheme.hint,
                ),
                Text(
                  '${item.product.price.toStringAsFixed(3)} KWD',
                  style: AyarTheme.body.copyWith(color: AyarTheme.gold),
                ),
              ],
            ),
          ),
          Column(
            children: [
              QuantitySelector(
                value: item.quantity,
                compact: true,
                onIncrement: () => cartController.increment(item.product),
                onDecrement: () => cartController.decrement(item.product),
              ),
              IconButton(
                icon: const Icon(Icons.chevron_right, color: Colors.white54),
                onPressed: () {},
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CartSummary extends StatelessWidget {
  const _CartSummary({required this.subtotal});

  final double subtotal;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AyarTheme.surface,
        borderRadius: BorderRadius.circular(26),
      ),
      child: Column(
        children: [
          _SummaryRow(
            title: 'Pearl Bangles 24.44 Gm',
            subtitle: 'x ${cartController.totalItems}',
            value: '${subtotal.toStringAsFixed(3)} KWD',
          ),
          const Divider(color: Colors.white24, height: 24),
          _SummaryRow(
            title: 'Total item price',
            value: '${subtotal.toStringAsFixed(3)} KWD',
            highlight: true,
          ),
        ],
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({
    required this.title,
    required this.value,
    this.subtitle,
    this.highlight = false,
  });

  final String title;
  final String value;
  final String? subtitle;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style:
                    highlight
                        ? AyarTheme.title
                        : AyarTheme.body.copyWith(color: Colors.white70),
              ),
              if (subtitle != null) Text(subtitle!, style: AyarTheme.hint),
            ],
          ),
        ),
        Text(
          value,
          style:
              highlight
                  ? AyarTheme.title.copyWith(color: AyarTheme.gold)
                  : AyarTheme.body.copyWith(color: Colors.white),
        ),
      ],
    );
  }
}
