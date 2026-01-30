import 'package:ayar_app/features/profile/controller/order_controller.dart';
import 'package:ayar_app/features/profile/data/order_models.dart';
import 'package:ayar_app/features/profile/view/widgets/profile_section_scaffold.dart';
import 'package:ayar_app/theme/ayar_theme.dart';
import 'package:ayar_app/widgets/api_error_dialog.dart';
import 'package:flutter/material.dart' hide Text;
import 'package:ayar_app/ui/ayar_material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

const _dividerAssetPath = 'assets/devider_below_order number.png';
const _forwardArrowAssetPath = 'assets/icons/yellowish_forward_arrow.png';
const _pickupDelegateIconPath = 'assets/icons/pickup_delegate_icon.png';

TextStyle _orderDetailsTextStyle({
  required double fontSize,
  required FontWeight fontWeight,
  required Color color,
  double? height,
  double letterSpacing = 0,
}) {
  return TextStyle(
    fontFamily: AyarTheme.primaryFontFamily,
    fontSize: fontSize,
    fontWeight: fontWeight,
    height: height,
    letterSpacing: letterSpacing,
    color: color,
  );
}

String _formatOrderNumber(String orderNumber, int fallbackId) {
  if (orderNumber.trim().isEmpty) return '#$fallbackId';
  return orderNumber.startsWith('#') ? orderNumber : '#$orderNumber';
}

const _weightLabelRemovalPatterns = [
  r'\b[Ww][Ee][Ii][Gg][Hh][Tt]\b',
  r'\b[Ss][Ii][Zz][Ee]\b',
  r'\b[Aa][Nn][Dd]\b',
];

String? _cleanWeightLabel(String? value) {
  if (value == null) return null;
  final trimmed = value.trim();
  if (trimmed.isEmpty) return null;

  var cleaned = trimmed;
  for (final pattern in _weightLabelRemovalPatterns) {
    cleaned = cleaned.replaceAll(RegExp(pattern), '');
  }
  cleaned = cleaned.replaceAll(RegExp(r'[:\-–—]+'), ' ');
  cleaned = cleaned.replaceAll(RegExp(r'\s{2,}'), ' ');
  cleaned = cleaned.trim();
  return cleaned.isEmpty ? trimmed : cleaned;
}

String _valueOrDash(String? value) {
  final trimmed = value?.trim();
  if (trimmed?.isNotEmpty == true) return trimmed!;
  return '-';
}

class OrderDetailsScreen extends ConsumerStatefulWidget {
  const OrderDetailsScreen({super.key, required this.orderId});

  final int orderId;

  @override
  ConsumerState<OrderDetailsScreen> createState() => _OrderDetailsScreenState();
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
    ref.listen<OrderDetailsState>(orderDetailsControllerProvider, (
      previous,
      next,
    ) {
      if (next.error != null && next.error != previous?.error && mounted) {
        showApiErrorDialog(context, message: next.error!);
      }
    });

    return ProfileSectionScaffold(
      title:
          state.orderDetails == null
              ? 'Order Details'
              : 'Order #${state.orderDetails!.displayOrderNumber}',
      iconAssetPath: 'assets/icons/profile/order_history.png',
      child:
          state.loading
              ? const Center(
                child: CircularProgressIndicator(color: AyarTheme.gold),
              )
              : state.orderDetails == null
              ? Center(child: Text('Order not found', style: AyarTheme.body))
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

  void _openProof(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Payment proof link is not available in the response.'),
      ),
    );
  }

  bool _isBankTransfer(String? paymentMethod) {
    if (paymentMethod == null || paymentMethod.isEmpty) return false;
    return paymentMethod.toLowerCase().contains('banktransfer') ||
        paymentMethod.toLowerCase().contains('bank transfer');
  }

  String get _orderNumberLabel {
    return _formatOrderNumber(order.displayOrderNumber, order.id);
  }

  int _statusIndex() {
    final status =
        (order.orderStatus.trim().isNotEmpty
                ? order.orderStatus
                : order.displayStatus)
            .toLowerCase();
    if (status.contains('received')) return 0;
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
    final hasPickup =
        order.pickupInStore == true || order.displayPickupStore.isNotEmpty;
    final hasDelivery =
        order.displayCustomerAddress.isNotEmpty ||
        order.displayCustomerName.isNotEmpty ||
        order.displayCustomerPhone.isNotEmpty;
    final labelStyle = _orderDetailsTextStyle(
      fontSize: 20,
      fontWeight: FontWeight.w400,
      color: Colors.white70,
      height: 1,
    );
    final orderNumberValueStyle = _orderDetailsTextStyle(
      fontSize: 22,
      fontWeight: FontWeight.w400,
      color: AyarTheme.gold,
      height: 1,
    );
    final statusActiveStyle = _orderDetailsTextStyle(
      fontSize: 18,
      fontWeight: FontWeight.w700,
      color: AyarTheme.gold,
      height: 22 / 18,
    );
    final statusInactiveStyle = _orderDetailsTextStyle(
      fontSize: 18,
      fontWeight: FontWeight.w400,
      color: Colors.white70,
      height: 22 / 18,
    );
    final pickupStoreStyle = _orderDetailsTextStyle(
      fontSize: 24,
      fontWeight: FontWeight.w700,
      color: AyarTheme.gold,
      height: 28 / 24,
    );
    final delegateStyle = _orderDetailsTextStyle(
      fontSize: 20,
      fontWeight: FontWeight.w400,
      color: Colors.white70,
      height: 1,
    );
    final deliveryBodyStyle = _orderDetailsTextStyle(
      fontSize: 20,
      fontWeight: FontWeight.w400,
      color: Colors.white,
      height: 1,
      letterSpacing: 0.8,
    );
    final itemNameStyle = _orderDetailsTextStyle(
      fontSize: 20,
      fontWeight: FontWeight.w400,
      color: Colors.white,
      height: 1,
    );
    final itemWeightStyle = _orderDetailsTextStyle(
      fontSize: 18,
      fontWeight: FontWeight.w400,
      color: Colors.white70,
      height: 20 / 18,
    );
    final itemQuantityStyle = _orderDetailsTextStyle(
      fontSize: 20,
      fontWeight: FontWeight.w400,
      color: Colors.white,
      height: 1,
    );
    final itemPriceStyle = _orderDetailsTextStyle(
      fontSize: 20,
      fontWeight: FontWeight.w400,
      color: Colors.white,
      height: 1,
    );
    final itemPriceMutedStyle = _orderDetailsTextStyle(
      fontSize: 20,
      fontWeight: FontWeight.w400,
      color: Colors.white70,
      height: 1,
    );
    final totalValueStyle = _orderDetailsTextStyle(
      fontSize: 20,
      fontWeight: FontWeight.w400,
      color: Colors.white,
      height: 1,
    );
    final items = <_OrderItemData>[
      ...order.items.map((item) => item.toItemData()),
    ];
    if (order.deliveryFeeValue != null && order.deliveryFeeValue! > 0) {
      items.add(
        _OrderItemData(
          name: 'Delivery',
          weight: '-',
          quantity: 0,
          total: order.deliveryFeeValue!,
          muted: true,
        ),
      );
    }
    final content = <Widget>[
      Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text('Order Number', style: labelStyle),
          Text(
            _orderNumberLabel,
            style: orderNumberValueStyle,
            textAlign: TextAlign.right,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
      const SizedBox(height: 12),
      const _PatternDivider(),
      const SizedBox(height: 16),
      Text('Order Status', style: labelStyle),
      const SizedBox(height: 8),
      _StatusStepper(
        currentIndex: _statusIndex(),
        activeTextStyle: statusActiveStyle,
        inactiveTextStyle: statusInactiveStyle,
      ),
    ];

    if (hasPickup) {
      content.addAll([
        const SizedBox(height: 24),
        const _PatternDivider(),
        const SizedBox(height: 16),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Selected Pickup Store', style: labelStyle),
            Image.asset(
              _pickupDelegateIconPath,
              width: 24,
              height: 24,
              fit: BoxFit.contain,
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            const Icon(Icons.location_on, color: AyarTheme.gold, size: 20),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                order.displayPickupStore,
                style: pickupStoreStyle,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: 16),
            Text(
              order.displayDelegateName.isNotEmpty
                  ? order.displayDelegateName
                  : '-',
              style: delegateStyle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ]);
    }

    if (hasDelivery) {
      content.addAll([
        const SizedBox(height: 24),
        const _PatternDivider(),
        const SizedBox(height: 16),
        Text('Home Delivery', style: labelStyle),
        const SizedBox(height: 12),
        if (order.displayCustomerName.isNotEmpty ||
            order.displayCustomerPhone.isNotEmpty)
          Text(
            [
              order.displayCustomerName,
              order.displayCustomerPhone,
            ].where((value) => value.isNotEmpty).join(' | '),
            style: deliveryBodyStyle,
          ),
        if (order.displayCustomerAddress.isNotEmpty) ...[
          const SizedBox(height: 6),
          Text(order.displayCustomerAddress, style: deliveryBodyStyle),
        ],
      ]);
    }

    final detailValueStyle = _orderDetailsTextStyle(
      fontSize: 20,
      fontWeight: FontWeight.w400,
      color: Colors.white,
      height: 1,
    );
    final proofValueStyle = detailValueStyle.copyWith(
      color: Colors.white,
      decoration: TextDecoration.underline,
      fontWeight: FontWeight.w600,
    );

    final grandTotalLabelStyle = labelStyle.copyWith(color: AyarTheme.gold);

    content.addAll([
      const SizedBox(height: 24),
      const _PatternDivider(),
      const SizedBox(height: 16),
      for (var i = 0; i < items.length; i++) ...[
        _OrderItemRow(
          item: items[i],
          muted: items[i].muted,
          nameStyle: itemNameStyle,
          weightStyle: itemWeightStyle,
          quantityStyle: itemQuantityStyle,
          priceStyle: itemPriceStyle,
          priceMutedStyle: itemPriceMutedStyle,
        ),
        if (i != items.length - 1) ...[
          const SizedBox(height: 8),
          const Divider(height: 1, thickness: 1, color: Color(0xFF555555)),
          const SizedBox(height: 8),
        ],
      ],
      const SizedBox(height: 24),
      const _PatternDivider(),
      const SizedBox(height: 16),
      _LabelValueRow(
        label: 'Grand Total',
        value: order.orderTotal,
        labelStyle: grandTotalLabelStyle,
        valueStyle: totalValueStyle.copyWith(
          fontWeight: FontWeight.w600,
          color: AyarTheme.gold,
        ),
      ),
      const SizedBox(height: 16),
      const _PatternDivider(),
      const SizedBox(height: 16),
      _LabelValueRow(
        label: 'Payment Mode',
        value: _valueOrDash(order.paymentMethod),
        labelStyle: labelStyle,
        valueStyle: detailValueStyle,
      ),
      const SizedBox(height: 12),
      _LabelValueRow(
        label: 'Transaction ID',
        value: order.id.toString(),
        labelStyle: labelStyle,
        valueStyle: detailValueStyle,
      ),
      if (_isBankTransfer(order.paymentMethod)) ...[
        const SizedBox(height: 12),
        _LabelValueRow(
          label: 'Proof',
          value: 'Click Here',
          labelStyle: labelStyle,
          valueStyle: proofValueStyle,
          onTap: () => _openProof(context),
        ),
      ],
      const SizedBox(height: 12),
      const _PatternDivider(),
      const SizedBox(height: 12),
    ]);

    return Stack(
      alignment: Alignment.topCenter,
      children: [
        Container(
          margin: const EdgeInsets.only(top: 44),
          padding: const EdgeInsets.fromLTRB(20, 56, 20, 20),
          decoration: BoxDecoration(
            color: const Color(0xFF3D3D3D),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: content,
          ),
        ),
        Container(
          width: 92,
          height: 92,
          decoration: BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
            border: Border.all(color: AyarTheme.gold, width: 2),
          ),
          child: const Icon(
            Icons.receipt_long,
            color: AyarTheme.gold,
            size: 40,
          ),
        ),
      ],
    );
  }
}

class _StatusStepper extends StatelessWidget {
  const _StatusStepper({
    required this.currentIndex,
    required this.activeTextStyle,
    required this.inactiveTextStyle,
  });

  final int currentIndex;
  final TextStyle activeTextStyle;
  final TextStyle inactiveTextStyle;

  static const _steps = [
    'ORDER RECEIVED',
    'UNDER REVIEW',
    'READY AT STORE',
    'PICKED UP/DELIVERED',
  ];

  @override
  Widget build(BuildContext context) {
    final children = <Widget>[];
    for (var i = 0; i < _steps.length; i++) {
      final isActive = i <= currentIndex;
      children.add(
        Expanded(
          child: Column(
            children: [
              Text(
                _steps[i],
                textAlign: TextAlign.start,
                style: isActive ? activeTextStyle : inactiveTextStyle,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      );
      if (i != _steps.length - 1) {
        final arrowActive = i <= currentIndex;
        children.add(
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Image.asset(
              _forwardArrowAssetPath,
              width: 8,
              height: 24,
              color: arrowActive ? AyarTheme.gold : Colors.white54,
              fit: BoxFit.contain,
            ),
          ),
        );
      }
    }
    return Row(children: children);
  }
}

class _OrderItemRow extends StatelessWidget {
  const _OrderItemRow({
    required this.item,
    this.muted = false,
    required this.nameStyle,
    required this.weightStyle,
    required this.quantityStyle,
    required this.priceStyle,
    required this.priceMutedStyle,
  });

  final _OrderItemData item;
  final bool muted;
  final TextStyle nameStyle;
  final TextStyle weightStyle;
  final TextStyle quantityStyle;
  final TextStyle priceStyle;
  final TextStyle priceMutedStyle;

  @override
  Widget build(BuildContext context) {
    final priceTextStyle = muted ? priceMutedStyle : priceStyle;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(item.name, style: muted ? priceMutedStyle : nameStyle),
              if (!muted && item.weight != null && item.weight != '-') ...[
                const SizedBox(height: 2),
                Text(item.weight!, style: weightStyle),
              ],
            ],
          ),
        ),
        if (!muted && item.quantity > 0)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Text('x ${item.quantity}', style: quantityStyle),
          ),
        SizedBox(
          width: 120,
          child: Text(
            item.totalFormatted,
            style: priceTextStyle,
            textAlign: TextAlign.right,
          ),
        ),
      ],
    );
  }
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

class _OrderItemData {
  const _OrderItemData({
    required this.name,
    this.weight,
    required this.quantity,
    required this.total,
    this.muted = false,
  });

  final String name;
  final String? weight;
  final int quantity;
  final double total;
  final bool muted;

  String get totalFormatted {
    return '${total.toStringAsFixed(3)} KWD';
  }
}

extension OrderItemDtoExtension on OrderItemDto {
  _OrderItemData toItemData() {
    return _OrderItemData(
      name: productName,
      weight: _cleanWeightLabel(displayWeight),
      quantity: quantity,
      total: subTotalValue,
    );
  }
}

class _PatternDivider extends StatelessWidget {
  const _PatternDivider();

  @override
  Widget build(BuildContext context) {
    return Image.asset(_dividerAssetPath, width: double.infinity, height: 2);
  }
}
