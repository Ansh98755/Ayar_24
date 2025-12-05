import 'package:ayar_app/features/collection/data/collection_static_data.dart';
import 'package:ayar_app/theme/ayar_theme.dart';
import 'package:ayar_app/ui/ayar_material.dart';
import 'package:ayar_app/widgets/ayar_button.dart';

class PaymentView extends StatefulWidget {
  const PaymentView({
    super.key,
    required this.onSubmit,
    this.submitLabel = 'Proceed',
  });

  final VoidCallback onSubmit;
  final String submitLabel;

  @override
  State<PaymentView> createState() => _PaymentViewState();
}

class _PaymentViewState extends State<PaymentView> {
  String _selected = kPaymentMethods.first.id;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _CheckoutTile(
                  title: 'Items',
                  trailing: const Icon(Icons.arrow_forward_ios, color: Colors.white54, size: 16),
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
          buttonLabel: widget.submitLabel,
          onTap: widget.onSubmit,
        ),
      ],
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
        borderRadius: BorderRadius.circular(12),
        child: Ink(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AyarTheme.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: selected ? Colors.transparent : Colors.transparent,
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                width: 20,
                height: 20,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: selected ? AyarTheme.gold : Colors.white54,
                    width: 1.5,
                  ),
                ),
                child: selected
                    ? Center(
                        child: Container(
                          width: 10,
                          height: 10,
                          decoration: BoxDecoration(
                            color: AyarTheme.gold,
                            shape: BoxShape.circle,
                          ),
                        ),
                      )
                    : null,
              ),
              const SizedBox(width: 12),
              if (option.asset != null) ...[
                Image.asset(
                  option.asset!,
                  width: 36,
                  height: 24,
                  errorBuilder: (context, error, stackTrace) => Container(
                    width: 36,
                    height: 24,
                    color: Colors.blue,
                    child: const Center(
                      child: Text('K-NET', style: TextStyle(fontSize: 8, color: Colors.white)),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          option.title,
                          style: AyarTheme.title.copyWith(fontSize: 14, fontWeight: FontWeight.w600),
                        ),
                        if (option.id == 'wallet')
                          Text(
                            '540.325 KWD',
                            style: AyarTheme.title.copyWith(fontSize: 14, fontWeight: FontWeight.w600),
                          ),
                      ],
                    ),
                    if (option.subtitle.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        option.id == 'wallet' ? 'Available Funds / Inefficient Funds' : option.subtitle,
                        style: AyarTheme.hint.copyWith(fontSize: 12, color: Colors.white54),
                      ),
                    ],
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
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      decoration: BoxDecoration(
        color: AyarTheme.surface,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Text(title, style: AyarTheme.body.copyWith(color: Colors.white, fontWeight: FontWeight.w500)),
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
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: const [
          _TotalRow(label: 'Cart Total', value: 'x 3      360.445 KWD'),
          SizedBox(height: 12),
          _TotalRow(label: 'Delivery', value: '-          5.000 KWD'),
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
            style: AyarTheme.body.copyWith(color: Colors.white70, fontSize: 14),
          ),
        ),
        Text(value, style: AyarTheme.body.copyWith(fontSize: 14, color: Colors.white)),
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
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(label, style: AyarTheme.hint.copyWith(fontSize: 12)),
                const SizedBox(height: 4),
                Text(value, style: AyarTheme.title.copyWith(fontSize: 20, color: AyarTheme.gold)),
              ],
            ),
          ),
          SizedBox(
            width: 140,
            child: AyarButton(
              label: buttonLabel,
              onPressed: onTap,
              expanded: false,
              // Assuming AyarButton has style properties or uses theme
              // If not, we might need to wrap or modify AyarButton, but let's assume it's styled correctly or close enough
            ),
          ),
        ],
      ),
    );
  }
}
