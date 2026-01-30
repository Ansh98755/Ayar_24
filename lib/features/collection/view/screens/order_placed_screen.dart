import 'package:ayar_app/features/collection/controller/cart_controller.dart';
import 'package:ayar_app/features/profile/controller/order_controller.dart';
import 'package:ayar_app/features/profile/data/order_models.dart';
import 'package:ayar_app/theme/ayar_theme.dart';
import 'package:ayar_app/ui/ayar_material.dart';
import 'package:ayar_app/widgets/api_error_dialog.dart';
import 'package:flutter/material.dart' hide Text;
import 'package:flutter_riverpod/flutter_riverpod.dart';

class OrderPlacedView extends ConsumerStatefulWidget {
  const OrderPlacedView({super.key, required this.orderId});

  final int orderId;

  @override
  ConsumerState<OrderPlacedView> createState() => _OrderPlacedViewState();
}

class _OrderPlacedViewState extends ConsumerState<OrderPlacedView> {
  @override
  void initState() {
    super.initState();
    // Load order details when view opens
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref
          .read(orderDetailsControllerProvider.notifier)
          .loadOrderDetails(widget.orderId);
      // Refresh cart in background to ensure cart icon shows latest values (empty after order placed)
      ref.read(cartControllerProvider.notifier).loadCart();
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(orderDetailsControllerProvider);

    // Listen for errors
    ref.listen<OrderDetailsState>(orderDetailsControllerProvider, (
      previous,
      next,
    ) {
      if (next.error != null && next.error != previous?.error && mounted) {
        showApiErrorDialog(context, message: next.error!);
      }
    });

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 32),
          // Success icon
          Center(
            child: Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: AyarTheme.gold.withOpacity(0.3),
                    blurRadius: 24,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: const Icon(
                Icons.check_circle,
                color: AyarTheme.gold,
                size: 72,
              ),
            ),
          ),
          const SizedBox(height: 24),
          // Success message
          Center(
            child: Text(
              'Order Placed Successfully!',
              style: AyarTheme.title.copyWith(
                fontSize: 24,
                color: AyarTheme.gold,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Center(
            child: Text(
              'Your order has been confirmed',
              style: AyarTheme.body.copyWith(
                color: Colors.white70,
                fontSize: 18,
              ),
            ),
          ),
          const SizedBox(height: 32),
          // Order details card
          if (state.loading)
            const Padding(
              padding: EdgeInsets.all(24.0),
              child: Center(
                child: CircularProgressIndicator(color: AyarTheme.gold),
              ),
            )
          else if (state.orderDetails != null)
            _OrderDetailsCard(order: state.orderDetails!)
          else if (state.error != null)
            Padding(
              padding: const EdgeInsets.all(24.0),
              child: Center(
                child: Column(
                  children: [
                    Text(
                      'Unable to load order details',
                      style: AyarTheme.body.copyWith(color: Colors.white70),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Order ID: ${widget.orderId}',
                      style: AyarTheme.title.copyWith(
                        color: AyarTheme.gold,
                        fontSize: 18,
                      ),
                    ),
                  ],
                ),
              ),
            )
          else
            Padding(
              padding: const EdgeInsets.all(24.0),
              child: Center(
                child: Text(
                  'Order ID: ${widget.orderId}',
                  style: AyarTheme.title.copyWith(
                    color: AyarTheme.gold,
                    fontSize: 18,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _OrderDetailsCard extends StatelessWidget {
  const _OrderDetailsCard({required this.order});

  final OrderDetailsDto order;

  String _formatOrderNumber(String orderNumber, int fallbackId) {
    if (orderNumber.trim().isEmpty) return '#$fallbackId';
    return orderNumber.startsWith('#') ? orderNumber : '#$orderNumber';
  }

  @override
  Widget build(BuildContext context) {
    final orderNumberLabel = _formatOrderNumber(
      order.displayOrderNumber,
      order.id,
    );
    final hasPickup =
        order.pickupInStore == true || order.displayPickupStore.isNotEmpty;
    final hasDelivery =
        order.displayCustomerAddress.isNotEmpty ||
        order.displayCustomerName.isNotEmpty ||
        order.displayCustomerPhone.isNotEmpty;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AyarTheme.surface,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Order Number
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Order Number',
                style: AyarTheme.body.copyWith(
                  color: Colors.white70,
                  fontSize: 24,
                ),
              ),
              Text(
                orderNumberLabel,
                style: AyarTheme.title.copyWith(
                  color: AyarTheme.gold,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const _DashedDivider(),
          const SizedBox(height: 12),
          // Order Status
          Text(
            'Order Status',
            style: AyarTheme.body.copyWith(color: Colors.white70, fontSize: 21),
          ),
          const SizedBox(height: 12),
          _OrderStatusFlow(currentStatus: order.orderStatus),
          // Pickup Store
          if (hasPickup) ...[
            const SizedBox(height: 16),
            const _DashedDivider(),
            const SizedBox(height: 12),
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
                    order.displayPickupStore,
                    style: AyarTheme.title.copyWith(
                      fontSize: 16,
                      color: AyarTheme.gold,
                    ),
                  ),
                ),
                if (order.delegateName != null &&
                    order.delegateName!.isNotEmpty) ...[
                  const SizedBox(width: 12),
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
          // Delivery Address
          if (hasDelivery) ...[
            const SizedBox(height: 16),
            const _DashedDivider(),
            const SizedBox(height: 12),
            Text(
              'Home Delivery',
              style: AyarTheme.body.copyWith(
                color: Colors.white70,
                fontSize: 24,
              ),
            ),
            const SizedBox(height: 8),
            if (order.displayCustomerName.isNotEmpty ||
                order.displayCustomerPhone.isNotEmpty)
              Text(
                [
                  order.displayCustomerName,
                  order.displayCustomerPhone,
                ].where((value) => value.isNotEmpty).join(' | '),
                style: AyarTheme.body.copyWith(
                  color: Colors.white,
                  fontSize: 21,
                ),
              ),
            if (order.displayCustomerAddress.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(
                order.displayCustomerAddress,
                style: AyarTheme.body.copyWith(
                  color: Colors.white70,
                  fontSize: 18,
                ),
              ),
            ],
          ],
          // Order Items Summary
          const SizedBox(height: 16),
          const _DashedDivider(),
          const SizedBox(height: 12),
          Text(
            'Items (${order.items.length})',
            style: AyarTheme.body.copyWith(color: Colors.white70, fontSize: 21),
          ),
          const SizedBox(height: 8),
          ...order.items
              .take(3)
              .map(
                (item) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: _OrderItemRow(item: item),
                ),
              ),
          if (order.items.length > 3)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                'and ${order.items.length - 3} more item(s)',
                style: AyarTheme.body.copyWith(
                  color: Colors.white54,
                  fontSize: 12,
                ),
              ),
            ),
          // Delivery Fee
          if (order.deliveryFeeValue != null &&
              order.deliveryFeeValue! > 0) ...[
            const SizedBox(height: 8),
            _OrderItemRow(
              item: _DeliveryFeeItem(deliveryFee: order.deliveryFeeValue!),
              muted: true,
            ),
          ],
          // Grand Total
          const SizedBox(height: 12),
          const _DashedDivider(),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Grand Total',
                style: AyarTheme.body.copyWith(
                  color: AyarTheme.gold,
                  fontSize: 24,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                order.orderTotal,
                style: AyarTheme.title.copyWith(
                  fontSize: 24,
                  color: AyarTheme.gold,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          // Payment Mode
          const SizedBox(height: 16),
          const _DashedDivider(),
          const SizedBox(height: 12),
          _LabelValueRow(
            label: 'Payment Mode',
            value: _valueOrDash(order.paymentMethod),
            labelStyle: AyarTheme.body.copyWith(
              color: Colors.white70,
              fontSize: 21,
            ),
            valueStyle: AyarTheme.body.copyWith(
              color: Colors.white,
              fontSize: 18,
            ),
          ),
          // Transaction ID
          const SizedBox(height: 12),
          _LabelValueRow(
            label: 'Transaction ID',
            value: order.id.toString(),
            labelStyle: AyarTheme.body.copyWith(
              color: Colors.white70,
              fontSize: 21,
            ),
            valueStyle: AyarTheme.body.copyWith(
              color: Colors.white,
              fontSize: 18,
            ),
          ),
          // Proof - only show for Bank Transfer
          if (_isBankTransfer(order.paymentMethod)) ...[
            const SizedBox(height: 12),
            _LabelValueRow(
              label: 'Proof',
              value: 'Click Here',
              labelStyle: AyarTheme.body.copyWith(
                color: Colors.white70,
                fontSize: 21,
              ),
              valueStyle: AyarTheme.body.copyWith(
                color: Colors.white,
                fontSize: 18,
                decoration: TextDecoration.underline,
                fontWeight: FontWeight.w600,
              ),
              onTap: () => _openProof(context),
            ),
          ],
          const SizedBox(height: 12),
          const _DashedDivider(),
        ],
      ),
    );
  }

  String _valueOrDash(String? value) {
    final trimmed = value?.trim();
    if (trimmed != null && trimmed.isNotEmpty) return trimmed;
    return '-';
  }

  bool _isBankTransfer(String? paymentMethod) {
    if (paymentMethod == null || paymentMethod.isEmpty) return false;
    return paymentMethod.toLowerCase().contains('banktransfer') ||
        paymentMethod.toLowerCase().contains('bank transfer');
  }

  void _openProof(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Payment proof link is not available in the response.'),
      ),
    );
  }
}

class _OrderStatusFlow extends StatelessWidget {
  const _OrderStatusFlow({required this.currentStatus});

  final String currentStatus;

  int _getStatusIndex() {
    final status = currentStatus.toLowerCase();
    if (status.contains('received') || status.contains('placed')) return 0;
    if (status.contains('under review') || status.contains('review')) return 1;
    if (status.contains('ready') && status.contains('store')) return 2;
    if (status.contains('picked') ||
        status.contains('delivered') ||
        status.contains('shipped')) {
      return 3;
    }
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    final currentIndex = _getStatusIndex();
    final steps = [
      'ORDER\nRECEIVED',
      'UNDER\nREVIEW',
      'READY\nAT STORE',
      'PICKED-UP/\nDELIVERED',
    ];

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        for (var i = 0; i < steps.length; i++) ...[
          Expanded(child: _StatusText(steps[i], isActive: i <= currentIndex)),
          if (i < steps.length - 1)
            Icon(
              Icons.arrow_forward_ios,
              size: 18,
              color: i < currentIndex ? AyarTheme.gold : Colors.white38,
            ),
        ],
      ],
    );
  }
}

class _StatusText extends StatelessWidget {
  const _StatusText(this.text, {required this.isActive});

  final String text;
  final bool isActive;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      textAlign: TextAlign.center,
      style: AyarTheme.body.copyWith(
        fontSize: 16,
        fontWeight: FontWeight.bold,
        color: isActive ? AyarTheme.gold : Colors.white38,
      ),
    );
  }
}

class _OrderItemRow extends StatelessWidget {
  const _OrderItemRow({required this.item, this.muted = false});

  final dynamic item;
  final bool muted;

  String _getItemName() {
    if (item is OrderItemDto) {
      return (item as OrderItemDto).productName;
    } else if (item is _DeliveryFeeItem) {
      return 'Delivery';
    }
    return 'Item';
  }

  String? _getItemWeight() {
    if (item is OrderItemDto) {
      return (item as OrderItemDto).displayWeight;
    }
    return null;
  }

  int _getQuantity() {
    if (item is OrderItemDto) {
      return (item as OrderItemDto).quantity;
    }
    return 0;
  }

  String _getTotal() {
    if (item is OrderItemDto) {
      return (item as OrderItemDto).subTotal;
    } else if (item is _DeliveryFeeItem) {
      return '${(item as _DeliveryFeeItem).deliveryFee.toStringAsFixed(3)} KWD';
    }
    return '0.000 KWD';
  }

  @override
  Widget build(BuildContext context) {
    final weight = _getItemWeight();
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _getItemName(),
                style: AyarTheme.body.copyWith(
                  color: muted ? Colors.white70 : Colors.white,
                  fontWeight: FontWeight.w500,
                  fontSize: 21,
                ),
              ),
              if (!muted && weight != null && weight.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(
                  weight,
                  style: AyarTheme.hint.copyWith(
                    color: Colors.white54,
                    fontSize: 21,
                  ),
                ),
              ],
            ],
          ),
        ),
        if (!muted && _getQuantity() > 0)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Text(
              'x ${_getQuantity()}',
              style: AyarTheme.body.copyWith(color: Colors.white, fontSize: 18),
            ),
          ),
        Text(
          _getTotal(),
          style: AyarTheme.body.copyWith(
            color: muted ? Colors.white70 : Colors.white,
            fontSize: 18,
          ),
        ),
      ],
    );
  }
}

class _DeliveryFeeItem {
  const _DeliveryFeeItem({required this.deliveryFee});

  final double deliveryFee;
}

class _LabelValueRow extends StatelessWidget {
  const _LabelValueRow({
    required this.label,
    required this.value,
    required this.labelStyle,
    required this.valueStyle,
    this.onTap,
  });

  final String label;
  final String value;
  final TextStyle labelStyle;
  final TextStyle valueStyle;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final valueText = Text(
      value,
      style: valueStyle,
      textAlign: TextAlign.right,
    );

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: labelStyle),
        if (onTap != null)
          InkWell(onTap: onTap, child: valueText)
        else
          valueText,
      ],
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
