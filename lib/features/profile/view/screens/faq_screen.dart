import 'package:ayar_app/features/profile/controller/faq_controller.dart';
import 'package:ayar_app/features/profile/data/faq_models.dart';
import 'package:ayar_app/features/profile/view/widgets/profile_components.dart';
import 'package:ayar_app/features/profile/view/widgets/profile_section_scaffold.dart';
import 'package:ayar_app/theme/ayar_theme.dart';
import 'package:ayar_app/ui/ayar_material.dart';
import 'package:ayar_app/widgets/ayar_button.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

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
      icon: Icons.question_answer_outlined,
      onRefresh: _reload,
      refreshLabel: 'Refresh FAQs in 00 Secs',
      countdownSeconds: 0,
      child: RefreshIndicator(
        color: AyarTheme.gold,
        onRefresh: _reload,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(
            parent: BouncingScrollPhysics(),
          ),
          child: ProfileSectionCard(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              child: _buildContent(state),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildContent(FaqState state) {
    if (state.loading && state.items.isEmpty) {
      return SizedBox(
        width: double.infinity,
        height: 140,
        child: Center(child: CircularProgressIndicator(color: AyarTheme.gold)),
      );
    }

    if (state.error != null && state.items.isEmpty) {
      return _FaqError(message: state.error!, onRetry: _reload);
    }

    final items = state.items;
    if (items.isEmpty) {
      return const ProfileEmptyState(
        title: 'No FAQs found',
        message: 'No questions were returned from the server.',
      );
    }

    return Column(
      key: const ValueKey('faq_list'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (int i = 0; i < items.length; i++) ...[
          _FaqTile(index: i + 1, entry: items[i]),
          if (i != items.length - 1)
            const Divider(color: Colors.white12, height: 24),
        ],
      ],
    );
  }
}

class _FaqError extends StatelessWidget {
  const _FaqError({required this.message, required this.onRetry});

  final String message;
  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) {
    return Column(
      key: const ValueKey('faq_error'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Unable to load FAQs',
          style: AyarTheme.title.copyWith(fontSize: 18),
        ),
        const SizedBox(height: 6),
        Text(message, style: AyarTheme.body.copyWith(color: Colors.white70)),
        const SizedBox(height: 16),
        AyarButton(
          label: 'Retry',
          expanded: false,
          onPressed: () {
            onRetry();
          },
        ),
      ],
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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        InkWell(
          onTap: () => setState(() => _expanded = !_expanded),
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Row(
              children: [
                Text(
                  '${widget.index}.',
                  style: AyarTheme.title.copyWith(fontSize: 16),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    widget.entry.question,
                    translate: false,
                    style: AyarTheme.body.copyWith(color: Colors.white),
                  ),
                ),
                Icon(
                  _expanded
                      ? Icons.keyboard_arrow_up
                      : Icons.keyboard_arrow_right,
                  color: Colors.white54,
                ),
              ],
            ),
          ),
        ),
        if (_expanded) ...[
          const SizedBox(height: 6),
          Text(
            widget.entry.answer,
            translate: false,
            style: AyarTheme.body.copyWith(color: Colors.white70),
          ),
          const SizedBox(height: 12),
        ],
      ],
    );
  }
}
