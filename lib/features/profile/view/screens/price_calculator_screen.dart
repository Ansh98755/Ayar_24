import 'dart:async';

import 'package:ayar_app/features/profile/controller/price_calculator_controller.dart';
import 'package:ayar_app/features/profile/data/price_calculator_models.dart';
import 'package:ayar_app/features/profile/view/widgets/profile_components.dart';
import 'package:ayar_app/features/profile/view/widgets/profile_section_scaffold.dart';
import 'package:ayar_app/theme/ayar_theme.dart';
import 'package:ayar_app/ui/ayar_material.dart';
import 'package:ayar_app/widgets/ayar_text_field.dart';
import 'package:ayar_app/widgets/price_trend_icon.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class PriceCalculatorScreen extends ConsumerStatefulWidget {
  const PriceCalculatorScreen({super.key});

  @override
  ConsumerState<PriceCalculatorScreen> createState() =>
      _PriceCalculatorScreenState();
}

class _PriceCalculatorScreenState extends ConsumerState<PriceCalculatorScreen> {
  final TextEditingController _weightController = TextEditingController(
    text: '1.000',
  );
  bool _isGold = true;
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref
          .read(priceCalculatorControllerProvider.notifier)
          .calculate(_parseWeight(_weightController.text));
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _weightController.dispose();
    super.dispose();
  }

  double _parseWeight(String value) {
    const arabicDigits = {
      '٠': '0',
      '١': '1',
      '٢': '2',
      '٣': '3',
      '٤': '4',
      '٥': '5',
      '٦': '6',
      '٧': '7',
      '٨': '8',
      '٩': '9',
    };

    final buffer = StringBuffer();
    for (final rune in value.runes) {
      final char = String.fromCharCode(rune);
      buffer.write(arabicDigits[char] ?? char);
    }

    final normalized = buffer.toString().replaceAll(',', '.').trim();
    return double.tryParse(normalized) ?? 0;
  }

  void _onWeightChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 350), () {
      final weight = _parseWeight(value);
      ref.read(priceCalculatorControllerProvider.notifier).calculate(weight);
    });
  }

  double? _perOunce(
    PriceCalculatorState state,
    List<CalculatedMetalPrice> list,
  ) {
    if (state.weight <= 0 || list.isEmpty) return null;
    final perGram = list.first.buyPrice / state.weight;
    return perGram * 31.1035;
  }

  List<_UiPrice> _buildUiPrices(PriceCalculatorState state, bool isGold) {
    final source = isGold ? state.goldPrices : state.silverPrices;
    if (source.isEmpty) return const [];

    if (isGold) {
      return source
          .map(
            (p) => _UiPrice(title: p.label, buy: p.buyPrice, sell: p.sellPrice),
          )
          .toList();
    }

    final base = source.first;
    final weight = state.weight > 0 ? state.weight : 1;
    final perGramBuy = base.buyPrice / weight;
    final perGramSell = base.sellPrice / weight;
    final kiloBuy = perGramBuy * 1000;
    final kiloSell = perGramSell * 1000;

    return [
      _UiPrice(title: 'Gram Price', buy: perGramBuy, sell: perGramSell),
      _UiPrice(title: 'Kilo Price', buy: kiloBuy, sell: kiloSell),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(priceCalculatorControllerProvider);
    final selectedPrices = _isGold ? state.goldPrices : state.silverPrices;
    final uiPrices = _buildUiPrices(state, _isGold);
    final perOunce = _perOunce(state, selectedPrices);

    return ProfileSectionScaffold(
      title: 'Price Calculator',
      iconAssetPath: 'assets/icons/profile/price+calculator.png',
      actions: [
        _PerOunceAction(
          value: perOunce,
          loading: state.loading,
          isGold: _isGold,
        ),
      ],
      child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.only(bottom: 32),
        child: Column(
          children: [
            _WeightInput(
              controller: _weightController,
              onChanged: _onWeightChanged,
              errorText: state.error,
            ),
            const SizedBox(height: 24),
            _MetalToggle(
              isGold: _isGold,
              onChanged: (value) => setState(() => _isGold = value),
            ),
            const SizedBox(height: 3),
            _PriceGrid(
              prices: uiPrices,
              loading: state.loading,
              isGold: _isGold,
              hasLoaded: state.hasLoaded,
              error: state.error,
            ),
          ],
        ),
      ),
    );
  }
}

class _WeightInput extends StatelessWidget {
  const _WeightInput({
    required this.controller,
    required this.onChanged,
    this.errorText,
  });

  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF353535),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.08)),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Enter Weight',
            style: AyarTheme.hint.copyWith(
              fontSize: 21,
              fontWeight: FontWeight.w600,
              color: const Color(0xFF9E9E9E),
            ),
          ),
          const SizedBox(height: 4),
          AyarTextField(
            controller: controller,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            hintText: '0.000',
            errorText: errorText,
            onChanged: onChanged,
            backgroundColor: const Color(0xFF2B2B2B),
            suffix: Padding(
              padding: const EdgeInsets.only(right: 8),
              child: Text(
                'gm',
                style: AyarTheme.title.copyWith(
                  color: const Color(0xFF9E9E9E),
                  fontSize: 21,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PerOunceAction extends StatelessWidget {
  const _PerOunceAction({
    required this.value,
    required this.loading,
    required this.isGold,
  });

  final double? value;
  final bool loading;
  final bool isGold;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF3C3C3C),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withOpacity(0.08)),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 6),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (loading && value == null)
                const SizedBox(
                  height: 14,
                  width: 14,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: AyarTheme.gold,
                  ),
                )
              else
                Text(
                  value == null ? '--' : '${value!.toStringAsFixed(3)} \$',
                  translate: false,
                  style: AyarTheme.title.copyWith(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    height: 1,
                  ),
                ),
              const SizedBox(width: 2),
              const Icon(
                Icons.arrow_drop_up,
                color: AyarTheme.success,
                size: 24,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MetalToggle extends StatelessWidget {
  const _MetalToggle({required this.isGold, required this.onChanged});

  final bool isGold;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _ToggleButton(
            label: 'Gold Prices',
            selected: isGold,
            onTap: () => onChanged(true),
            assetPath: 'assets/icons/price_calculator_gold.png',
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _ToggleButton(
            label: 'Silver Prices',
            selected: !isGold,
            onTap: () => onChanged(false),
            assetPath: 'assets/icons/price_calculator_silver.png',
          ),
        ),
      ],
    );
  }
}

class _ToggleButton extends StatelessWidget {
  const _ToggleButton({
    required this.label,
    required this.selected,
    required this.onTap,
    required this.assetPath,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final String assetPath;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        height: 48,
        decoration: BoxDecoration(
          color: selected ? const Color(0xFFFBE896) : const Color(0xFF353535),
          borderRadius: BorderRadius.circular(90),
          border: Border.all(
            color:
                selected
                    ? AyarTheme.gold.withOpacity(0.9)
                    : Colors.white.withOpacity(0.15),
          ),
        ),
        child: Center(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Image.asset(
                assetPath,
                width: 22,
                height: 22,
                fit: BoxFit.contain,
                // Remove color tinting to preserve original icon colors
                // Icons will display in their natural gold/silver colors
              ),
              const SizedBox(width: 8),
              Text(
                label,
                style: AyarTheme.title.copyWith(
                  color: selected ? AyarTheme.charcoal : AyarTheme.gold,
                  fontWeight: FontWeight.w700,
                  fontSize: 26,
                  height: 20 / 26,
                  letterSpacing: 0,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PriceGrid extends StatelessWidget {
  const _PriceGrid({
    required this.prices,
    required this.loading,
    required this.isGold,
    required this.hasLoaded,
    required this.error,
  });

  final List<_UiPrice> prices;
  final bool loading;
  final bool isGold;
  final bool hasLoaded;
  final String? error;

  @override
  Widget build(BuildContext context) {
    if (prices.isEmpty && !loading) {
      return ProfileSectionCard(
        child: ProfileEmptyState(
          title: hasLoaded ? 'No prices found' : 'Loading prices',
          message: error ?? 'Enter a weight greater than 0 to see live prices.',
        ),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final crossAxisCount = prices.length == 1 ? 1 : 2;
        const spacing = 10.0;
        final availableWidth =
            constraints.hasBoundedWidth
                ? constraints.maxWidth
                : MediaQuery.of(context).size.width - 48;
        final totalSpacing = (crossAxisCount - 1) * spacing;
        final tileWidth = (availableWidth - totalSpacing) / crossAxisCount;
        const desiredHeight = 168.0;
        final aspectRatio =
            (tileWidth / desiredHeight).clamp(0.7, 1.3).toDouble();

        final grid = GridView.builder(
          itemCount: prices.length,
          physics: const NeverScrollableScrollPhysics(),
          shrinkWrap: true,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            mainAxisSpacing: spacing,
            crossAxisSpacing: spacing,
            childAspectRatio: aspectRatio,
          ),
          itemBuilder:
              (context, index) =>
                  _PriceTile(price: prices[index], isGold: isGold),
        );

        if (!loading) return grid;

        return Stack(
          children: [
            grid,
            Positioned.fill(
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.25),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: const Center(
                  child: CircularProgressIndicator(color: AyarTheme.gold),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _PriceTile extends StatelessWidget {
  const _PriceTile({required this.price, required this.isGold});

  final _UiPrice price;
  final bool isGold;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF353535),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.08)),
      ),
      padding: const EdgeInsets.all(5),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Center(
            child: Text(
              price.title,
              translate: false,
              style: AyarTheme.title.copyWith(
                fontSize: 18,
                color: AyarTheme.gold,
              ),
            ),
          ),
          const SizedBox(height: 1),
          _PriceRow(label: 'Buy Price', value: price.buy),
          const SizedBox(height: 1),
          _PriceRow(label: 'Sell Price', value: price.sell),
        ],
      ),
    );
  }
}

class _PriceRow extends StatelessWidget {
  const _PriceRow({required this.label, required this.value});

  final String label;
  final double value;

  @override
  Widget build(BuildContext context) {
    // Calculate the width of the label text to align value below it
    final labelStyle = AyarTheme.body.copyWith(
      fontSize: 14,
      fontWeight: FontWeight.w500,
      color: Colors.white.withOpacity(0.7),
    );
    final textPainter = TextPainter(
      text: TextSpan(text: label, style: labelStyle),
      textDirection: TextDirection.ltr,
    );
    textPainter.layout();
    final labelWidth = textPainter.size.width;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
      decoration: BoxDecoration(
        color: const Color(0xFF2B2B2B),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withOpacity(0.1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          // Label at the top
          Text(label, style: labelStyle, textAlign: TextAlign.end),
          // Value and icon row, aligned to start where label text ends
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              SizedBox(width: labelWidth),
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    '${value.toStringAsFixed(3)} KD',
                    translate: false,
                    style: AyarTheme.body.copyWith(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: AyarTheme.gold,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 3),
              const PriceTrendIcon(up: true, size: 16),
            ],
          ),
        ],
      ),
    );
  }
}

class _UiPrice {
  const _UiPrice({required this.title, required this.buy, required this.sell});

  final String title;
  final double buy;
  final double sell;
}
