import 'package:ayar_app/theme/ayar_theme.dart';
import 'package:ayar_app/ui/ayar_material.dart';

class WeightItem {
  const WeightItem({
    required this.label,
    required this.brand,
    required this.price,
    this.imageAsset,
    this.imageUrl,
  });

  final String label;
  final String brand;
  final String price;
  final String? imageAsset;
  final String? imageUrl;
}

class WeightCarousel extends StatefulWidget {
  const WeightCarousel({
    super.key,
    required this.items,
    this.onAddToCart,
    this.onBuyNow,
  });

  final List<WeightItem> items;
  final ValueChanged<int>? onAddToCart;
  final ValueChanged<int>? onBuyNow;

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
                  child: _WeightCard(
                    item: item,
                    active: isActive,
                    index: index,
                    onAddToCart: widget.onAddToCart,
                    onBuyNow: widget.onBuyNow,
                  ),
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
  const _WeightCard({
    required this.item,
    required this.active,
    required this.index,
    this.onAddToCart,
    this.onBuyNow,
  });

  final WeightItem item;
  final bool active;
  final int index;
  final ValueChanged<int>? onAddToCart;
  final ValueChanged<int>? onBuyNow;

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
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const _GoldDivider(),
          const SizedBox(height: AyarSpacing.xs),
          Text(
            item.label,
            style: AyarTheme.title.copyWith(fontSize: 18),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AyarSpacing.sm),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.chevron_left_rounded,
                      color: AyarTheme.textPrimary,
                      size: 20,
                    ),
                    const SizedBox(width: AyarSpacing.xs),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            item.brand,
                            style: AyarTheme.hint.copyWith(
                              color: AyarTheme.textSecondary.withOpacity(0.9),
                              fontSize: 12,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            item.price,
                            style: AyarTheme.title.copyWith(fontSize: 14),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: AyarSpacing.xs),
                    SizedBox(
                      width: 70,
                      child: _ProductPreview(
                        asset: item.imageAsset,
                        imageUrl: item.imageUrl,
                      ),
                    ),
                    const SizedBox(width: AyarSpacing.xs),
                    Icon(
                      Icons.chevron_right_rounded,
                      color: AyarTheme.textPrimary,
                      size: 20,
                    ),
                  ],
                ),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const SizedBox(height: AyarSpacing.sm),
                    const _DotIndicator(count: 3),
                    const SizedBox(height: AyarSpacing.md),
                    _WeightActions(
                      onAddToCart:
                          onAddToCart != null
                              ? () => onAddToCart!(index)
                              : null,
                      onBuyNow:
                          onBuyNow != null ? () => onBuyNow!(index) : null,
                    ),
                  ],
                ),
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
      width: 56,
      decoration: BoxDecoration(
        color: AyarTheme.gold.withOpacity(0.7),
        borderRadius: BorderRadius.circular(999),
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
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(
        count,
        (index) => Padding(
          padding: const EdgeInsetsDirectional.only(end: AyarSpacing.xs),
          child: Container(
            width: 8,
            height: 8,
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
  const _WeightActions({this.onAddToCart, this.onBuyNow});

  final VoidCallback? onAddToCart;
  final VoidCallback? onBuyNow;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        SizedBox(
          width: 52,
          height: 40,
          child: Material(
            color: AyarTheme.gold,
            borderRadius: BorderRadius.circular(AyarRadii.sm),
            child: InkWell(
              borderRadius: BorderRadius.circular(AyarRadii.sm),
              onTap: onAddToCart ?? () => Feedback.forTap(context),
              child: const Center(
                child: Icon(
                  Icons.shopping_cart_outlined,
                  size: 20,
                  color: AyarTheme.charcoal,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: AyarSpacing.md),
        Expanded(
          child: SizedBox(
            height: 40,
            child: OutlinedButton(
              style: OutlinedButton.styleFrom(
                backgroundColor: AyarTheme.surface,
                foregroundColor: AyarTheme.textPrimary,
                side: BorderSide(color: AyarTheme.gold.withOpacity(0.9)),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AyarRadii.sm),
                ),
              ),
              onPressed: onBuyNow ?? () => Feedback.forTap(context),
              child: Text(
                'Buy Now',
                style: AyarTheme.hint.copyWith(
                  color: AyarTheme.textPrimary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _ProductPreview extends StatelessWidget {
  const _ProductPreview({this.asset, this.imageUrl});

  final String? asset;
  final String? imageUrl;

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 2 / 3,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AyarRadii.md),
          border: Border.all(color: AyarTheme.gold.withOpacity(0.5)),
          color: AyarTheme.gold.withOpacity(0.1),
          image: _buildImageDecoration(),
        ),
        alignment: AlignmentDirectional.center,
        child:
            (asset == null && (imageUrl == null || imageUrl!.isEmpty))
                ? Icon(Icons.image, color: AyarTheme.gold.withOpacity(0.5))
                : null,
      ),
    );
  }

  DecorationImage? _buildImageDecoration() {
    if (asset != null) {
      return DecorationImage(image: AssetImage(asset!), fit: BoxFit.cover);
    }
    if (imageUrl != null && imageUrl!.isNotEmpty) {
      return DecorationImage(image: NetworkImage(imageUrl!), fit: BoxFit.cover);
    }
    return null;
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
