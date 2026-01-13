import 'package:ayar_app/theme/ayar_theme.dart';
import 'package:ayar_app/ui/ayar_material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class OtpBoxes extends StatefulWidget {
  const OtpBoxes({
    super.key,
    required this.onCompleted,
    this.onChanged,
    this.length = 6,
    this.controller,
    this.focusNode,
    this.activeBorderColor,
    this.inactiveBorderColor,
  });

  final ValueChanged<String> onCompleted;
  final ValueChanged<String>? onChanged;
  final int length;
  final TextEditingController? controller;
  final FocusNode? focusNode;
  final Color? activeBorderColor;
  final Color? inactiveBorderColor;

  @override
  State<OtpBoxes> createState() => _OtpBoxesState();
}

class _OtpBoxesState extends State<OtpBoxes>
    with SingleTickerProviderStateMixin {
  late final TextEditingController _controller;
  late final FocusNode _focusNode;
  late final AnimationController _pulseController;
  bool _ownsController = false;
  bool _ownsFocusNode = false;

  @override
  void initState() {
    super.initState();
    _controller = widget.controller ?? TextEditingController();
    _focusNode = widget.focusNode ?? FocusNode();
    _ownsController = widget.controller == null;
    _ownsFocusNode = widget.focusNode == null;
    _controller.addListener(_handleTextChanged);
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 140),
    );
  }

  @override
  void dispose() {
    _controller.removeListener(_handleTextChanged);
    if (_ownsController) {
      _controller.dispose();
    }
    if (_ownsFocusNode) {
      _focusNode.dispose();
    }
    _pulseController.dispose();
    super.dispose();
  }

  void _handleTextChanged() {
    final value = _controller.text;
    if (value.length > widget.length) {
      _controller.text = value.substring(0, widget.length);
      _controller.selection = TextSelection.collapsed(offset: widget.length);
    }
    widget.onChanged?.call(_controller.text);
    if (_focusNode.hasFocus) {
      _pulseController.forward(from: 0);
    }
    if (_controller.text.length == widget.length) {
      widget.onCompleted(_controller.text);
    }
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        const spacing = 8.0;
        const minSize = 36.0;
        const maxSize = 54.0;
        final hasBoundedWidth =
            constraints.maxWidth.isFinite && constraints.maxWidth > 0;
        double boxSize = maxSize;
        if (hasBoundedWidth) {
          final totalSpacing = spacing * (widget.length - 1);
          final available = constraints.maxWidth - totalSpacing;
          if (available > 0) {
            boxSize = (available / widget.length).clamp(minSize, maxSize);
          } else {
            boxSize = minSize;
          }
        }

        return GestureDetector(
          behavior: HitTestBehavior.translucent,
          onTap: () => _focusNode.requestFocus(),
          child: Stack(
            alignment: Alignment.center,
            children: [
              SizedBox(
                width: hasBoundedWidth ? constraints.maxWidth : null,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(
                    widget.length,
                    (index) => Padding(
                      padding: EdgeInsets.only(
                        right: index == widget.length - 1 ? 0 : spacing,
                      ),
                      child: _AnimatedDigitBox(
                        dimension: boxSize,
                        digit:
                            index < _controller.text.length
                                ? _controller.text[index]
                                : '',
                        highlighted:
                            _focusNode.hasFocus &&
                            _controller.text.length == index,
                        pulse: _pulseController,
                        activeBorderColor:
                            widget.activeBorderColor ?? AyarTheme.gold,
                        inactiveBorderColor:
                            widget.inactiveBorderColor ??
                            AyarTheme.outline.withOpacity(
                              index < _controller.text.length ? 0.6 : 0.35,
                            ),
                      ),
                    ),
                  ),
                ),
              ),
              SizedBox(
                height: 0,
                width: 0,
                child: TextField(
                  focusNode: _focusNode,
                  controller: _controller,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  autofocus: true,
                  decoration: const InputDecoration(border: InputBorder.none),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _AnimatedDigitBox extends StatelessWidget {
  const _AnimatedDigitBox({
    required this.dimension,
    required this.digit,
    required this.highlighted,
    required this.pulse,
    required this.activeBorderColor,
    required this.inactiveBorderColor,
  });

  final double dimension;
  final String digit;
  final bool highlighted;
  final AnimationController pulse;
  final Color activeBorderColor;
  final Color inactiveBorderColor;

  @override
  Widget build(BuildContext context) {
    final curved = CurvedAnimation(parent: pulse, curve: Curves.easeOutBack);
    return AnimatedBuilder(
      animation: curved,
      builder: (context, child) {
        final scale =
            highlighted ? 1.0 + curved.value * 0.05 : 1.0 + curved.value * 0.02;
        return Transform.scale(
          scale: scale,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            height: dimension,
            width: dimension,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AyarTheme.charcoal,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color:
                    highlighted
                        ? activeBorderColor
                        : inactiveBorderColor,
                width: highlighted ? 2 : 1,
              ),
            ),
            child: Text(
              digit,
              style: AyarTheme.title.copyWith(fontSize: 24.sp), // Increased from 20 to 24.sp for better visibility
            ),
          ),
        );
      },
    );
  }
}
