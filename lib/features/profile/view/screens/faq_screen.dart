import 'package:ayar_app/features/profile/data/profile_static_data.dart';
import 'package:ayar_app/features/profile/view/widgets/profile_components.dart';
import 'package:ayar_app/features/profile/view/widgets/profile_section_scaffold.dart';
import 'package:ayar_app/theme/ayar_theme.dart';
import 'package:ayar_app/ui/ayar_material.dart';

class FaqScreen extends StatelessWidget {
  const FaqScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ProfileSectionScaffold(
      title: 'FAQs',
      icon: Icons.question_answer_outlined,
      child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: ProfileSectionCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (int i = 0; i < kFaqEntries.length; i++) ...[
                _FaqTile(index: i + 1, entry: kFaqEntries[i]),
                if (i != kFaqEntries.length - 1)
                  const Divider(color: Colors.white12, height: 24),
              ],
            ],
          ),
        ),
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
            style: AyarTheme.body.copyWith(color: Colors.white70),
          ),
          const SizedBox(height: 12),
        ],
      ],
    );
  }
}
