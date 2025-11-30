import 'package:ayar_app/theme/ayar_theme.dart';
import 'package:ayar_app/ui/ayar_material.dart';

class SegmentedPills extends StatelessWidget {
  const SegmentedPills({
    super.key,
    required this.values,
    required this.selected,
    required this.onChanged,
  });

  final List<String> values;
  final int selected;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      child: Row(
        children: List.generate(values.length, (index) {
          return Padding(
            padding: EdgeInsets.only(
              right: index == values.length - 1 ? 0 : AyarSpacing.xs,
            ),
            child: _SegmentedPill(
              label: values[index],
              selected: index == selected,
              onTap: () => onChanged(index),
            ),
          );
        }),
      ),
    );
  }
}

class _SegmentedPill extends StatefulWidget {
  const _SegmentedPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  State<_SegmentedPill> createState() => _SegmentedPillState();
}

class _SegmentedPillState extends State<_SegmentedPill> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) => setState(() => _pressed = false),
      onTapCancel: () => setState(() => _pressed = false),
      onTap: () {
        Feedback.forTap(context);
        widget.onTap();
      },
      child: AnimatedContainer(
        duration: AyarDurations.fast,
        constraints: const BoxConstraints(
          minHeight: 28,
          minWidth: 50,
        ),
        padding: const EdgeInsets.symmetric(
          horizontal: AyarSpacing.sm,
          vertical: AyarSpacing.xs * 0.8,
        ),
        alignment: AlignmentDirectional.center,
        decoration: BoxDecoration(
          color:
              widget.selected
                  ? AyarTheme.gold
                  : Colors.transparent,
          borderRadius: BorderRadius.circular(AyarRadii.md),
          border: Border.all(
            color:
                widget.selected
                    ? AyarTheme.gold.withOpacity(0.95)
                    : AyarTheme.outline.withOpacity(0.7),
            width: 1.1,
          ),
          boxShadow: [
            if (_pressed)
              BoxShadow(
                color: AyarTheme.gold.withOpacity(0.28),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
          ],
        ),
        child: Text(
          widget.label,
          style: AyarTheme.body.copyWith(
            fontWeight: widget.selected ? FontWeight.w700 : FontWeight.w500,
            color:
                widget.selected ? AyarTheme.charcoal : AyarTheme.textSecondary,
            letterSpacing: 0.4,
          ),
        ),
      ),
    );
  }
}
