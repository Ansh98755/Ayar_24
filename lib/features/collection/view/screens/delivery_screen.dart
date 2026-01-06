import 'package:ayar_app/features/collection/controller/cart_controller.dart';
import 'package:ayar_app/features/collection/model/checkout_models.dart';
import 'package:ayar_app/features/collection/repository/checkout_repository.dart';
import 'package:ayar_app/theme/ayar_theme.dart';
import 'package:ayar_app/ui/ayar_material.dart';
import 'package:ayar_app/utils/currency_formatter.dart';
import 'package:ayar_app/widgets/ayar_button.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class DeliveryView extends ConsumerStatefulWidget {
  const DeliveryView({super.key, required this.onNext});

  final void Function(int selectedIndex) onNext;

  @override
  ConsumerState<DeliveryView> createState() => _DeliveryViewState();
}

class _DeliveryViewState extends ConsumerState<DeliveryView> {
  int _selected = 0;
  CheckoutShippingMethodDto? _shippingMethods;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadShippingMethods();
  }

  Future<void> _loadShippingMethods() async {
    try {
      final checkoutRepo = ref.read(checkoutRepositoryProvider);
      final methods = await checkoutRepo.getShippingMethods();
      if (mounted) {
        setState(() {
          _shippingMethods = methods;
          _loading = false;
          // Select first selected method or first method
          if (methods.shippingMethods != null && methods.shippingMethods!.isNotEmpty) {
            final selectedIndex = methods.shippingMethods!.indexWhere((m) => m.selected);
            _selected = selectedIndex >= 0 ? selectedIndex : 0;
          }
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final cart = ref.watch(cartControllerProvider);
    final subtotal = cart.subtotalValue;
    final subtotalLabelRaw = cart.subtotalLabel.isNotEmpty 
        ? cart.subtotalLabel 
        : '${subtotal.toStringAsFixed(3)} KWD';
    final subtotalLabel = formatCurrencyForLanguage(context, subtotalLabelRaw);

    final methods = _shippingMethods?.shippingMethods ?? [];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _CheckoutTile(
          title: 'Items',
          trailing: const Icon(Icons.arrow_forward_ios, color: Colors.white54, size: 16),
        ),
        const SizedBox(height: 24),
        Text(
          'How would like to have your items?',
          style: AyarTheme.hint.copyWith(color: Colors.white70, fontSize: 14),
        ),
        const SizedBox(height: 12),
        if (_loading)
          const Center(child: CircularProgressIndicator(color: AyarTheme.gold))
        else if (methods.isEmpty)
          Text(
            'No shipping methods available',
            style: AyarTheme.body.copyWith(color: Colors.white70),
          )
        else
          ...List.generate(methods.length, (index) {
            final method = methods[index];
            return _DeliveryOptionTile(
              title: method.name,
              description: method.description ?? '',
              fee: method.fee,
              isSelected: _selected == index,
              onTap: () => setState(() => _selected = index),
            );
          }),
        const Spacer(),
        _BottomTotalBar(
          label: 'Total item price',
          value: subtotalLabel,
          buttonLabel: 'Proceed',
          onTap: () => widget.onNext(_selected),
        ),
      ],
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

class _DeliveryOptionTile extends StatelessWidget {
  const _DeliveryOptionTile({
    required this.title,
    required this.description,
    this.fee,
    required this.isSelected,
    required this.onTap,
  });

  final String title;
  final String description;
  final String? fee;
  final bool isSelected;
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
              color: isSelected ? Colors.transparent : Colors.transparent,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 20,
                height: 20,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: isSelected ? AyarTheme.gold : Colors.white54,
                    width: 1.5,
                  ),
                ),
                child: isSelected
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
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: AyarTheme.title.copyWith(fontSize: 14, fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      description,
                      style: AyarTheme.hint.copyWith(fontSize: 12, color: Colors.white54),
                    ),
                    if (fee != null && fee!.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        'Fee: $fee',
                        style: AyarTheme.hint.copyWith(fontSize: 11, color: AyarTheme.gold),
                      ),
                    ],
                  ],
                ),
              ),
              const Icon(Icons.arrow_forward_ios, color: Colors.white54, size: 16),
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
            ),
          ),
        ],
      ),
    );
  }
}
