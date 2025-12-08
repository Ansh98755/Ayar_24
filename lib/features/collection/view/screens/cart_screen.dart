import 'package:ayar_app/features/collection/controller/cart_controller.dart';
import 'package:ayar_app/features/collection/model/cart_models.dart';
import 'package:ayar_app/features/collection/view/screens/checkout_screen.dart';
import 'package:ayar_app/features/collection/view/widgets/collection_section_scaffold.dart';
import 'package:ayar_app/theme/ayar_theme.dart';
import 'package:ayar_app/ui/ayar_material.dart';
import 'package:ayar_app/widgets/api_error_dialog.dart';
import 'package:ayar_app/widgets/sub_app_bar.dart';
import 'package:ayar_app/widgets/ayar_button.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class CartScreen extends ConsumerStatefulWidget {
  const CartScreen({super.key});

  @override
  ConsumerState<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends ConsumerState<CartScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => ref.read(cartControllerProvider).ensureLoaded(),
    );
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<CartController>(
      cartControllerProvider,
      (previous, next) {
        final message = next.errorMessage;
        if (message != null && message != previous?.errorMessage && mounted) {
          showApiErrorDialog(context, message: message);
        }
      },
    );
    final cart = ref.watch(cartControllerProvider);
    final items = cart.items;
    final isLoading = cart.isLoading && !cart.initialized;
    final isUpdating = cart.isUpdating;

    if (isLoading) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(color: AyarTheme.gold),
        ),
      );
    }

    return CollectionSectionScaffold(
      title: 'My Cart',
      child: Column(
        children: [
          const SubAppBar(
            showFilter: false,
            showCart: false,
            centerContent: SubAppBarCenter(title: 'My Cart'),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Items: ${cart.totalItems}',
                  style: AyarTheme.hint,
                ),
                TextButton(
                  onPressed:
                      cart.isEmpty || isUpdating
                          ? null
                          : () => ref
                              .read(cartControllerProvider)
                              .clearCart(context: context),
                  child: const Text('Clear cart'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 0),
          Expanded(
            child:
                items.isEmpty
                    ? Center(
                      child: Text(
                        'Your cart is empty.',
                        style: AyarTheme.body.copyWith(
                          color: AyarTheme.textPrimary,
                        ),
                      ),
                    )
                    : ListView.separated(
                      padding: const EdgeInsets.only(top: 4),
                      itemCount: items.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        final item = items[index];
                        return _CartItemTile(
                          item: item,
                          onIncrement: isUpdating
                              ? null
                              : () => ref
                                  .read(cartControllerProvider)
                                  .updateQuantity(
                                    item.id,
                                    item.quantity + 1,
                                    context: context,
                                  ),
                          onDecrement: isUpdating
                              ? null
                              : () => ref
                                  .read(cartControllerProvider)
                                  .updateQuantity(
                                    item.id,
                                    item.quantity - 1,
                                    context: context,
                                  ),
                          onRemove: isUpdating
                              ? null
                              : () =>
                                  ref.read(cartControllerProvider).removeItem(
                                        item.id,
                                        context: context,
                                      ),
                        );
                      },
                    ),
          ),
          const SizedBox(height: 16),
          _CartSummary(
            subtotalLabel: cart.subtotalLabel,
            subtotalValue: cart.subtotalValue,
            totalItems: cart.totalItems,
          ),
          const SizedBox(height: 12),
          AyarButton(
            label: 'Complete Order >>>',
            onPressed:
                cart.isEmpty
                    ? null
                    : () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const CheckoutScreen()),
                    ),
            loading: isUpdating,
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}

class _CartItemTile extends StatelessWidget {
  const _CartItemTile({
    required this.item,
    this.onIncrement,
    this.onDecrement,
    this.onRemove,
  });

  final CartItemModel item;
  final VoidCallback? onIncrement;
  final VoidCallback? onDecrement;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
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
                  (item.pictureUrl?.isNotEmpty ?? false)
                      ? Image.network(
                        item.pictureUrl!,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) {
                          return const Icon(
                            Icons.auto_awesome,
                            color: Colors.white,
                          );
                        },
                      )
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
                  item.productName,
                  style: AyarTheme.title.copyWith(fontSize: 16),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Product ID\n${item.productId}',
                        style: AyarTheme.hint.copyWith(fontSize: 12),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(
                        Icons.delete_outline,
                        color: Colors.white54,
                      ),
                      onPressed: onRemove,
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  item.unitPrice ?? '${item.unitPriceValue.toStringAsFixed(3)} KWD',
                  style: AyarTheme.title.copyWith(
                    fontSize: 16,
                    color: AyarTheme.gold,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          _CartQuantityControl(
            quantity: item.quantity,
            onIncrement: onIncrement,
            onDecrement: onDecrement,
          ),
        ],
      ),
    );
  }
}

class _CartQuantityControl extends StatelessWidget {
  const _CartQuantityControl({
    required this.quantity,
    this.onIncrement,
    this.onDecrement,
  });

  final int quantity;
  final VoidCallback? onIncrement;
  final VoidCallback? onDecrement;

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
            onTap: onDecrement,
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Text(
              quantity.toString(),
              style: AyarTheme.title.copyWith(fontSize: 14),
            ),
          ),
          _QtyButton(
            icon: Icons.add,
            onTap: onIncrement,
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
  const _CartSummary({
    required this.subtotalLabel,
    required this.subtotalValue,
    required this.totalItems,
  });

  final String subtotalLabel;
  final double subtotalValue;
  final int totalItems;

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
            title: 'Items',
            subtitle: 'x $totalItems',
            value:
                subtotalLabel.isNotEmpty
                    ? subtotalLabel
                    : '${subtotalValue.toStringAsFixed(3)} KWD',
          ),
          const Divider(color: Colors.white24, height: 24),
          _SummaryRow(
            title: 'Total item price',
            value:
                subtotalLabel.isNotEmpty
                    ? subtotalLabel
                    : '${subtotalValue.toStringAsFixed(3)} KWD',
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
