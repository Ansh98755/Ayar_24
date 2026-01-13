import 'package:ayar_app/theme/ayar_theme.dart';
import 'package:ayar_app/ui/ayar_material.dart' hide Text;
import 'package:ayar_app/widgets/ayar_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class ProductFilterBottomSheet extends StatefulWidget {
  const ProductFilterBottomSheet({
    super.key,
    this.initialPriceRange,
    this.initialWeightRange,
    this.initialDateSort,
    this.initialPriceSort,
    this.initialWeightSort,
    this.priceMin = 0.0,
    this.priceMax = 10000.0,
    this.weightMin = 0.0,
    this.weightMax = 1000.0,
    this.onApply,
  });

  final RangeValues? initialPriceRange;
  final RangeValues? initialWeightRange;
  final DateSortOption? initialDateSort;
  final PriceSortOption? initialPriceSort;
  final WeightSortOption? initialWeightSort;
  final double priceMin;
  final double priceMax;
  final double weightMin;
  final double weightMax;
  final Function(ProductFilterData)? onApply;

  static Future<ProductFilterData?> show(
    BuildContext context, {
    RangeValues? initialPriceRange,
    RangeValues? initialWeightRange,
    DateSortOption? initialDateSort,
    PriceSortOption? initialPriceSort,
    WeightSortOption? initialWeightSort,
    double priceMin = 0.0,
    double priceMax = 10000.0,
    double weightMin = 0.0,
    double weightMax = 1000.0,
  }) async {
    ProductFilterData? result;
    await showModalBottomSheet<ProductFilterData?>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => ProductFilterBottomSheet(
        initialPriceRange: initialPriceRange,
        initialWeightRange: initialWeightRange,
        initialDateSort: initialDateSort,
        initialPriceSort: initialPriceSort,
        initialWeightSort: initialWeightSort,
        priceMin: priceMin,
        priceMax: priceMax,
        weightMin: weightMin,
        weightMax: weightMax,
        onApply: (data) {
          result = data;
          Navigator.of(context).pop(data);
        },
      ),
    );
    return result;
  }

  @override
  State<ProductFilterBottomSheet> createState() =>
      _ProductFilterBottomSheetState();
}

class _ProductFilterBottomSheetState extends State<ProductFilterBottomSheet> {
  late RangeValues _priceRange;
  late RangeValues _weightRange;
  DateSortOption? _dateSort;
  PriceSortOption? _priceSort;
  WeightSortOption? _weightSort;

  late TextEditingController _priceMinController;
  late TextEditingController _priceMaxController;
  late TextEditingController _weightMinController;
  late TextEditingController _weightMaxController;

  @override
  void initState() {
    super.initState();
    _priceRange = widget.initialPriceRange ??
        RangeValues(widget.priceMin, widget.priceMax);
    _weightRange = widget.initialWeightRange ??
        RangeValues(widget.weightMin, widget.weightMax);
    _dateSort = widget.initialDateSort;
    _priceSort = widget.initialPriceSort;
    _weightSort = widget.initialWeightSort;

    _priceMinController = TextEditingController(
      text: _priceRange.start.toStringAsFixed(3),
    );
    _priceMaxController = TextEditingController(
      text: _priceRange.end.toStringAsFixed(3),
    );
    _weightMinController = TextEditingController(
      text: _weightRange.start.toStringAsFixed(3),
    );
    _weightMaxController = TextEditingController(
      text: _weightRange.end.toStringAsFixed(3),
    );
  }

  @override
  void dispose() {
    _priceMinController.dispose();
    _priceMaxController.dispose();
    _weightMinController.dispose();
    _weightMaxController.dispose();
    super.dispose();
  }

  void _updatePriceRange(RangeValues values) {
    setState(() {
      _priceRange = values;
      _priceMinController.text = values.start.toStringAsFixed(3);
      _priceMaxController.text = values.end.toStringAsFixed(3);
    });
  }

  void _updateWeightRange(RangeValues values) {
    setState(() {
      _weightRange = values;
      _weightMinController.text = values.start.toStringAsFixed(3);
      _weightMaxController.text = values.end.toStringAsFixed(3);
    });
  }

  void _onPriceMinChanged(String value) {
    final numValue = double.tryParse(value) ?? _priceRange.start;
    if (numValue >= 0 && numValue <= _priceRange.end) {
      _updatePriceRange(RangeValues(numValue, _priceRange.end));
    }
  }

  void _onPriceMaxChanged(String value) {
    final numValue = double.tryParse(value) ?? _priceRange.end;
    if (numValue >= _priceRange.start) {
      _updatePriceRange(RangeValues(_priceRange.start, numValue));
    }
  }

  void _onWeightMinChanged(String value) {
    final numValue = double.tryParse(value) ?? _weightRange.start;
    if (numValue >= 0 && numValue <= _weightRange.end) {
      _updateWeightRange(RangeValues(numValue, _weightRange.end));
    }
  }

  void _onWeightMaxChanged(String value) {
    final numValue = double.tryParse(value) ?? _weightRange.end;
    if (numValue >= _weightRange.start) {
      _updateWeightRange(RangeValues(_weightRange.start, numValue));
    }
  }

  void _onApply() {
    widget.onApply?.call(
      ProductFilterData(
        priceRange: _priceRange,
        weightRange: _weightRange,
        dateSort: _dateSort,
        priceSort: _priceSort,
        weightSort: _weightSort,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AyarTheme.charcoal,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
      ),
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                LayoutBuilder(
                  builder: (context, constraints) {
                    return Container(
                      height: 1,
                      width: constraints.maxWidth,
                      color: AyarTheme.gold,
                    );
                  },
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Text(
                      'Filter & Sort',
                      style: AyarTheme.title.copyWith(
                        fontSize: 24,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                    const Spacer(),
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: Container(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white70, width: 1.2),
                        ),
                        padding: const EdgeInsets.all(6),
                        child: const Icon(
                          Icons.close,
                          color: Colors.white70,
                          size: 16,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 16),
            Flexible(
              child: NotificationListener<ScrollNotification>(
                onNotification: (notification) {
                  // Allow scrolling but don't interfere with slider gestures
                  return false;
                },
                child: SingleChildScrollView(
                  physics: const ClampingScrollPhysics(),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                    // Filter Section
                    Text(
                      'Filter',
                      style: AyarTheme.body.copyWith(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: Colors.white70,
                      ),
                    ),
                    const SizedBox(height: 16),
                    // Price Filter
                    _RangeFilterSection(
                      label: 'Price (KWD)',
                      range: _priceRange,
                      minController: _priceMinController,
                      maxController: _priceMaxController,
                      onRangeChanged: _updatePriceRange,
                      onMinChanged: _onPriceMinChanged,
                      onMaxChanged: _onPriceMaxChanged,
                      min: widget.priceMin,
                      max: widget.priceMax,
                    ),
                    const SizedBox(height: 16),
                    // Weight Filter
                    _RangeFilterSection(
                      label: 'Weight (gm)',
                      range: _weightRange,
                      minController: _weightMinController,
                      maxController: _weightMaxController,
                      onRangeChanged: _updateWeightRange,
                      onMinChanged: _onWeightMinChanged,
                      onMaxChanged: _onWeightMaxChanged,
                      min: widget.weightMin,
                      max: widget.weightMax,
                    ),
                    const SizedBox(height: 24),
                    // Sort Section
                    Text(
                      'Sort',
                      style: AyarTheme.body.copyWith(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: Colors.white70,
                      ),
                    ),
                    const SizedBox(height: 16),
                    // Date Sort
                    _SortSection(
                      label: 'Date',
                      options: [
                        SortOption(
                          label: 'Newest First',
                          value: DateSortOption.newestFirst,
                          selected: _dateSort == DateSortOption.newestFirst,
                          onTap: () => setState(() {
                            _dateSort = DateSortOption.newestFirst;
                          }),
                        ),
                        SortOption(
                          label: 'Oldest First',
                          value: DateSortOption.oldestFirst,
                          selected: _dateSort == DateSortOption.oldestFirst,
                          onTap: () => setState(() {
                            _dateSort = DateSortOption.oldestFirst;
                          }),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    // Price Sort
                    _SortSection(
                      label: 'Price',
                      options: [
                        SortOption(
                          label: 'High to Low',
                          value: PriceSortOption.highToLow,
                          selected: _priceSort == PriceSortOption.highToLow,
                          onTap: () => setState(() {
                            _priceSort = PriceSortOption.highToLow;
                          }),
                        ),
                        SortOption(
                          label: 'Low to High',
                          value: PriceSortOption.lowToHigh,
                          selected: _priceSort == PriceSortOption.lowToHigh,
                          onTap: () => setState(() {
                            _priceSort = PriceSortOption.lowToHigh;
                          }),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    // Weight Sort
                    _SortSection(
                      label: 'Weight',
                      options: [
                        SortOption(
                          label: 'High to Low',
                          value: WeightSortOption.highToLow,
                          selected: _weightSort == WeightSortOption.highToLow,
                          onTap: () => setState(() {
                            _weightSort = WeightSortOption.highToLow;
                          }),
                        ),
                        SortOption(
                          label: 'Low to High',
                          value: WeightSortOption.lowToHigh,
                          selected: _weightSort == WeightSortOption.lowToHigh,
                          onTap: () => setState(() {
                            _weightSort = WeightSortOption.lowToHigh;
                          }),
                        ),
                      ],
                    ),
                  ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            // Apply Button
            SizedBox(
              width: double.infinity,
              height: 48,
              child: AyarButton(
                label: 'Apply',
                onPressed: _onApply,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RangeFilterSection extends StatelessWidget {
  const _RangeFilterSection({
    required this.label,
    required this.range,
    required this.minController,
    required this.maxController,
    required this.onRangeChanged,
    required this.onMinChanged,
    required this.onMaxChanged,
    required this.min,
    required this.max,
  });

  final String label;
  final RangeValues range;
  final TextEditingController minController;
  final TextEditingController maxController;
  final ValueChanged<RangeValues> onRangeChanged;
  final ValueChanged<String> onMinChanged;
  final ValueChanged<String> onMaxChanged;
  final double min;
  final double max;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AyarTheme.body.copyWith(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 12),
        RangeSlider(
          values: range,
          min: min,
          max: max,
          divisions: (max - min).abs() > 0.01 ? 100 : null,
          activeColor: AyarTheme.gold,
          inactiveColor: Colors.white.withOpacity(0.2),
          onChanged: onRangeChanged,
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: const Color(0xFF2F2C31),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: TextField(
                  controller: minController,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  style: AyarTheme.body.copyWith(
                    fontSize: 18.sp, // Increased from 14 to 18.sp for better visibility
                    color: Colors.white,
                  ),
                  decoration: InputDecoration(
                    hintText: '0.000',
                    hintStyle: AyarTheme.body.copyWith(
                      fontSize: 18.sp, // Increased from 14 to 18.sp for better visibility
                      color: Colors.white.withOpacity(0.5),
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                  ),
                  onChanged: onMinChanged,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: const Color(0xFF2F2C31),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: TextField(
                  controller: maxController,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  style: AyarTheme.body.copyWith(
                    fontSize: 18.sp, // Increased from 14 to 18.sp for better visibility
                    color: Colors.white,
                  ),
                  decoration: InputDecoration(
                    hintText: '0.000',
                    hintStyle: AyarTheme.body.copyWith(
                      fontSize: 18.sp, // Increased from 14 to 18.sp for better visibility
                      color: Colors.white.withOpacity(0.5),
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                  ),
                  onChanged: onMaxChanged,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _SortSection extends StatelessWidget {
  const _SortSection({
    required this.label,
    required this.options,
  });

  final String label;
  final List<SortOption> options;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AyarTheme.body.copyWith(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _SortOptionButton(
                label: options[0].label,
                selected: options[0].selected,
                onTap: options[0].onTap,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _SortOptionButton(
                label: options[1].label,
                selected: options[1].selected,
                onTap: options[1].onTap,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _SortOptionButton extends StatelessWidget {
  const _SortOptionButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 20,
            height: 20,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: selected ? AyarTheme.gold : Colors.white70,
                width: 1.5,
              ),
            ),
            child: selected
                ? Center(
                    child: Container(
                      width: 10,
                      height: 10,
                      decoration: const BoxDecoration(
                        color: AyarTheme.gold,
                        shape: BoxShape.circle,
                      ),
                    ),
                  )
                : null,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              label,
              style: AyarTheme.body.copyWith(
                fontSize: 18.sp, // Increased from 14 to 18.sp for better visibility
                color: Colors.white,
                fontWeight: selected ? FontWeight.w500 : FontWeight.w400,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// Enums and Data Classes
enum DateSortOption { newestFirst, oldestFirst }

enum PriceSortOption { highToLow, lowToHigh }

enum WeightSortOption { highToLow, lowToHigh }

class SortOption {
  const SortOption({
    required this.label,
    required this.value,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final dynamic value;
  final bool selected;
  final VoidCallback onTap;
}

class ProductFilterData {
  const ProductFilterData({
    required this.priceRange,
    required this.weightRange,
    this.dateSort,
    this.priceSort,
    this.weightSort,
  });

  final RangeValues priceRange;
  final RangeValues weightRange;
  final DateSortOption? dateSort;
  final PriceSortOption? priceSort;
  final WeightSortOption? weightSort;
}
