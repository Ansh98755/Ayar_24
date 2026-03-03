import 'package:ayar_app/theme/ayar_theme.dart';
import 'package:ayar_app/ui/ayar_material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class StatsRow extends StatelessWidget {
  const StatsRow({
    super.key,
    required this.items,
    this.highlight = false,
    this.compact = false,
  });

  final List<StatsItem> items;
  final bool highlight;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final EdgeInsets padding =
        compact
            ? const EdgeInsets.symmetric(
              horizontal: AyarSpacing.md,
              vertical: AyarSpacing.sm,
            )
            : const EdgeInsets.symmetric(
              horizontal: AyarSpacing.lg,
              vertical: AyarSpacing.md,
            );

    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color:
            highlight
                ? AyarTheme.surface.withOpacity(0.98)
                : AyarTheme.surface.withOpacity(0.9),
        borderRadius: BorderRadius.circular(AyarRadii.lg),
        border: Border.all(
          color:
              highlight
                  ? AyarTheme.gold.withOpacity(0.55)
                  : Colors.white.withOpacity(0.05),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(highlight ? 0.28 : 0.18),
            blurRadius: highlight ? 22 : 16,
            offset: Offset(0, highlight ? 12 : 9),
          ),
        ],
      ),
      child: Row(
        children: [
          for (int index = 0; index < items.length; index++) ...[
            Expanded(child: _StatCell(item: items[index], compact: compact)),
            if (index != items.length - 1)
              Container(
                width: 1,
                margin: const EdgeInsets.symmetric(vertical: AyarSpacing.xs),
                color: Colors.white.withOpacity(0.08),
              ),
          ],
        ],
      ),
    );
  }
}

class _StatCell extends StatelessWidget {
  const _StatCell({required this.item, required this.compact});

  final StatsItem item;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          item.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          softWrap: false,
          style: AyarTheme.hint.copyWith(
            fontSize: compact ? 16.sp : 18.sp, // Increased from 12/13 to 16/18.sp for better visibility
            color: AyarTheme.textSecondary,
            fontWeight: FontWeight.w700,
          ),
        ),
        SizedBox(height: compact ? AyarSpacing.xxs : AyarSpacing.xs * 0.5),
        Text(
          item.value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          softWrap: false,
          style: AyarTheme.title.copyWith(
            fontSize: compact ? 20.sp : 22.sp, // Increased from 17/18 to 20/22.sp for better visibility
            height: 1.2,
            letterSpacing: 0.3,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

class StatsItem {
  const StatsItem({required this.title, required this.value});
  final String title;
  final String value;
}
