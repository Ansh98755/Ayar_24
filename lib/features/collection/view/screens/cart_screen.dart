import 'package:ayar_app/features/collection/controller/cart_controller.dart';
import 'package:ayar_app/features/collection/view/screens/checkout_screen.dart';
import 'package:ayar_app/features/collection/view/widgets/collection_section_scaffold.dart';
import 'package:ayar_app/features/collection/view/widgets/quantity_selector.dart';
import 'package:ayar_app/theme/ayar_theme.dart';
import 'package:ayar_app/ui/ayar_material.dart';
import 'package:ayar_app/widgets/sub_app_bar.dart';
import 'package:ayar_app/widgets/ayar_button.dart';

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
          const SubAppBar(
            showFilter: false,
            showCart: false,
            centerContent: SubAppBarCenter(title: 'My Cart'),
          ),
          const SizedBox(height: 16),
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
          AyarButton(
            label: 'Complete Order >>>',
            onPressed:
                cartController.isEmpty
                    ? null
                    : () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const CheckoutScreen()),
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
    final product = item.product;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AyarTheme.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: Colors.white.withOpacity(0.05)),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(18),
            child: Container(
              width: 90,
              height: 90,
              color: Colors.white.withOpacity(0.08),
              child:
                  product.image.isNotEmpty
                      ? Image.asset(product.image, fit: BoxFit.cover)
                      : const Icon(Icons.auto_awesome, color: Colors.white),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '${product.name} | ${product.karat}',
                  style: AyarTheme.title.copyWith(fontSize: 16),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Product ID\n${product.id}',
                        style: AyarTheme.hint.copyWith(fontSize: 12),
                      ),
                    ),
                    Expanded(
                      child: Text(
                        'Weight\n${product.weight.toStringAsFixed(2)} Gm',
                        style: AyarTheme.hint.copyWith(fontSize: 12),
                      ),
                    ),
                    const Icon(Icons.chevron_right, color: Colors.white54),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  '${product.price.toStringAsFixed(3)} KWD',
                  style: AyarTheme.title.copyWith(
                    fontSize: 16,
                    color: AyarTheme.gold,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          _CartQuantityControl(item: item),
        ],
      ),
    );
  }
}

class _CartQuantityControl extends StatelessWidget {
  const _CartQuantityControl({required this.item});

  final CartItem item;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: Colors.white.withOpacity(0.15)),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _QtyButton(
            icon: Icons.remove,
            onTap: () => cartController.decrement(item.product),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Text(
              item.quantity.toString(),
              style: AyarTheme.title.copyWith(fontSize: 14),
            ),
          ),
          _QtyButton(
            icon: Icons.add,
            onTap: () => cartController.increment(item.product),
            highlight: true,
          ),
        ],
      ),
    );
  }
}

class _QtyButton extends StatelessWidget {
  const _QtyButton({required this.icon, this.onTap, this.highlight = false});

  final IconData icon;
  final VoidCallback? onTap;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 28,
        height: 28,
        decoration: BoxDecoration(
          color:
              highlight ? AyarTheme.gold : AyarTheme.surface.withOpacity(0.5),
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white.withOpacity(0.3)),
        ),
        child: Icon(
          icon,
          size: 16,
          color: highlight ? AyarTheme.charcoal : Colors.white,
        ),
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
