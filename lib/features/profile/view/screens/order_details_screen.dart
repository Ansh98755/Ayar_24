import 'package:ayar_app/features/profile/controller/order_controller.dart';
import 'package:ayar_app/features/profile/data/order_models.dart';
import 'package:ayar_app/features/profile/view/widgets/profile_section_scaffold.dart';
import 'package:ayar_app/theme/ayar_theme.dart';
import 'package:ayar_app/widgets/api_error_dialog.dart';
import 'package:flutter/material.dart' hide Text;
import 'package:ayar_app/ui/ayar_material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class OrderDetailsScreen extends ConsumerStatefulWidget {
  const OrderDetailsScreen({
    super.key,
    required this.orderId,
  });

  final int orderId;

  @override
  ConsumerState<OrderDetailsScreen> createState() =>
      _OrderDetailsScreenState();
}

class _OrderDetailsScreenState extends ConsumerState<OrderDetailsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref
          .read(orderDetailsControllerProvider.notifier)
          .loadOrderDetails(widget.orderId);
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(orderDetailsControllerProvider);

    // Listen for errors
    ref.listen<OrderDetailsState>(
      orderDetailsControllerProvider,
      (previous, next) {
        if (next.error != null &&
            next.error != previous?.error &&
            mounted) {
          showApiErrorDialog(context, message: next.error!);
        }
      },
    );

    return ProfileSectionScaffold(
      title: 'Order Details',
      iconAssetPath: 'assets/icons/profile/order_history.png',
      child: state.loading
          ? const Center(
              child: CircularProgressIndicator(color: AyarTheme.gold),
            )
          : state.orderDetails == null
              ? Center(
                  child: Text(
                    'Order not found',
                    style: AyarTheme.body,
                  ),
                )
              : SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.only(bottom: 32),
                  child: _OrderDetailsCard(order: state.orderDetails!),
                ),
    );
  }
}

class _OrderDetailsCard extends StatelessWidget {
  const _OrderDetailsCard({required this.order});

  final OrderDetailsDto order;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AyarTheme.surface,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Order Number',
                style: AyarTheme.body.copyWith(color: Colors.white70),
              ),
              Text(
                '#${order.orderNumber}',
                style: AyarTheme.title.copyWith(
                  color: AyarTheme.gold,
                  fontSize: 16,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const _DashedDivider(),
          const SizedBox(height: 16),
          Text(
            'Order Status',
            style: AyarTheme.body.copyWith(color: Colors.white70),
          ),
          const SizedBox(height: 12),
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
                fontSize: 14,
              ),
            ),
          ),
          if (order.pickupStore != null && order.pickupStore!.isNotEmpty) ...[
            const SizedBox(height: 24),
            const _DashedDivider(),
            const SizedBox(height: 16),
            Text(
              'Selected Pickup Store',
              style: AyarTheme.body.copyWith(color: Colors.white70),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.location_on, color: AyarTheme.gold, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    order.pickupStore!,
                    style: AyarTheme.title.copyWith(
                      fontSize: 16,
                      color: AyarTheme.gold,
                    ),
                  ),
                ),
                if (order.delegateName != null &&
                    order.delegateName!.isNotEmpty) ...[
                  Column(
                    children: [
                      const Icon(
                        Icons.inventory_2_outlined,
                        color: Colors.white70,
                        size: 20,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        order.delegateName!,
                        style: AyarTheme.body.copyWith(
                          color: Colors.white70,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ],
          if (order.customerAddress != null &&
              order.customerAddress!.isNotEmpty) ...[
            const SizedBox(height: 24),
            const _DashedDivider(),
            const SizedBox(height: 16),
            Text(
              'Home Delivery',
              style: AyarTheme.body.copyWith(color: Colors.white70),
            ),
            const SizedBox(height: 8),
            if (order.customerName != null || order.customerPhone != null)
              Text(
                [
                  order.customerName,
                  order.customerPhone,
                ].whereType<String>().join(' | '),
                style: AyarTheme.body.copyWith(
                  color: Colors.white,
                  fontSize: 14,
                ),
              ),
            const SizedBox(height: 4),
            Text(
              order.customerAddress!,
              style: AyarTheme.body.copyWith(
                color: Colors.white70,
                fontSize: 14,
              ),
            ),
          ],
          const SizedBox(height: 24),
          const _DashedDivider(),
          const SizedBox(height: 16),
          ...order.items.map(
            (item) => Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: _OrderItemRow(item: item.toItemData()),
            ),
          ),
          if (order.deliveryFeeValue != null && order.deliveryFeeValue! > 0)
            _OrderItemRow(
              item: _OrderItemData(
                name: 'Delivery',
                weight: '-',
                quantity: 0,
                total: order.deliveryFeeValue!,
              ),
              muted: true,
            ),
          const SizedBox(height: 12),
          const _DashedDivider(),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Total Paid',
                style: AyarTheme.body.copyWith(color: Colors.white70),
              ),
              Text(
                order.orderTotal,
                style: AyarTheme.title.copyWith(fontSize: 16),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _OrderItemRow extends StatelessWidget {
  const _OrderItemRow({required this.item, this.muted = false});

  final _OrderItemData item;
  final bool muted;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                item.name,
                style: AyarTheme.body.copyWith(
                  color: muted ? Colors.white70 : Colors.white,
                  fontWeight: FontWeight.w500,
                ),
              ),
              if (!muted && item.weight != null && item.weight != '-') ...[
                const SizedBox(height: 4),
                Text(
                  item.weight!,
                  style: AyarTheme.hint.copyWith(
                    color: Colors.white54,
                    fontSize: 12,
                  ),
                ),
              ],
            ],
          ),
        ),
        if (!muted && item.quantity > 0)
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Text(
              'x ${item.quantity}',
              style: AyarTheme.body.copyWith(color: Colors.white),
            ),
          ),
        Text(
          item.totalFormatted,
          style: AyarTheme.body.copyWith(color: Colors.white),
        ),
      ],
    );
  }
}

class _OrderItemData {
  const _OrderItemData({
    required this.name,
    this.weight,
    required this.quantity,
    required this.total,
  });

  final String name;
  final String? weight;
  final int quantity;
  final double total;

  String get totalFormatted {
    return '${total.toStringAsFixed(3)} KWD';
  }
}

extension OrderItemDtoExtension on OrderItemDto {
  _OrderItemData toItemData() {
    return _OrderItemData(
      name: productName,
      weight: weight,
      quantity: quantity,
      total: subTotalValue,
    );
  }
}

class _DashedDivider extends StatelessWidget {
  const _DashedDivider();

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final dashWidth = 6.0;
        final dashCount = (constraints.maxWidth / (dashWidth * 2)).floor();
        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: List.generate(
            dashCount,
            (_) => Container(
              width: dashWidth,
              height: 1,
              color: Colors.white.withOpacity(0.2),
            ),
          ),
        );
      },
    );
  }
}
