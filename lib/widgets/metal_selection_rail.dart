import 'package:ayar_app/theme/ayar_theme.dart';
import 'package:ayar_app/widgets/price_trend.dart';
import 'package:ayar_app/ui/ayar_material.dart';

class MetalRailItem {
  const MetalRailItem({
    required this.id,
    required this.label,
    required this.trend,
    this.onTap,
  });

  final String id;
  final String label;
  final PriceTrend trend;
  final VoidCallback? onTap;
}

class MetalSelectionRail extends StatefulWidget {
  const MetalSelectionRail({
    super.key,
    required this.items,
    required this.selectedId,
    this.onChanged,
  });

  final List<MetalRailItem> items;
  final String selectedId;
  final ValueChanged<String>? onChanged;

  @override
  State<MetalSelectionRail> createState() => _MetalSelectionRailState();
}

class _MetalSelectionRailState extends State<MetalSelectionRail> {
  String? _pressedId;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (int index = 0; index < widget.items.length; index++) ...[
          _MetalChip(
            item: widget.items[index],
            selected: widget.items[index].id == widget.selectedId,
            pressed: widget.items[index].id == _pressedId,
            onTap: (id) {
              widget.onChanged?.call(id);
              widget.items[index].onTap?.call();
            },
            onPressedChanged: (pressed) {
              setState(
                () => _pressedId = pressed ? widget.items[index].id : null,
              );
            },
          ),
          if (index != widget.items.length - 1)
            const SizedBox(height: AyarSpacing.md),
        ],
      ],
    );
  }
}

class _MetalChip extends StatefulWidget {
  const _MetalChip({
    required this.item,
    required this.selected,
    required this.pressed,
    required this.onTap,
    required this.onPressedChanged,
  });

  final MetalRailItem item;
  final bool selected;
  final bool pressed;
  final ValueChanged<String> onTap;
  final ValueChanged<bool> onPressedChanged;

  @override
  State<_MetalChip> createState() => _MetalChipState();
}

class _MetalChipState extends State<_MetalChip> {
  void _handleTap() {
    Feedback.forTap(context);
    widget.onTap(widget.item.id);
  }

  @override
  Widget build(BuildContext context) {
    final bool isPositive = widget.item.trend.isPositive;
    final Color textColor = isPositive ? AyarTheme.success : AyarTheme.danger;
    final Color borderColor =
        widget.selected ? AyarTheme.gold : AyarTheme.outline.withOpacity(0.5);

    return GestureDetector(
      onTapDown: (_) => widget.onPressedChanged(true),
      onTapCancel: () => widget.onPressedChanged(false),
      onTapUp: (_) => widget.onPressedChanged(false),
      onTap: _handleTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: AyarDurations.fast,
        height: AyarSizes.metalChipHeight,
        width: AyarSizes.metalRailWidth,
        padding: const EdgeInsetsDirectional.symmetric(
          horizontal: AyarSpacing.md,
        ),
        decoration: BoxDecoration(
          color:
              widget.selected
                  ? AyarTheme.gold.withOpacity(0.12)
                  : AyarTheme.surface,
          borderRadius: BorderRadius.circular(AyarRadii.md),
          border: Border.all(color: borderColor, width: 1.2),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(widget.pressed ? 0.05 : 0.15),
              blurRadius: widget.pressed ? 8 : 14,
              offset: Offset(0, widget.pressed ? 2 : 6),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              widget.item.label,
              style: AyarTheme.title.copyWith(fontSize: 16, color: textColor),
            ),
            Icon(widget.item.trend.icon, color: textColor),
          ],
        ),
      ),
    );
  }
}
