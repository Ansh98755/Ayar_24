import 'package:ayar_app/features/profile/data/profile_static_data.dart';
import 'package:ayar_app/features/profile/view/widgets/profile_components.dart';
import 'package:ayar_app/features/profile/view/widgets/profile_section_scaffold.dart';
import 'package:ayar_app/theme/ayar_theme.dart';
import 'package:flutter/material.dart';

class InfoScreen extends StatelessWidget {
  const InfoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ProfileSectionScaffold(
      title: 'Info',
      icon: Icons.info_outline,
      child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ProfileSectionCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const _SectionHeader(title: 'About Us'),
                  const SizedBox(height: 12),
                  for (final paragraph in kAboutUsParagraphs) ...[
                    Text(
                      paragraph,
                      style: AyarTheme.body.copyWith(color: Colors.white),
                    ),
                    const SizedBox(height: 12),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 18),
            ProfileSectionCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const _SectionHeader(title: 'Terms & Conditions'),
                  const SizedBox(height: 12),
                  for (final section in kTermsSections) ...[
                    Text(
                      section.title,
                      style: AyarTheme.title.copyWith(fontSize: 16),
                    ),
                    const SizedBox(height: 6),
                    for (final paragraph in section.paragraphs) ...[
                      Text(
                        '- $paragraph',
                        style: AyarTheme.body.copyWith(color: Colors.white),
                      ),
                      const SizedBox(height: 8),
                    ],
                    const SizedBox(height: 8),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 18),
            ProfileSectionCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const _SectionHeader(title: 'Frequently Asked Questions'),
                  const SizedBox(height: 12),
                  for (int i = 0; i < kFaqEntries.length; i++) ...[
                    _FaqTile(index: i + 1, entry: kFaqEntries[i]),
                    if (i != kFaqEntries.length - 1)
                      const Divider(color: Colors.white12, height: 24),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            color: Colors.white.withOpacity(0.06),
          ),
          child: const Icon(Icons.star, color: AyarTheme.gold, size: 18),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(title, style: AyarTheme.title.copyWith(fontSize: 18)),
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
