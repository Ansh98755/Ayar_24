import 'package:ayar_app/features/profile/controller/order_controller.dart';
import 'package:ayar_app/features/profile/data/order_models.dart';
import 'package:ayar_app/features/profile/view/screens/order_details_screen.dart';
import 'package:ayar_app/features/profile/view/widgets/profile_section_scaffold.dart';
import 'package:ayar_app/theme/ayar_theme.dart';
import 'package:ayar_app/ui/ayar_material.dart';
import 'package:ayar_app/widgets/api_error_dialog.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class OrderHistoryScreen extends ConsumerStatefulWidget {
  const OrderHistoryScreen({super.key});

  @override
  ConsumerState<OrderHistoryScreen> createState() => _OrderHistoryScreenState();
}

class _OrderHistoryScreenState extends ConsumerState<OrderHistoryScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref.read(orderListControllerProvider.notifier).load();
    });
  }

  Future<void> _reload() {
    return ref.read(orderListControllerProvider.notifier).load(force: true);
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(orderListControllerProvider);

    // Listen for errors
    ref.listen<OrderListState>(
      orderListControllerProvider,
      (previous, next) {
        if (next.error != null && next.error != previous?.error && mounted) {
          showApiErrorDialog(context, message: next.error!);
        }
      },
    );

    return ProfileSectionScaffold(
      title: 'Order History',
      iconAssetPath: 'assets/icons/profile/order_history.png',
      onRefresh: _reload,
      child: RefreshIndicator(
        color: AyarTheme.gold,
        onRefresh: _reload,
        child: state.loading && state.orders.isEmpty
            ? const Center(
                child: CircularProgressIndicator(color: AyarTheme.gold),
              )
            : state.orders.isEmpty
                ? const _OrderEmptyState()
                : ListView.builder(
                    physics: const AlwaysScrollableScrollPhysics(
                      parent: BouncingScrollPhysics(),
                    ),
                    padding: const EdgeInsets.only(bottom: 32),
                    itemCount: state.orders.length + 1, // +1 for title
                    itemBuilder: (context, index) {
                      if (index == 0) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 16),
                          child: Text(
                            'Order History',
                            style: AyarTheme.title.copyWith(fontSize: 18),
                          ),
                        );
                      }
                      final order = state.orders[index - 1];
                      return Padding(
                        padding: EdgeInsets.only(
                          bottom: index < state.orders.length ? 16 : 0,
                        ),
                        child: _OrderCard(
                          order: order,
                          index: index - 1,
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => OrderDetailsScreen(
                                  orderId: order.id,
                                ),
                              ),
                            );
                          },
                        ),
                      );
                    },
                  ),
      ),
    );
  }
}

class _OrderCard extends StatelessWidget {
  const _OrderCard({
    required this.order,
    required this.index,
    required this.onTap,
  });

  final OrderDto order;
  final int index;
  final VoidCallback onTap;

  String _getProductName() {
    if (order.items != null && order.items!.isNotEmpty) {
      return order.items!.first.productName;
    }
    return 'Order #${order.orderNumber}';
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AyarTheme.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.white.withOpacity(0.05)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Product preview image
            _ProductPreview(
              index: index,
              imageUrl: order.items?.firstOrNull?.pictureUrl,
            ),
            const SizedBox(width: 16),
            // Order details
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _getProductName(),
                    style: AyarTheme.body.copyWith(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Order #${order.orderNumber}',
                    style: AyarTheme.body.copyWith(
                      color: Colors.white54,
                      fontSize: 13,
                    ),
                  ),
                  if (order.fulfillmentType != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      'Type: ${order.fulfillmentType}',
                      style: AyarTheme.body.copyWith(
                        color: Colors.white54,
                        fontSize: 13,
                      ),
                    ),
                  ],
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: order.statusColor.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      order.orderStatus,
                      style: AyarTheme.body.copyWith(
                        color: order.statusColor,
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Icon(Icons.chevron_right, color: Colors.white30),
          ],
        ),
      ),
    );
  }
}

class _ProductPreview extends StatelessWidget {
  const _ProductPreview({
    required this.index,
    this.imageUrl,
  });

  final int index;
  final String? imageUrl;

  @override
  Widget build(BuildContext context) {
    final gradients = [
      [const Color(0xFF5A4F3E), const Color(0xFF2A2520)],
      [const Color(0xFF444C4F), const Color(0xFF1E2224)],
      [const Color(0xFF5E4550), const Color(0xFF2A1E24)],
    ];
    final gradient = gradients[index % gradients.length];

    if (imageUrl != null && imageUrl!.isNotEmpty) {
      return Container(
        width: 64,
        height: 64,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          color: AyarTheme.surface,
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(14),
          child: Image.network(
            imageUrl!,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) {
              return Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  gradient: LinearGradient(
                    colors: gradient,
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Icon(
                  Icons.auto_awesome,
                  color: AyarTheme.gold.withOpacity(0.7),
                ),
              );
            },
          ),
        ),
      );
    }

    return Container(
      width: 64,
      height: 64,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        gradient: LinearGradient(
          colors: gradient,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Icon(Icons.auto_awesome, color: AyarTheme.gold.withOpacity(0.7)),
    );
  }
}

class _OrderEmptyState extends StatelessWidget {
  const _OrderEmptyState();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          'Oops!',
          style: AyarTheme.title.copyWith(
            fontSize: 24,
            fontWeight: FontWeight.w600,
            color: Colors.white70,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 8),
        Text(
          'No Order History Found!',
          style: AyarTheme.title.copyWith(
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: Colors.white54,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 24),
        Icon(
          Icons.receipt_long_outlined,
          size: 80,
          color: AyarTheme.gold.withOpacity(0.5),
        ),
      ],
    );
  }
}
