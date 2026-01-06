import 'package:ayar_app/theme/ayar_theme.dart';
import 'package:ayar_app/ui/ayar_material.dart';
import 'package:ayar_app/utils/currency_formatter.dart';

class OrderPlacedView extends StatelessWidget {
  const OrderPlacedView({super.key});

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
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.only(bottom: 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.white.withOpacity(0.1),
                    blurRadius: 24,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          _OrderDetailsCard(order: _mockOrder),
        ],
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
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Order Number', style: AyarTheme.body.copyWith(color: Colors.white70)),
              Text('#${order.number}', style: AyarTheme.title.copyWith(color: AyarTheme.gold, fontSize: 16)),
            ],
          ),
          const SizedBox(height: 16),
          const _DashedDivider(),
          const SizedBox(height: 16),
          Text('Order Status', style: AyarTheme.body.copyWith(color: Colors.white70)),
          const SizedBox(height: 12),
          _OrderStatusFlow(),
          const SizedBox(height: 24),
          const _DashedDivider(),
          const SizedBox(height: 16),
          Text('Selected Pickup Store', style: AyarTheme.body.copyWith(color: Colors.white70)),
          const SizedBox(height: 8),
          Row(
            children: [
              const Icon(Icons.location_on, color: AyarTheme.gold, size: 20),
              const SizedBox(width: 8),
              Text(
                order.pickupStore,
                style: AyarTheme.title.copyWith(fontSize: 16, color: AyarTheme.gold),
              ),
              const Spacer(),
              Column(
                children: [
                  const Icon(Icons.inventory_2_outlined, color: Colors.white70, size: 20),
                  const SizedBox(height: 4),
                  Text(
                    order.delegateName,
                    style: AyarTheme.body.copyWith(color: Colors.white70, fontSize: 12),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 24),
          const _DashedDivider(),
          const SizedBox(height: 16),
          Text('Home Delivery', style: AyarTheme.body.copyWith(color: Colors.white70)),
          const SizedBox(height: 8),
          Text(
            '${order.customerName} | ${order.customerPhone}',
            style: AyarTheme.body.copyWith(color: Colors.white, fontSize: 14),
          ),
          const SizedBox(height: 4),
          Text(
            order.customerAddress,
            style: AyarTheme.body.copyWith(color: Colors.white70, fontSize: 14),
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
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Total Paid', style: AyarTheme.body.copyWith(color: Colors.white70)),
              Text(
                formatCurrencyForLanguage(
                  context,
                  '${order.grandTotal.toStringAsFixed(3)} KWD',
                ),
                style: AyarTheme.title.copyWith(fontSize: 16),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _OrderStatusFlow extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        _StatusText('ORDER\nRECEIVED', isActive: true),
        const Icon(Icons.arrow_forward_ios, size: 12, color: AyarTheme.gold),
        _StatusText('UNDER\nREVIEW', isActive: false),
        const Icon(Icons.arrow_forward_ios, size: 12, color: Colors.white38),
        _StatusText('READY\nAT STORE', isActive: false),
        const Icon(Icons.arrow_forward_ios, size: 12, color: Colors.white38),
        _StatusText('PICKED-UP/\nDELIVERED', isActive: false),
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
        fontSize: 10,
        fontWeight: FontWeight.bold,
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
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              item.name,
              style: AyarTheme.body.copyWith(
                color: muted ? Colors.white70 : Colors.white,
                fontWeight: FontWeight.w500,
              ),
            ),
            if (!muted) ...[
              const SizedBox(height: 4),
              Text(
                '${item.weight}',
                style: AyarTheme.hint.copyWith(color: Colors.white54, fontSize: 12),
              ),
            ],
          ],
        ),
        if (!muted)
          Text('x ${item.quantity}', style: AyarTheme.body.copyWith(color: Colors.white)),
        Text(
          formatCurrencyForLanguage(
            context,
            '${item.total.toStringAsFixed(3)} KWD',
          ),
          style: AyarTheme.body.copyWith(color: Colors.white),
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
              color: Colors.white.withOpacity(0.2),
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
