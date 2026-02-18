import 'package:ayar_app/theme/ayar_theme.dart';
import 'package:ayar_app/features/main_screen/widgets/main_screen_app_bar.dart';
import 'package:ayar_app/features/chat/view/gold_gpt_bottom_sheet.dart';
import 'package:ayar_app/features/collection/view/screens/cart_screen.dart';
import 'package:ayar_app/ui/ayar_material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class CollectionSectionScaffold extends StatelessWidget {
  const CollectionSectionScaffold({
    super.key,
    this.title,
    required this.child,
    this.actions = const <Widget>[],
    this.onRefresh,
    this.showBackButton = true,
    this.onBack,
  });

  final String? title;
  final Widget child;
  final List<Widget> actions;
  final VoidCallback? onRefresh;
  final bool showBackButton;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AyarTheme.charcoal,
      body: SafeArea(
        top: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            MainScreenAppBar(
              onRefresh: onRefresh,
              onGoldTap: () => GoldGptBottomSheet.show(context),
              onCartTap: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const CartScreen()),
              ),
            ),
            if (showBackButton || title != null)
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 12.h),
                child: Row(
                  children: [
                    if (showBackButton)
                      IconButton(
                        onPressed:
                            onBack ?? () => Navigator.of(context).maybePop(),
                        icon: Icon(
                          Icons.arrow_back_ios_new,
                          color: Colors.white,
                          size: 20.w,
                        ),
                        padding: EdgeInsets.zero,
                        constraints: BoxConstraints(),
                      ),
                    if (showBackButton && title != null)
                      SizedBox(width: 8.w),
                    if (title != null)
                      Expanded(
                        child: Text(
                          title!,
                          style: AyarTheme.title.copyWith(fontSize: 24.sp),
                        ),
                      ),
                    ...actions,
                  ],
                ),
              ),
            Expanded(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 20.w),
                child: child,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
