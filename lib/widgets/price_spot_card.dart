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
    final String deltaLabel =
        '${isPositive ? '+' : '-'}${widget.deltaValue.abs().toStringAsFixed(3)}  '
        '${isPositive ? '+' : '-'}${widget.deltaPercent.abs().toStringAsFixed(2)}%';
    final double targetHeight = (MediaQuery.of(context).size.height * 0.1)
        .clamp(96.0, 136.0);
    final Gradient cardGradient = LinearGradient(
      colors: [
        Colors.white,
        Color.lerp(Colors.white, accent.withOpacity(0.4), 0.15)!,
      ],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    );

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
            constraints: BoxConstraints(minHeight: targetHeight),
            padding: const EdgeInsets.symmetric(
              horizontal: AyarSpacing.lg,
              vertical: AyarSpacing.md,
            ),
            decoration: BoxDecoration(
              gradient: cardGradient,
              borderRadius: BorderRadius.circular(AyarRadii.xl),
              border: Border.all(
                color:
                    widget.highlighted
                        ? accent.withOpacity(0.55)
                        : Colors.black.withOpacity(0.05),
                width: widget.highlighted ? 1.4 : 1,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(
                    _pressed
                        ? 0.18
                        : widget.highlighted
                        ? 0.22
                        : 0.15,
                  ),
                  blurRadius: _pressed ? 14 : 20,
                  offset: Offset(0, _pressed ? 6 : 12),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    _SpotIcon(icon: widget.icon, background: accent),
                    const SizedBox(width: AyarSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  widget.title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AyarTheme.title.copyWith(
                                    fontSize: 16,
                                    color: AyarTheme.charcoal,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: AyarSpacing.xs),
                          Row(
                            children: [
                              Flexible(child: _MetaText(widget.ticker)),
                              const _MetaDivider(),
                              Flexible(child: _MetaText(widget.vendor)),
                              const _MetaDivider(),
                              Icon(
                                Icons.verified,
                                size: 16,
                                color: AyarTheme.success,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: RichText(
                        text: context.l10n.translateSpan(
                          TextSpan(
                            style: AyarTheme.title.copyWith(
                              fontSize: 24,
                              color: AyarTheme.charcoal,
                            ),
                            children: [
                              TextSpan(text: widget.price.toStringAsFixed(3)),
                              TextSpan(
                                text: ' ${widget.currency}',
                                style: AyarTheme.hint.copyWith(
                                  color: AyarTheme.charcoal.withOpacity(0.65),
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: AyarSpacing.sm),
                    Flexible(
                      child: Text(
                        deltaLabel,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.right,
                        style: AyarTheme.body.copyWith(
                          color: deltaColor,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        widget.timestamp,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AyarTheme.hint.copyWith(
                          fontSize: 11,
                          color: AyarTheme.charcoal.withOpacity(0.55),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SpotIcon extends StatelessWidget {
  const _SpotIcon({this.icon, required this.background});

  final IconData? icon;
  final Color background;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 54,
      height: 54,
      decoration: BoxDecoration(
        color: background,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: background.withOpacity(0.35),
            blurRadius: 18,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Icon(
        icon ?? Icons.auto_graph_rounded,
        color: Colors.white,
        size: 28,
      ),
    );
  }
}

class _MetaText extends StatelessWidget {
  const _MetaText(this.value);

  final String value;

  @override
  Widget build(BuildContext context) {
    return Text(
      value,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      softWrap: false,
      style: AyarTheme.hint.copyWith(
        fontSize: 12,
        color: AyarTheme.charcoal.withOpacity(0.75),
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
      width: 4,
      height: 4,
      margin: const EdgeInsets.symmetric(horizontal: AyarSpacing.xs),
      decoration: BoxDecoration(
        color: AyarTheme.charcoal.withOpacity(0.3),
        shape: BoxShape.circle,
      ),
    );
  }
}
