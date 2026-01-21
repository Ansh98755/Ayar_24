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
    ref.listen<OrderListState>(orderListControllerProvider, (previous, next) {
      if (next.error != null && next.error != previous?.error && mounted) {
        showApiErrorDialog(context, message: next.error!);
      }
    });

    return ProfileSectionScaffold(
      title: 'Order History',
      iconAssetPath: 'assets/icons/profile/order_history.png',
      onRefresh: _reload,
      child: RefreshIndicator(
        color: AyarTheme.gold,
        onRefresh: _reload,
        child: Builder(
          builder: (context) {
            if (state.loading && state.orders.isEmpty) {
              return const Center(
                child: CircularProgressIndicator(color: AyarTheme.gold),
              );
            }
            if (state.orders.isEmpty) {
              return LayoutBuilder(
                builder: (context, constraints) {
                  return SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: constraints.maxHeight,
                      ),
                      child: const _OrderEmptyState(),
                    ),
                  );
                },
              );
            }
            return ListView.separated(
              physics: const AlwaysScrollableScrollPhysics(
                parent: BouncingScrollPhysics(),
              ),
              padding: const EdgeInsets.only(bottom: 24),
              itemCount: state.orders.length,
              separatorBuilder: (_, __) => const SizedBox(height: 14),
              itemBuilder: (context, index) {
                final order = state.orders[index];
                return _OrderCard(
                  order: order,
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => OrderDetailsScreen(orderId: order.id),
                      ),
                    );
                  },
                );
              },
            );
          },
        ),
      ),
    );
  }
}

class _OrderCard extends StatelessWidget {
  const _OrderCard({required this.order, required this.onTap});

  final OrderDto order;
  final VoidCallback onTap;

  String get _orderNumberLabel {
    final raw = order.displayOrderNumber;
    final resolved = raw.isEmpty ? order.id.toString() : raw;
    return resolved.startsWith('#') ? resolved : '#$resolved';
  }

  String get _orderAmount {
    if (order.orderTotal.trim().isNotEmpty) return order.orderTotal;
    return '${order.orderTotalValue.toStringAsFixed(3)} KWD';
  }

  // Order Number style: Bold, 24px, line-height 32px, center aligned
  TextStyle get _titleStyle => TextStyle(
    fontFamily: AyarTheme.primaryFontFamily,
    fontWeight: FontWeight.w700, // Bold
    fontSize: 24, // 24px
    height: 32 / 24, // line-height 32px
    letterSpacing: 0,
    color: Colors.white,
  );

  // Status and Amount style: Regular, 22px, line-height 32px
  TextStyle get _metaStyle => TextStyle(
    fontFamily: AyarTheme.primaryFontFamily,
    fontWeight: FontWeight.w400, // Regular
    fontSize: 22, // 22px
    height: 32 / 22, // line-height 32px
    letterSpacing: 0,
    color: Colors.white,
  );

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.fromLTRB(16, 14, 12, 14),
        decoration: BoxDecoration(
          color: const Color(0xFF3D3D3D),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Order Number: $_orderNumberLabel',
                    style: _titleStyle,
                    textAlign:
                        TextAlign.center, // Center aligned as per design spec
                  ),
                  const SizedBox(height: 12),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: _OrderMeta(
                          label: 'Status:',
                          value: order.displayStatus,
                          textStyle: _metaStyle,
                        ),
                      ),
                      const SizedBox(width: 24),
                      Expanded(
                        child: _OrderMeta(
                          label: 'Amount:',
                          value: _orderAmount,
                          textStyle: _metaStyle,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Icon(Icons.chevron_right, color: Colors.white38, size: 42),
          ],
        ),
      ),
    );
  }
}

class _OrderMeta extends StatelessWidget {
  const _OrderMeta({
    required this.label,
    required this.value,
    required this.textStyle,
  });

  final String label;
  final String value;
  final TextStyle textStyle;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: textStyle, textAlign: TextAlign.start),
        const SizedBox(height: 4),
        Text(value, style: textStyle, textAlign: TextAlign.start),
      ],
    );
  }
}

class _OrderEmptyState extends StatelessWidget {
  const _OrderEmptyState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            'Oops!',
            style: AyarTheme.title.copyWith(
              fontSize: 22,
              fontWeight: FontWeight.w600,
              color: Colors.white60,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 6),
          Text(
            'No Order History Found!',
            style: AyarTheme.title.copyWith(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: Colors.white54,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 28),
          Image.asset(
            'assets/images/no_address_found.png',
            width: 240,
            fit: BoxFit.contain,
          ),
        ],
      ),
    );
  }
}
