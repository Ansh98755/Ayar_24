import 'package:ayar_app/theme/ayar_theme.dart';
import 'package:ayar_app/widgets/ayar_app_bar.dart';
import 'package:ayar_app/ui/ayar_material.dart';

class CollectionSectionScaffold extends StatelessWidget {
  const CollectionSectionScaffold({
    super.key,
    this.title,
    required this.child,
    this.actions = const <Widget>[],
    this.onRefresh,
    this.showBackButton = true,
  });

  final String? title;
  final Widget child;
  final List<Widget> actions;
  final VoidCallback? onRefresh;
  final bool showBackButton;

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
              child: AyarAppBar(onRefresh: onRefresh),
            ),
            if (showBackButton)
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
                    if (title != null) ...[
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          title!,
                          style: AyarTheme.title.copyWith(fontSize: 22),
                        ),
                      ),
                      const SizedBox(width: 8),
                    ] else
                      const Spacer(),
                    ...actions,
                  ],
                ),
              ),
            if (showBackButton) const SizedBox(height: 12),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: child,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
