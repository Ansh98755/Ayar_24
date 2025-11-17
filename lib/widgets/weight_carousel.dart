import 'package:ayar_app/theme/ayar_theme.dart';
import 'package:ayar_app/ui/ayar_material.dart';

class WeightItem {
  const WeightItem({
    required this.label,
    required this.brand,
    required this.price,
    this.imageAsset,
  });

  final String label;
  final String brand;
  final String price;
  final String? imageAsset;
}

class WeightCarousel extends StatefulWidget {
  const WeightCarousel({super.key, required this.items});

  final List<WeightItem> items;

  @override
  State<WeightCarousel> createState() => _WeightCarouselState();
}

class _WeightCarouselState extends State<WeightCarousel> {
  late final PageController _controller;
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    _controller = PageController(viewportFraction: 0.56);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _animateTo(int index) {
    if (index < 0 || index >= widget.items.length) return;
    _controller.animateToPage(
      index,
      duration: AyarDurations.carousel,
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: AyarSizes.weightCarouselHeight,
      child: Row(
        children: [
          _ChevronButton(
            icon: Icons.chevron_left_rounded,
            enabled: _currentIndex > 0,
            onPressed: () => _animateTo(_currentIndex - 1),
          ),
          Expanded(
            child: PageView.builder(
              controller: _controller,
              padEnds: false,
              onPageChanged: (index) {
                setState(() => _currentIndex = index);
              },
              itemCount: widget.items.length,
              itemBuilder: (context, index) {
                final item = widget.items[index];
                final bool isActive = index == _currentIndex;
                return Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AyarSpacing.sm,
                  ),
                  child: _WeightCard(item: item, active: isActive),
                );
              },
            ),
          ),
          _ChevronButton(
            icon: Icons.chevron_right_rounded,
            enabled: _currentIndex < widget.items.length - 1,
            onPressed: () => _animateTo(_currentIndex + 1),
          ),
        ],
      ),
    );
  }
}

class _WeightCard extends StatelessWidget {
  const _WeightCard({required this.item, required this.active});

  final WeightItem item;
  final bool active;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: AyarDurations.fast,
      padding: const EdgeInsets.all(AyarSpacing.lg),
      decoration: BoxDecoration(
        color: AyarTheme.surface,
        borderRadius: BorderRadius.circular(AyarRadii.lg),
        border: Border.all(
          color:
              active
                  ? AyarTheme.gold.withOpacity(0.7)
                  : AyarTheme.outline.withOpacity(0.3),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(active ? 0.25 : 0.15),
            blurRadius: active ? 28 : 18,
            offset: Offset(0, active ? 16 : 12),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _GoldDivider(),
          const SizedBox(height: AyarSpacing.xs),
          Text(item.label, style: AyarTheme.title.copyWith(fontSize: 18)),
          const SizedBox(height: AyarSpacing.xs),
          Text(
            item.brand,
            style: AyarTheme.hint.copyWith(
              color: AyarTheme.textSecondary.withOpacity(0.9),
            ),
          ),
          const SizedBox(height: AyarSpacing.sm),
          Text(item.price, style: AyarTheme.title.copyWith(fontSize: 20)),
          const SizedBox(height: AyarSpacing.xs),
          const _GoldDivider(),
          const SizedBox(height: AyarSpacing.md),
          Expanded(
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      _DotIndicator(count: 3),
                      Spacer(),
                      _WeightActions(),
                    ],
                  ),
                ),
                const SizedBox(width: AyarSpacing.md),
                _ProductPreview(asset: item.imageAsset),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _GoldDivider extends StatelessWidget {
  const _GoldDivider();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 2,
      width: 36,
      decoration: BoxDecoration(
        color: AyarTheme.gold.withOpacity(0.7),
        borderRadius: BorderRadius.circular(2),
      ),
    );
  }
}

class _DotIndicator extends StatelessWidget {
  const _DotIndicator({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: List.generate(
        count,
        (index) => Padding(
          padding: const EdgeInsetsDirectional.only(end: AyarSpacing.xs),
          child: Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(
              color:
                  index == 0
                      ? AyarTheme.gold
                      : AyarTheme.outline.withOpacity(0.5),
              shape: BoxShape.circle,
            ),
          ),
        ),
      ),
    );
  }
}

class _WeightActions extends StatelessWidget {
  const _WeightActions();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SizedBox(
          width: AyarSizes.minTouchTarget,
          height: AyarSizes.minTouchTarget,
          child: OutlinedButton(
            style: OutlinedButton.styleFrom(
              foregroundColor: AyarTheme.gold,
              side: BorderSide(color: AyarTheme.gold.withOpacity(0.7)),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AyarRadii.sm),
              ),
            ),
            onPressed: () => Feedback.forTap(context),
            child: const Icon(Icons.shopping_cart_outlined, size: 18),
          ),
        ),
        const SizedBox(width: AyarSpacing.sm),
        Expanded(
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AyarTheme.gold.withOpacity(0.9),
              foregroundColor: AyarTheme.charcoal,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AyarRadii.sm),
              ),
            ),
            onPressed: () => Feedback.forTap(context),
            child: const Text(
              'Buy Now',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ),
      ],
    );
  }
}

class _ProductPreview extends StatelessWidget {
  const _ProductPreview({this.asset});

  final String? asset;

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 2 / 3,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AyarRadii.md),
          border: Border.all(color: AyarTheme.gold.withOpacity(0.5)),
          color: AyarTheme.gold.withOpacity(0.1),
          image:
              asset != null
                  ? DecorationImage(
                    image: AssetImage(asset!),
                    fit: BoxFit.cover,
                  )
                  : null,
        ),
        alignment: AlignmentDirectional.center,
        child:
            asset == null
                ? Icon(Icons.image, color: AyarTheme.gold.withOpacity(0.5))
                : null,
      ),
    );
  }
}

class _ChevronButton extends StatelessWidget {
  const _ChevronButton({
    required this.icon,
    required this.enabled,
    this.onPressed,
  });

  final IconData icon;
  final bool enabled;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      ignoring: !enabled,
      child: AnimatedOpacity(
        opacity: enabled ? 1 : 0.25,
        duration: AyarDurations.fast,
        child: IconButton(
          onPressed: enabled ? onPressed : null,
          icon: Icon(icon),
          color: AyarTheme.gold,
          iconSize: 28,
        ),
      ),
    );
  }
}
