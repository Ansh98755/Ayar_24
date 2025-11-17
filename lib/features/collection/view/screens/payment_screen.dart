import 'package:ayar_app/features/collection/data/collection_static_data.dart';
import 'package:ayar_app/features/collection/view/screens/order_placed_screen.dart';
import 'package:ayar_app/features/collection/view/widgets/checkout_stepper.dart';
import 'package:ayar_app/features/collection/view/widgets/collection_section_scaffold.dart';
import 'package:ayar_app/theme/ayar_theme.dart';
import 'package:ayar_app/ui/ayar_material.dart';

class PaymentScreen extends StatefulWidget {
  const PaymentScreen({super.key});

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  String _selected = kPaymentMethods.first.id;

  @override
  Widget build(BuildContext context) {
    return CollectionSectionScaffold(
      title: 'Payment',
      child: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const CheckoutStepper(activeStep: 1),
                  const SizedBox(height: 24),
                  _CheckoutTile(
                    title: 'Items',
                    trailing: const Icon(Icons.arrow_forward_ios),
                  ),
                  const SizedBox(height: 16),
                  ...List.generate(kPaymentMethods.length, (index) {
                    final option = kPaymentMethods[index];
                    return _PaymentOptionTile(
                      option: option,
                      selected: _selected == option.id,
                      onTap: () => setState(() => _selected = option.id),
                    );
                  }),
                  const SizedBox(height: 24),
                  _GrandTotalCard(),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
          _BottomTotalBar(
            label: 'Grand Total',
            value: '361.245 KWD',
            buttonLabel: 'Proceed',
            onTap: () {
              Navigator.of(context).pushReplacement(
                MaterialPageRoute(builder: (_) => const OrderPlacedScreen()),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _PaymentOptionTile extends StatelessWidget {
  const _PaymentOptionTile({
    required this.option,
    required this.selected,
    required this.onTap,
  });

  final PaymentMethodOption option;
  final bool selected;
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
              color: selected ? AyarTheme.gold : Colors.white.withOpacity(0.1),
            ),
          ),
          child: Row(
            children: [
              Icon(
                selected ? Icons.radio_button_checked : Icons.radio_button_off,
                color: selected ? AyarTheme.gold : Colors.white54,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        if (option.asset != null)
                          Padding(
                            padding: const EdgeInsets.only(right: 8.0),
                            child: Container(
                              width: 36,
                              height: 20,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: const Center(
                                child: Text(
                                  'Logo',
                                  style: TextStyle(
                                    color: Colors.black,
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        Text(
                          option.title,
                          style: AyarTheme.title.copyWith(fontSize: 16),
                        ),
                      ],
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

class _GrandTotalCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AyarTheme.surface,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        children: const [
          _TotalRow(label: 'Cart Total', value: 'x 3  360.445 KWD'),
          SizedBox(height: 8),
          _TotalRow(label: 'Delivery', value: '-   5.000 KWD'),
        ],
      ),
    );
  }
}

class _TotalRow extends StatelessWidget {
  const _TotalRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: AyarTheme.body.copyWith(color: Colors.white70),
          ),
        ),
        Text(value, style: AyarTheme.title.copyWith(fontSize: 16)),
      ],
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
