import 'package:ayar_app/features/profile/data/profile_static_data.dart';
import 'package:ayar_app/features/profile/view/widgets/profile_components.dart';
import 'package:ayar_app/features/profile/view/widgets/profile_section_scaffold.dart';
import 'package:ayar_app/theme/ayar_theme.dart';
import 'package:ayar_app/widgets/ayar_text_field.dart';
import 'package:ayar_app/ui/ayar_material.dart';

class PriceCalculatorScreen extends StatefulWidget {
  const PriceCalculatorScreen({super.key});

  @override
  State<PriceCalculatorScreen> createState() => _PriceCalculatorScreenState();
}

class _PriceCalculatorScreenState extends State<PriceCalculatorScreen> {
  final TextEditingController _weightController = TextEditingController(
    text: '0.000',
  );
  bool _isGold = true;

  List<MetalPriceTier> get _tiers =>
      _isGold ? kGoldPriceTiers : kSilverPriceTiers;
  double get _perOunce => _isGold ? kGoldPricePerOunce : kSilverPricePerOunce;

  @override
  void dispose() {
    _weightController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ProfileSectionScaffold(
      title: 'Price Calculator',
      icon: Icons.calculate_outlined,
      child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.only(bottom: 32),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(child: _WeightInput(controller: _weightController)),
                const SizedBox(width: 16),
                _PerOunceCard(value: _perOunce, isGold: _isGold),
              ],
            ),
            const SizedBox(height: 20),
            _MetalToggle(
              isGold: _isGold,
              onChanged: (value) => setState(() => _isGold = value),
            ),
            const SizedBox(height: 20),
            _PriceGrid(tiers: _tiers),
          ],
        ),
      ),
    );
  }
}

class _WeightInput extends StatelessWidget {
  const _WeightInput({required this.controller});

  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    return ProfileSectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Enter Weight', style: AyarTheme.hint),
          const SizedBox(height: 12),
          AyarTextField(
            controller: controller,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            hintText: '0.000',
            suffix: Padding(
              padding: const EdgeInsets.only(right: 8),
              child: Text('gm', style: AyarTheme.hint),
            ),
          ),
        ],
      ),
    );
  }
}

class _PerOunceCard extends StatelessWidget {
  const _PerOunceCard({required this.value, required this.isGold});

  final double value;
  final bool isGold;

  @override
  Widget build(BuildContext context) {
    return ProfileSectionCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Per Ounce', style: AyarTheme.hint),
          const SizedBox(height: 8),
          Text(
            value.toStringAsFixed(3),
            style: AyarTheme.title.copyWith(fontSize: 18),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Text(
                isGold ? 'USD' : 'KWD',
                style: AyarTheme.body.copyWith(color: Colors.white70),
              ),
              const SizedBox(width: 8),
              Icon(Icons.trending_up, color: AyarTheme.success, size: 18),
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
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _ToggleButton(
            label: 'Silver Prices',
            selected: !isGold,
            onTap: () => onChanged(false),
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
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        height: 56,
        decoration: BoxDecoration(
          color: selected ? AyarTheme.gold : Colors.white.withOpacity(0.04),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: selected ? AyarTheme.gold : Colors.white.withOpacity(0.1),
          ),
        ),
        child: Center(
          child: Text(
            label,
            style: AyarTheme.body.copyWith(
              color: selected ? AyarTheme.charcoal : Colors.white70,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}

class _PriceGrid extends StatelessWidget {
  const _PriceGrid({required this.tiers});

  final List<MetalPriceTier> tiers;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        const crossAxisCount = 2;
        const spacing = 16.0;
        final availableWidth =
            constraints.hasBoundedWidth
                ? constraints.maxWidth
                : MediaQuery.of(context).size.width -
                    48; // match screen padding
        final totalSpacing = (crossAxisCount - 1) * spacing;
        final tileWidth = (availableWidth - totalSpacing) / crossAxisCount;
        // Tile content needs enough vertical space for the two price rows + icon.
        const desiredHeight = 210.0;
        final aspectRatio =
            (tileWidth / desiredHeight).clamp(0.65, 0.95).toDouble();

        return GridView.builder(
          itemCount: tiers.length,
          physics: const NeverScrollableScrollPhysics(),
          shrinkWrap: true,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            mainAxisSpacing: spacing,
            crossAxisSpacing: spacing,
            childAspectRatio: aspectRatio,
          ),
          itemBuilder: (context, index) => _PriceTile(tier: tiers[index]),
        );
      },
    );
  }
}

class _PriceTile extends StatelessWidget {
  const _PriceTile({required this.tier});

  final MetalPriceTier tier;

  @override
  Widget build(BuildContext context) {
    return ProfileSectionCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(tier.karatLabel, style: AyarTheme.title.copyWith(fontSize: 18)),
          const SizedBox(height: 12),
          _PriceRow(label: 'Buy Price', value: tier.buyPrice),
          const SizedBox(height: 12),
          _PriceRow(label: 'Sell Price', value: tier.sellPrice),
          const Spacer(),
          Align(
            alignment: Alignment.bottomRight,
            child: Icon(
              tier.trendingUp ? Icons.trending_up : Icons.trending_down,
              color: tier.trendingUp ? AyarTheme.success : AyarTheme.danger,
            ),
          ),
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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AyarTheme.hint),
        const SizedBox(height: 4),
        Text(
          '${value.toStringAsFixed(3)} KD',
          style: AyarTheme.body.copyWith(color: Colors.white),
        ),
      ],
    );
  }
}
