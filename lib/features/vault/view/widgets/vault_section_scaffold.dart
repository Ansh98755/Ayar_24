import 'package:ayar_app/theme/ayar_theme.dart';
import 'package:ayar_app/widgets/ayar_app_bar.dart';
import 'package:ayar_app/ui/ayar_material.dart';

class VaultSectionScaffold extends StatelessWidget {
  const VaultSectionScaffold({
    super.key,
    required this.title,
    required this.children,
    this.headerAction,
    this.onRefresh,
    this.refreshLabel,
    this.countdownSeconds,
  });

  final String title;
  final List<Widget> children;
  final Widget? headerAction;
  final VoidCallback? onRefresh;
  final String? refreshLabel;
  final int? countdownSeconds;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AyarTheme.charcoal,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: AyarAppBar(
                onRefresh: onRefresh,
                refreshLabel: refreshLabel ?? 'Refreshed Prices in 15 Secs',
                countdownSeconds: countdownSeconds,
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.of(context).maybePop(),
                    icon: const Icon(
                      Icons.arrow_back_ios_new,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      title,
                      style: AyarTheme.title.copyWith(fontSize: 22),
                    ),
                  ),
                  if (headerAction != null) ...[
                    const SizedBox(width: 12),
                    headerAction!,
                  ],
                ],
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: children,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class VaultHeaderActionButton extends StatelessWidget {
  const VaultHeaderActionButton({super.key, required this.label, this.onTap});

  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: onTap,
      style: TextButton.styleFrom(
        backgroundColor: AyarTheme.gold,
        foregroundColor: AyarTheme.charcoal,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      child: Text(
        label,
        style: AyarTheme.body.copyWith(
          color: AyarTheme.charcoal,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
