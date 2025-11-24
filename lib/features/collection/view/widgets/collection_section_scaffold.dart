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
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 0),
            child: AyarAppBar(onRefresh: onRefresh),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: child,
            ),
          ),
        ],
      ),
    );
  }
}
