import 'package:ayar_app/features/collection/controller/cart_controller.dart';
import 'package:ayar_app/features/collection/model/checkout_models.dart';
import 'package:ayar_app/features/collection/repository/checkout_repository.dart';
import 'package:ayar_app/theme/ayar_theme.dart';
import 'package:ayar_app/ui/ayar_material.dart';
import 'package:ayar_app/utils/currency_formatter.dart';
import 'package:ayar_app/widgets/ayar_button.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class PaymentView extends ConsumerStatefulWidget {
  const PaymentView({
    super.key,
    required this.onSubmit,
    this.submitLabel = 'Proceed',
  });

  final VoidCallback onSubmit;
  final String submitLabel;

  @override
  ConsumerState<PaymentView> createState() => _PaymentViewState();
}

class _PaymentViewState extends ConsumerState<PaymentView> {
  PaymentMethodDto? _selectedMethod;
  CheckoutPaymentMethodDto? _paymentMethods;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadPaymentMethods();
  }

  Future<void> _loadPaymentMethods() async {
    try {
      final checkoutRepo = ref.read(checkoutRepositoryProvider);
      final methods = await checkoutRepo.getPaymentMethods();
      if (mounted) {
        setState(() {
          _paymentMethods = methods;
          _loading = false;
          // Select first selected method or first method
          if (methods.paymentMethods != null && methods.paymentMethods!.isNotEmpty) {
            _selectedMethod = methods.paymentMethods!.firstWhere(
              (m) => m.selected,
              orElse: () => methods.paymentMethods!.first,
            );
          }
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  PaymentMethodDto? get selectedPaymentMethod => _selectedMethod;

  @override
  Widget build(BuildContext context) {
    final cart = ref.watch(cartControllerProvider);
    final subtotal = cart.subtotalValue;
    final subtotalLabelRaw = cart.subtotalLabel.isNotEmpty 
        ? cart.subtotalLabel 
        : '${subtotal.toStringAsFixed(3)} KWD';
    final subtotalLabel = formatCurrencyForLanguage(context, subtotalLabelRaw);
    
    // Calculate delivery fee (if available from shipping method)
    final deliveryFee = 0.0; // TODO: Get from selected shipping method
    final grandTotal = subtotal + deliveryFee;

    final methods = _paymentMethods?.paymentMethods ?? [];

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
                if (_loading)
                  const Center(child: CircularProgressIndicator(color: AyarTheme.gold))
                else if (methods.isEmpty)
                  Text(
                    'No payment methods available',
                    style: AyarTheme.body.copyWith(color: Colors.white70),
                  )
                else
                  ...methods.map((method) {
                    return _PaymentOptionTile(
                      method: method,
                      selected: _selectedMethod?.paymentMethodSystemName == method.paymentMethodSystemName,
                      onTap: () => setState(() => _selectedMethod = method),
                    );
                  }),
                const SizedBox(height: 24),
                _GrandTotalCard(
                  cartTotal: subtotalLabel,
                  totalItems: cart.totalItems,
                  deliveryFee: deliveryFee > 0 ? '${deliveryFee.toStringAsFixed(3)} KWD' : null,
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
        _BottomTotalBar(
          label: 'Grand Total',
          value: formatCurrencyForLanguage(
            context,
            '${grandTotal.toStringAsFixed(3)} KWD',
          ),
          buttonLabel: widget.submitLabel,
          onTap: widget.onSubmit,
        ),
      ],
    );
  }
}

class _PaymentOptionTile extends StatelessWidget {
  const _PaymentOptionTile({
    required this.method,
    required this.selected,
    required this.onTap,
  });

  final PaymentMethodDto method;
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
              if (method.logoUrl != null && method.logoUrl!.isNotEmpty) ...[
                Image.network(
                  method.logoUrl!,
                  width: 36,
                  height: 24,
                  errorBuilder: (context, error, stackTrace) => Container(
                    width: 36,
                    height: 24,
                    color: Colors.blue,
                    child: Center(
                      child: Text(
                        method.name ?? 'PAY',
                        style: const TextStyle(fontSize: 8, color: Colors.white),
                      ),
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
                          method.name ?? 'Payment Method',
                          style: AyarTheme.title.copyWith(fontSize: 14, fontWeight: FontWeight.w600),
                        ),
                        if (method.walletBalanceFormatted != null)
                          Text(
                            method.walletBalanceFormatted!,
                            style: AyarTheme.title.copyWith(fontSize: 14, fontWeight: FontWeight.w600),
                          ),
                      ],
                    ),
                    if (method.description != null && method.description!.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        method.description!,
                        style: AyarTheme.hint.copyWith(fontSize: 12, color: Colors.white54),
                      ),
                    ],
                    if (method.fee != null && method.fee!.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        'Fee: ${method.fee}',
                        style: AyarTheme.hint.copyWith(fontSize: 11, color: AyarTheme.gold),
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
  const _GrandTotalCard({
    required this.cartTotal,
    required this.totalItems,
    this.deliveryFee,
  });

  final String cartTotal;
  final int totalItems;
  final String? deliveryFee;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AyarTheme.surface,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          _TotalRow(
            label: 'Cart Total',
            value: 'x $totalItems      ${formatCurrencyForLanguage(context, cartTotal)}',
          ),
          if (deliveryFee != null) ...[
            const SizedBox(height: 12),
            _TotalRow(
              label: 'Delivery',
              value: '-          ${formatCurrencyForLanguage(context, deliveryFee)}',
            ),
          ],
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
