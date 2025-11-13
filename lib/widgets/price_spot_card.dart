import 'package:ayar_app/theme/ayar_theme.dart';
import 'package:ayar_app/widgets/price_trend.dart';
import 'package:flutter/material.dart';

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
    final borderRadius = BorderRadius.circular(AyarRadii.xl);

    final deltaValue = widget.deltaValue.abs().toStringAsFixed(3);
    final deltaPercent = widget.deltaPercent.abs().toStringAsFixed(2);
    final priceText = widget.price.toStringAsFixed(3);

    return Semantics(
      label:
          '${widget.title} price $priceText ${widget.currency}, ${isPositive ? 'up' : 'down'} by ${widget.deltaPercent.toStringAsFixed(2)} percent',
      child: ExcludeSemantics(
        child: GestureDetector(
          onTapDown: _handleTapDown,
          onTapUp: _handleTapUp,
          onTapCancel: _handleTapCancel,
          onTap: () => Feedback.forTap(context),
          child: AnimatedContainer(
            duration: AyarDurations.fast,
            padding: const EdgeInsets.all(AyarSpacing.lg),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: borderRadius,
              border:
                  widget.highlighted
                      ? Border.all(
                        color: AyarTheme.gold.withOpacity(0.6),
                        width: 1.5,
                      )
                      : null,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(
                    _pressed
                        ? 0.15
                        : widget.highlighted
                        ? 0.25
                        : 0.2,
                  ),
                  blurRadius: _pressed ? 16 : 26,
                  offset: Offset(0, _pressed ? 6 : 12),
                ),
              ],
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _SpotIcon(
                  icon: widget.icon,
                  background: widget.iconBackground ?? AyarTheme.gold,
                ),
                const SizedBox(width: AyarSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.title,
                        style: AyarTheme.title.copyWith(
                          fontSize: 16,
                          color: AyarTheme.charcoal,
                        ),
                      ),
                      const SizedBox(height: AyarSpacing.xs),
                      Wrap(
                        spacing: AyarSpacing.xs,
                        runSpacing: AyarSpacing.xs,
                        children: [
                          _TagChip(label: widget.ticker),
                          _TagChip(
                            label: widget.vendor,
                            icon: Icons.check_circle,
                          ),
                          const _VerifiedDot(),
                        ],
                      ),
                      const SizedBox(height: AyarSpacing.md),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Flexible(
                            child: RichText(
                              text: TextSpan(
                                style: AyarTheme.title.copyWith(
                                  color: AyarTheme.charcoal,
                                  fontSize: 22,
                                ),
                                children: [
                                  TextSpan(text: priceText),
                                  TextSpan(
                                    text: ' ${widget.currency}',
                                    style: AyarTheme.hint.copyWith(
                                      color: AyarTheme.charcoal.withOpacity(
                                        0.6,
                                      ),
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(width: AyarSpacing.md),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(widget.trend.icon, color: deltaColor),
                              const SizedBox(width: AyarSpacing.xxs),
                              Text(
                                '${isPositive ? '+' : '-'}$deltaValue ${isPositive ? '+' : '-'}$deltaPercent%',
                                style: AyarTheme.body.copyWith(
                                  color: deltaColor,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: AyarSpacing.xs),
                      Text(
                        widget.timestamp,
                        style: AyarTheme.hint.copyWith(
                          fontSize: 12,
                          color: AyarTheme.charcoal.withOpacity(0.6),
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
}

class _SpotIcon extends StatelessWidget {
  const _SpotIcon({this.icon, required this.background});

  final IconData? icon;
  final Color background;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: background.withOpacity(0.15),
        border: Border.all(color: background.withOpacity(0.4)),
      ),
      child: Icon(icon ?? Icons.auto_graph_rounded, color: background),
    );
  }
}

class _TagChip extends StatelessWidget {
  const _TagChip({required this.label, this.icon});

  final String label;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AyarSpacing.sm,
        vertical: AyarSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: AyarTheme.gold.withOpacity(0.08),
        borderRadius: BorderRadius.circular(AyarRadii.sm),
        border: Border.all(color: AyarTheme.gold.withOpacity(0.4)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 12, color: AyarTheme.gold),
            const SizedBox(width: AyarSpacing.xxs),
          ],
          Text(
            label,
            style: AyarTheme.hint.copyWith(
              fontSize: 12,
              color: AyarTheme.charcoal,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _VerifiedDot extends StatelessWidget {
  const _VerifiedDot();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 16,
      height: 16,
      decoration: BoxDecoration(
        color: AyarTheme.success,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 2),
      ),
    );
  }
}
