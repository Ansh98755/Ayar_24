import 'package:ayar_app/theme/ayar_theme.dart';
import 'package:ayar_app/ui/ayar_material.dart';

class CheckoutStepper extends StatelessWidget {
  const CheckoutStepper({super.key, required this.activeStep});

  final int activeStep;

  static const List<String> _labels = ['Delivery', 'Payment', 'Order Placed'];

  @override
  Widget build(BuildContext context) {
    return Row(
      children: List.generate(_labels.length, (index) {
        final bool isActive = index <= activeStep;
        final bool isCurrent = index == activeStep;
        return Expanded(
          child: Column(
            children: [
              Row(
                children: [
                  _StepIcon(
                    isActive: isActive,
                    isCurrent: isCurrent,
                    index: index,
                  ),
                  if (index != _labels.length - 1)
                    Expanded(
                      child: Container(
                        height: 2,
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        color:
                            isActive
                                ? AyarTheme.gold
                                : Colors.white.withOpacity(0.2),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                _labels[index],
                style: AyarTheme.body.copyWith(
                  color: isCurrent ? AyarTheme.gold : Colors.white70,
                ),
              ),
            ],
          ),
        );
      }),
    );
  }
}

class _StepIcon extends StatelessWidget {
  const _StepIcon({
    required this.isActive,
    required this.isCurrent,
    required this.index,
  });

  final bool isActive;
  final bool isCurrent;
  final int index;

  @override
  Widget build(BuildContext context) {
    final iconData = [
      Icons.shopping_bag_outlined,
      Icons.credit_card,
      Icons.favorite,
    ];
    return Container(
      width: 38,
      height: 38,
      decoration: BoxDecoration(
        color: isCurrent ? AyarTheme.gold.withOpacity(0.1) : Colors.transparent,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isActive ? AyarTheme.gold : Colors.white.withOpacity(0.3),
        ),
      ),
      child: Icon(
        iconData[index],
        color: isActive ? AyarTheme.gold : Colors.white54,
      ),
    );
  }
}
