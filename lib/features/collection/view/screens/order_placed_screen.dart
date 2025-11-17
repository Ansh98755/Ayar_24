import 'package:ayar_app/features/collection/view/widgets/checkout_stepper.dart';
import 'package:ayar_app/features/collection/view/widgets/collection_section_scaffold.dart';
import 'package:ayar_app/theme/ayar_theme.dart';
import 'package:ayar_app/ui/ayar_material.dart';

class OrderPlacedScreen extends StatelessWidget {
  const OrderPlacedScreen({super.key});

  static const _OrderSummary _mockOrder = _OrderSummary(
    number: '52035',
    statusIndex: 0,
    pickupStore: 'Salmiya Branch',
    delegateName: 'Joseph',
    customerName: 'Mufaddal Hakim',
    customerPhone: '+965 51237079',
    customerAddress: 'H. No. 29, Sawaber 6, Al Assimah',
    items: [
      _OrderItem(
        name: 'Pearl Bangles',
        weight: '24.44 Gm',
        quantity: 2,
        total: 240.890,
      ),
      _OrderItem(
        name: 'Pearl Bangles',
        weight: '24.44 Gm',
        quantity: 1,
        total: 120.445,
      ),
    ],
    deliveryFee: 5.0,
  );

  @override
  Widget build(BuildContext context) {
    return CollectionSectionScaffold(
      title: 'Order Placed',
      child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.only(bottom: 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const CheckoutStepper(activeStep: 2),
            const SizedBox(height: 32),
            Center(
              child: Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const LinearGradient(
                    colors: [Color(0xFF2E2C2A), Color(0xFF171615)],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                  border: Border.all(color: AyarTheme.gold, width: 4),
                  boxShadow: [
                    BoxShadow(
                      color: AyarTheme.gold.withOpacity(0.3),
                      blurRadius: 24,
                      offset: const Offset(0, 12),
                    ),
                  ],
                ),
                child: const Center(
                  child: Icon(Icons.check, color: AyarTheme.gold, size: 56),
                ),
              ),
            ),
            const SizedBox(height: 24),
            _OrderDetailsCard(order: _mockOrder),
          ],
        ),
      ),
    );
  }
}

class _OrderDetailsCard extends StatelessWidget {
  const _OrderDetailsCard({required this.order});

  final _OrderSummary order;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AyarTheme.surface,
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: Colors.white.withOpacity(0.05)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.25),
            blurRadius: 30,
            offset: const Offset(0, 20),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _LabelValueRow(label: 'Order Number', value: '#${order.number}'),
          const SizedBox(height: 16),
          const _DashedDivider(),
          const SizedBox(height: 16),
          Text('Order Status', style: AyarTheme.hint),
          const SizedBox(height: 12),
          _OrderStatusFlow(activeIndex: order.statusIndex),
          const SizedBox(height: 24),
          const _DashedDivider(),
          const SizedBox(height: 16),
          Text('Selected Pickup Store', style: AyarTheme.hint),
          const SizedBox(height: 6),
          Row(
            children: [
              const Icon(Icons.location_on, color: AyarTheme.gold, size: 18),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  order.pickupStore,
                  style: AyarTheme.body.copyWith(
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ),
              Text(
                order.delegateName,
                style: AyarTheme.body.copyWith(color: Colors.white70),
              ),
            ],
          ),
          const SizedBox(height: 24),
          const _DashedDivider(),
          const SizedBox(height: 16),
          Text('Home Delivery', style: AyarTheme.hint),
          const SizedBox(height: 8),
          Text(
            '${order.customerName}  |  ${order.customerPhone}',
            style: AyarTheme.body.copyWith(color: Colors.white),
          ),
          const SizedBox(height: 6),
          Text(
            order.customerAddress,
            style: AyarTheme.body.copyWith(color: Colors.white70),
          ),
          const SizedBox(height: 24),
          const _DashedDivider(),
          const SizedBox(height: 16),
          ...order.items.map(
            (item) => Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: _OrderItemRow(item: item),
            ),
          ),
          _OrderItemRow(
            item: _OrderItem(
              name: 'Delivery',
              weight: '-',
              quantity: 0,
              total: order.deliveryFee,
            ),
            muted: true,
          ),
          const SizedBox(height: 12),
          const _DashedDivider(),
          const SizedBox(height: 12),
          _LabelValueRow(
            label: 'Total Paid',
            value: '${order.grandTotal.toStringAsFixed(3)} KWD',
            emphasize: true,
          ),
        ],
      ),
    );
  }
}

class _OrderStatusFlow extends StatelessWidget {
  const _OrderStatusFlow({required this.activeIndex});

  final int activeIndex;

  static const List<String> _statuses = [
    'ORDER RECEIVED',
    'UNDER REVIEW',
    'READY AT STORE',
    'PICKED-UP/DELIVERED',
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: List.generate(_statuses.length, (index) {
            final isActive = index <= activeIndex;
            return Expanded(
              child: Row(
                children: [
                  _StatusDot(isActive: isActive),
                  if (index != _statuses.length - 1)
                    Expanded(
                      child: Container(
                        height: 2,
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        color:
                            index < activeIndex
                                ? AyarTheme.gold
                                : Colors.white.withOpacity(0.2),
                      ),
                    ),
                ],
              ),
            );
          }),
        ),
        const SizedBox(height: 10),
        Row(
          children: List.generate(_statuses.length, (index) {
            final isActive = index == activeIndex;
            return Expanded(
              child: Text(
                _statuses[index],
                textAlign: TextAlign.center,
                style: AyarTheme.body.copyWith(
                  fontSize: 12,
                  color: isActive ? AyarTheme.gold : Colors.white70,
                  fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            );
          }),
        ),
      ],
    );
  }
}

class _StatusDot extends StatelessWidget {
  const _StatusDot({required this.isActive});

  final bool isActive;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 30,
      height: 30,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: isActive ? AyarTheme.gold.withOpacity(0.15) : Colors.transparent,
        border: Border.all(
          color: isActive ? AyarTheme.gold : Colors.white.withOpacity(0.2),
        ),
      ),
      child: Icon(
        Icons.check,
        size: 16,
        color: isActive ? AyarTheme.gold : Colors.white38,
      ),
    );
  }
}

class _OrderItemRow extends StatelessWidget {
  const _OrderItemRow({required this.item, this.muted = false});

  final _OrderItem item;
  final bool muted;

  @override
  Widget build(BuildContext context) {
    final labelStyle = AyarTheme.body.copyWith(
      color: muted ? Colors.white60 : Colors.white,
      fontWeight: muted ? FontWeight.w500 : FontWeight.w600,
    );
    final valueStyle = AyarTheme.body.copyWith(
      color: muted ? Colors.white60 : AyarTheme.gold,
      fontWeight: FontWeight.w600,
    );
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(item.name, style: labelStyle),
              const SizedBox(height: 4),
              Text(
                '${item.weight}   x ${item.quantity == 0 ? '-' : item.quantity}',
                style: AyarTheme.hint.copyWith(color: Colors.white70),
              ),
            ],
          ),
        ),
        Text('${item.total.toStringAsFixed(3)} KWD', style: valueStyle),
      ],
    );
  }
}

class _LabelValueRow extends StatelessWidget {
  const _LabelValueRow({
    required this.label,
    required this.value,
    this.emphasize = false,
  });

  final String label;
  final String value;
  final bool emphasize;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          label,
          style: AyarTheme.hint.copyWith(
            color: Colors.white70,
            fontSize: emphasize ? 16 : 14,
          ),
        ),
        const Spacer(),
        Text(
          value,
          style: (emphasize ? AyarTheme.title : AyarTheme.body).copyWith(
            color: Colors.white,
            fontSize: emphasize ? 20 : 16,
          ),
        ),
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
              color: Colors.white.withOpacity(0.12),
            ),
          ),
        );
      },
    );
  }
}

class _OrderSummary {
  const _OrderSummary({
    required this.number,
    required this.statusIndex,
    required this.pickupStore,
    required this.delegateName,
    required this.customerName,
    required this.customerPhone,
    required this.customerAddress,
    required this.items,
    required this.deliveryFee,
  });

  final String number;
  final int statusIndex;
  final String pickupStore;
  final String delegateName;
  final String customerName;
  final String customerPhone;
  final String customerAddress;
  final List<_OrderItem> items;
  final double deliveryFee;

  double get itemsTotal =>
      items.fold<double>(0, (sum, item) => sum + item.total);

  double get grandTotal => itemsTotal + deliveryFee;
}

class _OrderItem {
  const _OrderItem({
    required this.name,
    required this.weight,
    required this.quantity,
    required this.total,
  });

  final String name;
  final String weight;
  final int quantity;
  final double total;
}
