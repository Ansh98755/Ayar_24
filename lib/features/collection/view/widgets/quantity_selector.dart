import 'package:ayar_app/theme/ayar_theme.dart';
import 'package:ayar_app/ui/ayar_material.dart';

class QuantitySelector extends StatelessWidget {
  const QuantitySelector({
    super.key,
    required this.value,
    this.onIncrement,
    this.onDecrement,
    this.compact = false,
  });

  final int value;
  final VoidCallback? onIncrement;
  final VoidCallback? onDecrement;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final double size = compact ? 32 : 42;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6),
      decoration: BoxDecoration(
        color: AyarTheme.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withOpacity(0.1)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _CircleButton(icon: Icons.remove, size: size, onTap: onDecrement),
          SizedBox(
            width: size,
            child: Center(
              child: Text(
                value.toString().padLeft(2, ' '),
                style: AyarTheme.title.copyWith(fontSize: 16),
              ),
            ),
          ),
          _CircleButton(icon: Icons.add, size: size, onTap: onIncrement),
        ],
      ),
    );
  }
}

class _CircleButton extends StatelessWidget {
  const _CircleButton({required this.icon, required this.size, this.onTap});

  final IconData icon;
  final double size;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      customBorder: const CircleBorder(),
      child: SizedBox(
        height: size,
        width: size,
        child: Icon(icon, color: Colors.white, size: compactSize),
      ),
    );
  }

  double get compactSize => size * 0.45;
}
