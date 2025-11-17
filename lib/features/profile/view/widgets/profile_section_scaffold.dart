import 'package:ayar_app/theme/ayar_theme.dart';
import 'package:ayar_app/ui/ayar_material.dart';

import 'package:ayar_app/widgets/ayar_app_bar.dart';

import 'profile_section_header.dart';

class ProfileSectionScaffold extends StatelessWidget {
  const ProfileSectionScaffold({
    super.key,
    required this.title,
    required this.icon,
    required this.child,
    this.onRefresh,
    this.refreshLabel,
    this.countdownSeconds,
    this.actions = const <Widget>[],
  });

  final String title;
  final IconData icon;
  final Widget child;
  final VoidCallback? onRefresh;
  final String? refreshLabel;
  final int? countdownSeconds;
  final List<Widget> actions;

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
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 0),
              child: ProfileSectionHeader(
                icon: icon,
                title: title,
                actions: actions,
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: child,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
