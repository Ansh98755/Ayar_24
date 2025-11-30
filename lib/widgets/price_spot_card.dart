import 'package:ayar_app/theme/ayar_theme.dart';
import 'package:ayar_app/widgets/price_trend.dart';
import 'package:ayar_app/ui/ayar_material.dart';

class PriceSpotCard extends StatefulWidget {
  const PriceSpotCard({
    super.key,
    required this.title,
    required this.ticker,
    required this.vendor,
    required this.price,
    required this.currency,
    required this.deltaValue,
    required this.deltaPercent,
    required this.trend,
    required this.timestamp,
    this.icon,
    this.iconBackground,
    this.highlighted = false,
  });

  final String title;
  final String ticker;
  final String vendor;
  final double price;
  final String currency;
  final double deltaValue;
  final double deltaPercent;
  final PriceTrend trend;
  final String timestamp;
  final IconData? icon;
  final Color? iconBackground;
  final bool highlighted;

  @override
  State<PriceSpotCard> createState() => _PriceSpotCardState();
}

class _PriceSpotCardState extends State<PriceSpotCard> {
  bool _pressed = false;

  void _handleTapDown(TapDownDetails details) {
    setState(() => _pressed = true);
  }

  void _handleTapUp(TapUpDetails details) {
    setState(() => _pressed = false);
  }

  void _handleTapCancel() {
    setState(() => _pressed = false);
  }

  @override
  Widget build(BuildContext context) {
    final bool isPositive = widget.trend.isPositive;
    final Color deltaColor = isPositive ? AyarTheme.success : AyarTheme.danger;
    final Color accent = widget.iconBackground ?? AyarTheme.gold;

    // Fixed delta label format to match the image
    final String deltaValueLabel =
        '${isPositive ? '+' : '-'}${widget.deltaValue.abs().toStringAsFixed(3)}';
    final String deltaPercentLabel =
        '${isPositive ? '+' : '-'}${widget.deltaPercent.abs().toStringAsFixed(2)}%';

    final Size size = MediaQuery.of(context).size;
    final bool isCompact = size.width <= 360;
    final double cardHeight = isCompact ? 72 : 82;
    final double iconDiameter = isCompact ? 40 : 46;
    final EdgeInsets padding = EdgeInsets.symmetric(
      horizontal: isCompact ? AyarSpacing.md : AyarSpacing.lg,
      vertical: isCompact ? AyarSpacing.sm : AyarSpacing.md,
    );
    final double titleSize = isCompact ? 13 : 15;
    final double metaSize = isCompact ? 10 : 12;
    final double priceSize = isCompact ? 22 : 24;
    final double currencySize = isCompact ? 11 : 13;
    final double deltaSize = isCompact ? 10 : 12;
    final double timestampSize = isCompact ? 9 : 11;
    final double rowSpacing = isCompact ? 3 : 5;
    final double iconSpacing = isCompact ? AyarSpacing.md : AyarSpacing.md + 2;
    const Color baseBorder = Color(0xFFE5E5E5);
    final Color borderColor =
        widget.highlighted
            ? accent.withOpacity(0.55)
            : (_pressed ? baseBorder.withOpacity(0.9) : baseBorder);
    final double borderWidth =
        widget.highlighted ? 1.5 : (_pressed ? 0.75 : 0.5);
    final double backgroundOpacity = _pressed ? 0.97 : 1;

    return Semantics(
      label:
          '${widget.title} price ${widget.price.toStringAsFixed(3)} ${widget.currency}, '
          '${isPositive ? 'up' : 'down'} by ${widget.deltaPercent.abs().toStringAsFixed(2)} percent',
      child: ExcludeSemantics(
        child: GestureDetector(
          onTapDown: _handleTapDown,
          onTapUp: _handleTapUp,
          onTapCancel: _handleTapCancel,
          onTap: () => Feedback.forTap(context),
          child: AnimatedContainer(
            duration: AyarDurations.fast,
            constraints: BoxConstraints(minHeight: cardHeight),
            padding: padding,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(backgroundOpacity),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: borderColor, width: borderWidth),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _SpotIcon(
                  icon: widget.icon,
                  background: accent,
                  diameter: iconDiameter,
                ),
                SizedBox(width: iconSpacing),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Title row
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  widget.title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: titleSize,
                                    fontWeight: FontWeight.w600,
                                    color: AyarTheme.charcoal,
                                    letterSpacing: -0.2,
                                  ),
                                ),
                                SizedBox(height: 2),
                                Row(
                                  children: [
                                    Flexible(
                                      child: _MetaText(
                                        widget.ticker,
                                        fontSize: metaSize,
                                        color: AyarTheme.charcoal.withOpacity(
                                          0.6,
                                        ),
                                      ),
                                    ),
                                    const _MetaDivider(),
                                    Flexible(
                                      child: _MetaText(
                                        widget.vendor,
                                        fontSize: metaSize,
                                        color: AyarTheme.charcoal.withOpacity(
                                          0.6,
                                        ),
                                      ),
                                    ),
                                    const _MetaDivider(),
                                    Icon(
                                      Icons.verified,
                                      size: metaSize,
                                      color: AyarTheme.success,
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          SizedBox(width: rowSpacing),
                          // Delta values aligned to top-right
                          Flexible(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  deltaValueLabel,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: deltaSize,
                                    fontWeight: FontWeight.w700,
                                    color: deltaColor,
                                  ),
                                ),
                                SizedBox(height: 1),
                                Text(
                                  deltaPercentLabel,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: deltaSize,
                                    fontWeight: FontWeight.w700,
                                    color: deltaColor,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),

                      SizedBox(height: rowSpacing),

                      // Price row
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.baseline,
                        textBaseline: TextBaseline.alphabetic,
                        children: [
                          Text(
                            _formatPrice(widget.price),
                            style: TextStyle(
                              fontSize: priceSize,
                              fontWeight: FontWeight.w700,
                              color: AyarTheme.charcoal,
                              letterSpacing: -0.5,
                            ),
                          ),
                          SizedBox(width: 4),
                          Text(
                            widget.currency,
                            style: TextStyle(
                              fontSize: currencySize,
                              fontWeight: FontWeight.w600,
                              color: AyarTheme.charcoal.withOpacity(0.7),
                            ),
                          ),
                        ],
                      ),

                      SizedBox(height: rowSpacing),

                      // Timestamp
                      Text(
                        widget.timestamp,
                        style: TextStyle(
                          fontSize: timestampSize,
                          color: AyarTheme.charcoal.withOpacity(0.5),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _formatPrice(double value) {
    final parts = value.toStringAsFixed(3).split('.');
    final String integer = parts.first;
    final String fraction = parts.last;
    final StringBuffer buffer = StringBuffer();
    for (int index = 0; index < integer.length; index++) {
      buffer.write(integer[index]);
      final int remaining = integer.length - index - 1;
      if (remaining > 0 && remaining % 3 == 0) {
        buffer.write(',');
      }
    }
    return '${buffer.toString()}.${fraction}';
  }
}

class _SpotIcon extends StatelessWidget {
  const _SpotIcon({
    this.icon,
    required this.background,
    required this.diameter,
  });

  final IconData? icon;
  final Color background;
  final double diameter;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: diameter,
      height: diameter,
      decoration: BoxDecoration(
        color: background,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: background.withOpacity(0.3),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Icon(
        icon ?? Icons.auto_graph_rounded,
        color: Colors.white,
        size: diameter * 0.5,
      ),
    );
  }
}

class _MetaText extends StatelessWidget {
  const _MetaText(this.value, {required this.fontSize, required this.color});

  final String value;
  final double fontSize;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Text(
      value,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      softWrap: false,
      style: TextStyle(
        fontSize: fontSize,
        color: color,
        fontWeight: FontWeight.w600,
      ),
    );
  }
}

class _MetaDivider extends StatelessWidget {
  const _MetaDivider();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 3,
      height: 3,
      margin: const EdgeInsets.symmetric(horizontal: AyarSpacing.xs),
      decoration: BoxDecoration(
        color: AyarTheme.charcoal.withOpacity(0.4),
        shape: BoxShape.circle,
      ),
    );
  }
}
