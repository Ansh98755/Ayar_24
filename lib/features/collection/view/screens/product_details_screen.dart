import 'package:ayar_app/features/collection/controller/cart_controller.dart';
import 'package:ayar_app/features/collection/model/category_models.dart';
import 'package:ayar_app/features/collection/view/screens/cart_screen.dart';
import 'package:ayar_app/features/collection/view/widgets/collection_section_scaffold.dart';
import 'package:ayar_app/features/collection/view/widgets/quantity_selector.dart';
import 'package:ayar_app/theme/ayar_theme.dart';
import 'package:ayar_app/ui/ayar_material.dart';
import 'package:ayar_app/widgets/api_error_dialog.dart';
import 'package:ayar_app/widgets/sub_app_bar.dart';
import 'package:ayar_app/widgets/ayar_button.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ProductDetailsScreen extends ConsumerStatefulWidget {
  const ProductDetailsScreen({super.key, required this.product});

  final CategoryProduct product;

  @override
  ConsumerState<ProductDetailsScreen> createState() =>
      _ProductDetailsScreenState();
}

class _ProductDetailsScreenState extends ConsumerState<ProductDetailsScreen> {
  int _qty = 1;

  @override
  void initState() {
    super.initState();
    // Product details screen does not hit an API right now; log the payload we already have.
    final product = widget.product;
    debugPrint(
      '[PRODUCT_DETAIL][INIT] Showing product id=${product.id}, name=${product.name}, price=${product.price}, image=${product.imageUrl}, shortDesc=${product.shortDescription ?? ''}',
    );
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
    final product = widget.product;
    final existing = cart.itemForProduct(product.id);
    final bool exists = existing != null;

    return CollectionSectionScaffold(
      showBackButton: false,
      actions: [],
      child: Column(
        children: [
          SubAppBar(
            showFilter: false,
            showCart: false,
            centerContent: SubAppBarCenter(
              title: 'Product Details',
              trailingWidget: _CartButton(
                count:
                    cart.isEmpty ? null : cart.totalItems,
                onTap: () {
                  Navigator.of(
                    context,
                  ).push(MaterialPageRoute(builder: (_) => const CartScreen()));
                },
              ),
            ),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _ProductHero(product: product),
                  const SizedBox(height: 16),
                  Text(
                    product.name,
                    style: AyarTheme.title.copyWith(fontSize: 20),
                  ),
                  const SizedBox(height: 8),
                  if (product.shortDescription != null &&
                      product.shortDescription!.isNotEmpty)
                    Text(product.shortDescription!, style: AyarTheme.body),
                  const SizedBox(height: 16),
                  _InfoGrid(product: product),
                  const SizedBox(height: 16),
                  _PriceRow(
                    price: product.price,
                    child: QuantitySelector(
                      value: existing?.quantity ?? _qty,
                      onIncrement: () async {
                        if (cart.isUpdating) return;
                        if (existing != null) {
                          await ref
                              .read(cartControllerProvider)
                              .updateQuantity(
                                existing.id,
                                existing.quantity + 1,
                                context: context,
                              );
                        } else {
                          setState(() => _qty++);
                        }
                      },
                      onDecrement: () async {
                        if (cart.isUpdating) return;
                        if (existing != null) {
                          final nextQty = existing.quantity - 1;
                          if (nextQty <= 0) {
                            await ref
                                .read(cartControllerProvider)
                                .removeItem(existing.id, context: context);
                          } else {
                            await ref
                                .read(cartControllerProvider)
                                .updateQuantity(
                                  existing.id,
                                  nextQty,
                                  context: context,
                                );
                          }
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
            price:
                exists
                    ? (existing!.subTotalValue != 0
                        ? existing.subTotalValue
                        : existing.unitPriceValue * existing.quantity)
                    : product.price * _qty,
            onTap: () async {
              if (cart.isUpdating) return;
              if (exists) {
                Navigator.of(
                  context,
                ).push(MaterialPageRoute(builder: (_) => const CartScreen()));
              } else {
                await ref
                    .read(cartControllerProvider)
                    .addProduct(
                      product,
                      quantity: _qty,
                      context: context,
                    );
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

  final CategoryProduct product;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(26),
      child: AspectRatio(
        aspectRatio: 1,
        child:
            product.imageUrl.isEmpty
                ? Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Color(0xFFF7E3A0), Color(0xFFE2BE70)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                    ),
                    child: const Center(
                      child: Icon(
                        Icons.auto_awesome,
                        size: 72,
                        color: Colors.white,
                      ),
                    ),
                  )
                : Image.network(
                    product.imageUrl,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) {
                      return Container(
                        decoration: const BoxDecoration(
                          gradient: LinearGradient(
                            colors: [Color(0xFFF7E3A0), Color(0xFFE2BE70)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                        ),
                        child: const Center(
                          child: Icon(
                            Icons.auto_awesome,
                            size: 72,
                            color: Colors.white,
                          ),
                        ),
                      );
                    },
                  ),
      ),
    );
  }
}

class _InfoGrid extends StatelessWidget {
  const _InfoGrid({required this.product});

  final CategoryProduct product;

  @override
  Widget build(BuildContext context) {
    final items = [
      {'label': 'Product ID', 'value': '${product.id}'},
      {'label': 'Price', 'value': '${product.price.toStringAsFixed(3)} KWD'},
      {'label': 'Name', 'value': product.name},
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
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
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
          AyarButton(label: label, onPressed: onTap, expanded: false),
        ],
      ),
    );
  }
}

class _CartButton extends StatelessWidget {
  const _CartButton({this.count, this.onTap});

  final int? count;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Image.asset(
            'assets/images/search/cart_icon.png',
            color: Colors.white,
            width: 24,
            height: 24,
          ),
          if ((count ?? 0) > 0)
            Positioned(
              right: -4,
              top: -6,
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: const BoxDecoration(
                  color: AyarTheme.gold,
                  shape: BoxShape.circle,
                ),
                child: Text(
                  '$count',
                  style: AyarTheme.hint.copyWith(
                    color: AyarTheme.charcoal,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
