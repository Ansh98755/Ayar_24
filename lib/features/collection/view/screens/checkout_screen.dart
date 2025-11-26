import 'package:ayar_app/features/collection/view/screens/delivery_screen.dart';
import 'package:ayar_app/features/collection/view/screens/order_placed_screen.dart';
import 'package:ayar_app/features/collection/view/screens/payment_screen.dart';
import 'package:ayar_app/features/collection/view/widgets/checkout_stepper.dart';
import 'package:ayar_app/features/collection/view/widgets/collection_section_scaffold.dart';
import 'package:ayar_app/ui/ayar_material.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  late final PageController _controller;
  int _currentStep = 0;

  @override
  void initState() {
    super.initState();
    _controller = PageController();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _nextStep() {
    if (_currentStep >= 2) return;
    _controller.animateToPage(
      _currentStep + 1,
      duration: const Duration(milliseconds: 450),
      curve: Curves.easeInOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    String title = 'Delivery';
    if (_currentStep == 1) title = 'Payment';
    if (_currentStep == 2) title = 'Order Placed';

    return CollectionSectionScaffold(
      title: title,
      child: Column(
        children: [
          CheckoutStepper(activeStep: _currentStep),
          const SizedBox(height: 24),
          Expanded(
            child: PageView(
              controller: _controller,
              physics: const NeverScrollableScrollPhysics(),
              onPageChanged: (index) => setState(() => _currentStep = index),
              children: [
                DeliveryView(onNext: _nextStep),
                PaymentView(onNext: _nextStep),
                const OrderPlacedView(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
