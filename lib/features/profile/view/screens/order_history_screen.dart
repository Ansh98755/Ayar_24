import 'package:ayar_app/features/profile/data/profile_static_data.dart';
import 'package:ayar_app/features/profile/view/widgets/profile_section_scaffold.dart';
import 'package:ayar_app/theme/ayar_theme.dart';
import 'package:ayar_app/ui/ayar_material.dart';

class OrderHistoryScreen extends StatelessWidget {
  const OrderHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ProfileSectionScaffold(
      title: 'Order History',
      iconAssetPath: 'assets/icons/profile/order_history.png',
      child: kOrderHistory.isEmpty
          ? _OrderEmptyState()
          : ListView.builder(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.only(bottom: 32),
              itemCount: kOrderHistory.length + 2, // +1 for title, +1 for empty state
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
                if (index == kOrderHistory.length + 1) {
                  return const Padding(
                    padding: EdgeInsets.only(top: 24),
                    child: _OrderEmptyState(),
                  );
                }
                final entry = kOrderHistory[index - 1];
                return Padding(
                  padding: EdgeInsets.only(
                    bottom: index < kOrderHistory.length ? 16 : 0,
                  ),
                  child: _OrderCard(entry: entry, index: index - 1),
                );
              },
            ),
    );
  }
}

class _OrderCard extends StatelessWidget {
  const _OrderCard({required this.entry, required this.index});

  final OrderHistoryEntry entry;
  final int index;

  @override
  Widget build(BuildContext context) {
    return Container(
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
          _ProductPreview(index: index),
          const SizedBox(width: 16),
          // Order details
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  entry.productName,
                  style: AyarTheme.body.copyWith(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Order ID ${entry.orderId}',
                  style: AyarTheme.body.copyWith(
                    color: Colors.white54,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Type ${entry.fulfillmentType}',
                  style: AyarTheme.body.copyWith(
                    color: Colors.white54,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: entry.statusColor.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    entry.statusLabel,
                    style: AyarTheme.body.copyWith(
                      color: entry.statusColor,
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
    );
  }
}

class _ProductPreview extends StatelessWidget {
  const _ProductPreview({required this.index});

  final int index;

  @override
  Widget build(BuildContext context) {
    final gradients = [
      [const Color(0xFF5A4F3E), const Color(0xFF2A2520)],
      [const Color(0xFF444C4F), const Color(0xFF1E2224)],
      [const Color(0xFF5E4550), const Color(0xFF2A1E24)],
    ];
    final gradient = gradients[index % gradients.length];
    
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
