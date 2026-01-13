import 'package:ayar_app/features/profile/controller/faq_controller.dart';
import 'package:ayar_app/features/profile/data/faq_models.dart';
import 'package:ayar_app/features/profile/view/widgets/profile_section_scaffold.dart';
import 'package:ayar_app/theme/ayar_theme.dart';
import 'package:ayar_app/ui/ayar_material.dart';
import 'package:ayar_app/widgets/ayar_button.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class FaqScreen extends ConsumerStatefulWidget {
  const FaqScreen({super.key});

  @override
  ConsumerState<FaqScreen> createState() => _FaqScreenState();
}

class _FaqScreenState extends ConsumerState<FaqScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(faqControllerProvider.notifier).load();
    });
  }

  Future<void> _reload() {
    return ref.read(faqControllerProvider.notifier).load(force: true);
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(faqControllerProvider);

    return ProfileSectionScaffold(
      title: 'FAQs',
      iconAssetPath: 'assets/icons/profile/FAQ.png',
      onRefresh: _reload,
      child: RefreshIndicator(
        color: AyarTheme.gold,
        onRefresh: _reload,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(
            parent: BouncingScrollPhysics(),
          ),
          padding: EdgeInsets.only(bottom: 32.h), // Responsive padding
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Section title
              Text(
                'Frequently Asked Questions',
                style: AyarTheme.title.copyWith(fontSize: 20.sp), // Increased from 18 to 20.sp
              ),
              SizedBox(height: 16.h), // Responsive spacing
              // Content
              _buildContent(state),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildContent(FaqState state) {
    if (state.loading && state.items.isEmpty) {
      return Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(vertical: 60.h), // Responsive padding
        decoration: BoxDecoration(
          color: AyarTheme.surface,
          borderRadius: BorderRadius.circular(16.r), // Responsive border radius
          border: Border.all(color: Colors.white.withOpacity(0.05)),
        ),
        child: const Center(
          child: CircularProgressIndicator(color: AyarTheme.gold),
        ),
      );
    }

    if (state.error != null && state.items.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: AyarTheme.surface,
          borderRadius: BorderRadius.circular(16.r), // Responsive border radius
          border: Border.all(color: Colors.white.withOpacity(0.05)),
        ),
        child: Column(
          children: [
            Icon(Icons.error_outline, color: AyarTheme.danger, size: 48.w), // Responsive icon size
            SizedBox(height: 12.h), // Responsive spacing
            Text(
              'Unable to load FAQs',
              style: AyarTheme.title.copyWith(fontSize: 20.sp), // Increased from 18 to 20.sp
            ),
            SizedBox(height: 6.h), // Responsive spacing
            Text(
              state.error!,
              style: AyarTheme.body.copyWith(color: Colors.white70),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 16.h), // Responsive spacing
            AyarButton(
              label: 'Retry',
              expanded: false,
              onPressed: _reload,
            ),
          ],
        ),
      );
    }

    final items = state.items;
    if (items.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: AyarTheme.surface,
          borderRadius: BorderRadius.circular(16.r), // Responsive border radius
          border: Border.all(color: Colors.white.withOpacity(0.05)),
        ),
        child: Column(
          children: [
            Icon(Icons.help_outline, color: AyarTheme.gold.withOpacity(0.5), size: 48.w), // Responsive icon size
            SizedBox(height: 12.h), // Responsive spacing
            Text(
              'No FAQs Found',
              style: AyarTheme.title.copyWith(fontSize: 20.sp), // Increased from 18 to 20.sp
            ),
            SizedBox(height: 6.h), // Responsive spacing
            Text(
              'No questions were returned from the server.',
              style: AyarTheme.body.copyWith(color: Colors.white54),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }

    return Container(
      decoration: BoxDecoration(
        color: AyarTheme.surface,
        borderRadius: BorderRadius.circular(16.r), // Responsive border radius
        border: Border.all(color: Colors.white.withOpacity(0.05)),
      ),
      child: Column(
        children: [
          for (int i = 0; i < items.length; i++) ...[
            _FaqTile(index: i + 1, entry: items[i]),
            if (i != items.length - 1)
              Divider(
                color: Colors.white.withOpacity(0.05),
                height: 1,
                indent: 16,
                endIndent: 16,
              ),
          ],
        ],
      ),
    );
  }
}

class _FaqTile extends StatefulWidget {
  const _FaqTile({required this.index, required this.entry});

  final int index;
  final FaqEntry entry;

  @override
  State<_FaqTile> createState() => _FaqTileState();
}

class _FaqTileState extends State<_FaqTile> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => setState(() => _expanded = !_expanded),
      child: Padding(
        padding: EdgeInsets.all(16.w), // Responsive padding
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 28.w, // Responsive width
                  height: 28.h, // Responsive height
                  decoration: BoxDecoration(
                    color: AyarTheme.gold.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(8.r), // Responsive border radius
                  ),
                  child: Center(
                    child: Text(
                      '${widget.index}',
                      style: AyarTheme.body.copyWith(
                        color: AyarTheme.gold,
                        fontWeight: FontWeight.w600,
                        fontSize: 16.sp, // Increased from 14 to 16.sp
                      ),
                    ),
                  ),
                ),
                SizedBox(width: 12.w), // Responsive spacing
                Expanded(
                  child: Text(
                    widget.entry.question,
                    translate: false,
                    style: AyarTheme.body.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                SizedBox(width: 8.w), // Responsive spacing
                Icon(
                  _expanded
                      ? Icons.keyboard_arrow_up
                      : Icons.keyboard_arrow_down,
                  color: Colors.white54,
                  size: 24.w, // Responsive icon size
                ),
              ],
            ),
            if (_expanded) ...[
              SizedBox(height: 12.h), // Responsive spacing
              Padding(
                padding: EdgeInsets.only(left: 40.w), // Responsive padding
                child: Text(
                  widget.entry.answer,
                  translate: false,
                  style: AyarTheme.body.copyWith(
                    color: Colors.white70,
                    height: 1.5,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
