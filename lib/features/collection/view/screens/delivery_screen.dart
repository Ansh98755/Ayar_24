import 'package:ayar_app/features/collection/data/collection_static_data.dart';
import 'package:ayar_app/features/collection/view/screens/payment_screen.dart';
import 'package:ayar_app/features/collection/view/widgets/checkout_stepper.dart';
import 'package:ayar_app/features/collection/view/widgets/collection_section_scaffold.dart';
import 'package:ayar_app/theme/ayar_theme.dart';
import 'package:ayar_app/ui/ayar_material.dart';

class DeliveryScreen extends StatefulWidget {
  const DeliveryScreen({super.key});

  @override
  State<DeliveryScreen> createState() => _DeliveryScreenState();
}

class _DeliveryScreenState extends State<DeliveryScreen> {
  int _selected = 0;

  @override
  Widget build(BuildContext context) {
    return CollectionSectionScaffold(
      title: 'Delivery',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const CheckoutStepper(activeStep: 0),
          const SizedBox(height: 24),
          _CheckoutTile(
            title: 'Items',
            trailing: const Icon(Icons.arrow_forward_ios),
          ),
          const SizedBox(height: 16),
          Text(
            'How would like to have your items?',
            style: AyarTheme.hint.copyWith(color: Colors.white70),
          ),
          const SizedBox(height: 8),
          ...List.generate(kDeliveryOptions.length, (index) {
            final option = kDeliveryOptions[index];
            return _DeliveryOptionTile(
              option: option,
              isSelected: _selected == index,
              onTap: () => setState(() => _selected = index),
            );
          }),
          const Spacer(),
          _BottomTotalBar(
            label: 'Total item price',
            value: '120.445 KWD',
            buttonLabel: 'Proceed',
            onTap: () {
              Navigator.of(
                context,
              ).push(MaterialPageRoute(builder: (_) => const PaymentScreen()));
            },
          ),
        ],
      ),
    );
  }
}

class _CheckoutTile extends StatelessWidget {
  const _CheckoutTile({required this.title, this.trailing});

  final String title;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: AyarTheme.surface,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          Text(title, style: AyarTheme.body.copyWith(color: Colors.white)),
          const Spacer(),
          trailing ?? const SizedBox.shrink(),
        ],
      ),
    );
  }
}

class _DeliveryOptionTile extends StatelessWidget {
  const _DeliveryOptionTile({
    required this.option,
    required this.isSelected,
    required this.onTap,
  });

  final DeliveryOption option;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Ink(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AyarTheme.surface,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color:
                  isSelected ? AyarTheme.gold : Colors.white.withOpacity(0.1),
            ),
          ),
          child: Row(
            children: [
              Icon(
                isSelected
                    ? Icons.radio_button_checked
                    : Icons.radio_button_off,
                color: isSelected ? AyarTheme.gold : Colors.white54,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      option.title,
                      style: AyarTheme.title.copyWith(fontSize: 16),
                    ),
                    const SizedBox(height: 4),
                    Text(option.subtitle, style: AyarTheme.hint),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BottomTotalBar extends StatelessWidget {
  const _BottomTotalBar({
    required this.label,
    required this.value,
    required this.buttonLabel,
    required this.onTap,
  });

  final String label;
  final String value;
  final String buttonLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AyarTheme.surface,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: AyarTheme.hint),
                Text(value, style: AyarTheme.title.copyWith(fontSize: 20)),
              ],
            ),
          ),
          ElevatedButton(
            onPressed: onTap,
            style: ElevatedButton.styleFrom(
              backgroundColor: AyarTheme.gold,
              foregroundColor: AyarTheme.charcoal,
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
            ),
            child: Text(
              buttonLabel,
              style: AyarTheme.title.copyWith(fontSize: 16),
            ),
          ),
        ],
      ),
    );
  }
}
