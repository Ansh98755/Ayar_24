import 'package:ayar_app/features/profile/data/profile_static_data.dart';
import 'package:ayar_app/features/profile/view/widgets/profile_components.dart';
import 'package:ayar_app/features/profile/view/widgets/profile_section_scaffold.dart';
import 'package:ayar_app/theme/ayar_theme.dart';
import 'package:ayar_app/ui/ayar_material.dart';

class OrderHistoryScreen extends StatelessWidget {
  const OrderHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ProfileSectionScaffold(
      title: 'Order History',
      icon: Icons.receipt_long_outlined,
      child: ListView.separated(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.only(bottom: 32),
        itemBuilder: (context, index) {
          if (index == kOrderHistory.length) {
            return const Padding(
              padding: EdgeInsets.only(top: 12),
              child: ProfileEmptyState(title: 'Oops! No Order History Found!'),
            );
          }
          final entry = kOrderHistory[index];
          return ProfileSectionCard(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _ProductPreview(index: index),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        entry.productName,
                        style: AyarTheme.title.copyWith(fontSize: 16),
                      ),
                      const SizedBox(height: 6),
                      Text('Order ID ${entry.orderId}', style: AyarTheme.hint),
                      const SizedBox(height: 6),
                      Text(
                        'Type ${entry.fulfillmentType}',
                        style: AyarTheme.hint,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        entry.statusLabel,
                        style: AyarTheme.body.copyWith(
                          color: entry.statusColor,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right, color: Colors.white30),
              ],
            ),
          );
        },
        separatorBuilder: (_, __) => const SizedBox(height: 18),
        itemCount: kOrderHistory.length + 1,
      ),
    );
  }
}

class _ProductPreview extends StatelessWidget {
  const _ProductPreview({required this.index});

  final int index;

  @override
  Widget build(BuildContext context) {
    final colors = [
      const Color(0xFF5A4F3E),
      const Color(0xFF444C4F),
      const Color(0xFF5E4550),
    ];
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: Container(
        width: 64,
        height: 64,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              colors[index % colors.length],
              Colors.black.withOpacity(0.6),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: const Icon(Icons.auto_awesome, color: Colors.white70),
      ),
    );
  }
}
