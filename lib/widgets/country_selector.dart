import 'package:ayar_app/features/country/controller/country_controller.dart';
import 'package:ayar_app/features/country/model/country.dart';
import 'package:ayar_app/theme/ayar_theme.dart';
import 'package:ayar_app/ui/ayar_material.dart';
import 'package:ayar_app/widgets/flag_prefix.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class CountrySelector extends ConsumerWidget {
  const CountrySelector({
    super.key,
    this.enableSelection = true,
    this.showDialCode = true,
  });

  final bool enableSelection;
  final bool showDialCode;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final countryState = ref.watch(countryControllerProvider);
    final selected = countryState.selected;
    return FlagPrefix(
      dialCode: selected.displayDialCode,
      isoCode: selected.iso,
      loading: countryState.loading,
      onTap:
          enableSelection ? () => _openPicker(context, ref) : null,
      showDialCode: showDialCode,
    );
  }

  Future<void> _openPicker(
    BuildContext context,
    WidgetRef ref,
  ) async {
    final selected = await showModalBottomSheet<Country>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        final bottomInset = MediaQuery.of(ctx).viewInsets.bottom;
        final maxHeight = MediaQuery.of(ctx).size.height * 0.6;
        return Consumer(
          builder: (ctx, ref, _) {
            final state = ref.watch(countryControllerProvider);
            return Container(
              decoration: const BoxDecoration(
                color: AyarTheme.charcoal,
                borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
              ),
              padding: EdgeInsets.fromLTRB(16, 12, 16, 16 + bottomInset),
              child: SafeArea(
                top: false,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 46,
                        height: 4,
                        decoration: BoxDecoration(
                          color: AyarTheme.textSecondary.withOpacity(0.4),
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Text(
                          'Select Country',
                          style: AyarTheme.title.copyWith(fontSize: 18),
                        ),
                        const Spacer(),
                        IconButton(
                          onPressed:
                              state.loading
                                  ? null
                                  : () => ref
                                      .read(countryControllerProvider.notifier)
                                      .refresh(),
                          icon: const Icon(
                            Icons.refresh,
                            color: AyarTheme.textSecondary,
                          ),
                          tooltip: 'Refresh',
                        ),
                      ],
                    ),
                    if (state.errorMessage != null) ...[
                      const SizedBox(height: 6),
                      Text(
                        state.errorMessage!,
                        style: AyarTheme.hint.copyWith(color: AyarTheme.warning),
                      ),
                    ],
                    const SizedBox(height: 8),
                    if (state.loading && state.countries.isEmpty)
                      const Center(
                        child: Padding(
                          padding: EdgeInsets.symmetric(vertical: 18),
                          child: CircularProgressIndicator(color: AyarTheme.gold),
                        ),
                      )
                    else if (state.countries.isEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        child: Text(
                          'No countries available.',
                          style: AyarTheme.body.copyWith(
                            color: AyarTheme.textSecondary,
                          ),
                        ),
                      )
                    else
                      ConstrainedBox(
                        constraints: BoxConstraints(maxHeight: maxHeight),
                        child: ListView.separated(
                          shrinkWrap: true,
                          itemCount: state.countries.length,
                          separatorBuilder: (_, __) =>
                              const Divider(color: Colors.white12, height: 1),
                          itemBuilder: (ctx, index) {
                            final country = state.countries[index];
                            final isSelected = country.id == state.selected.id;
                            return ListTile(
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 4,
                                vertical: 2,
                              ),
                              leading: _CountryFlag(iso: country.iso),
                              title: Text(
                                country.name,
                                style: AyarTheme.body.copyWith(
                                  color: AyarTheme.textPrimary,
                                ),
                              ),
                              subtitle: Text(
                                country.displayDialCode,
                                style: AyarTheme.hint,
                              ),
                              trailing: isSelected
                                  ? const Icon(Icons.check, color: AyarTheme.gold)
                                  : null,
                              onTap: () => Navigator.of(ctx).pop(country),
                            );
                          },
                        ),
                      ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );

    if (selected != null && context.mounted) {
      await ref.read(countryControllerProvider.notifier).select(selected);
    }
  }
}

class _CountryFlag extends StatelessWidget {
  const _CountryFlag({required this.iso});

  final String iso;

  @override
  Widget build(BuildContext context) {
    final emoji = _isoToEmoji(iso);
    return CircleAvatar(
      radius: 16,
      backgroundColor: AyarTheme.surface,
      child: Text(
        emoji ?? iso.toUpperCase(),
        style: AyarTheme.body.copyWith(fontSize: emoji == null ? 10 : 18),
      ),
    );
  }
}

String? _isoToEmoji(String isoCode) {
  final upper = isoCode.toUpperCase();
  if (upper.length != 2) return null;
  final first = upper.codeUnitAt(0);
  final second = upper.codeUnitAt(1);
  const base = 0x1F1E6;
  if (!_isUpperAlpha(first) || !_isUpperAlpha(second)) return null;
  return String.fromCharCodes([
    base + first - 0x41,
    base + second - 0x41,
  ]);
}

bool _isUpperAlpha(int code) => code >= 0x41 && code <= 0x5A;
