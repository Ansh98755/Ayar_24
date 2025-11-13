import 'package:ayar_app/theme/ayar_theme.dart';
import 'package:flutter/material.dart';

class StatsRow extends StatelessWidget {
  const StatsRow({super.key, required this.items});

  final List<StatsItem> items;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AyarSpacing.lg,
        vertical: AyarSpacing.md,
      ),
      decoration: BoxDecoration(
        color: AyarTheme.surface,
        borderRadius: BorderRadius.circular(AyarRadii.lg),
        border: Border.all(color: AyarTheme.outline.withOpacity(0.25)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 18,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: IntrinsicHeight(
        child: Row(
          children: [
            for (int index = 0; index < items.length; index++) ...[
              Expanded(child: _StatCell(item: items[index])),
              if (index != items.length - 1)
                VerticalDivider(
                  width: AyarSpacing.xl,
                  thickness: 1,
                  color: AyarTheme.outline.withOpacity(0.2),
                ),
            ],
          ],
        ),
      ),
    );
  }
}

class _StatCell extends StatelessWidget {
  const _StatCell({required this.item});

  final StatsItem item;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          item.title,
          style: AyarTheme.hint.copyWith(
            fontSize: 13,
            color: AyarTheme.textSecondary.withOpacity(0.9),
          ),
        ),
        const SizedBox(height: AyarSpacing.xs),
        Text(
          item.value,
          style: AyarTheme.title.copyWith(fontSize: 18, letterSpacing: 0.4),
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
