import 'package:ayar_app/theme/ayar_theme.dart';
import 'package:ayar_app/ui/ayar_material.dart';
import 'package:flutter/material.dart' as material;

Future<void> showApiErrorDialog(
  BuildContext context, {
  String title = 'Something went wrong',
  required String message,
}) {
  return material.showDialog<void>(
    context: context,
    useRootNavigator: true,
    barrierDismissible: true,
    barrierColor: material.Colors.black54,
    builder: (ctx) {
      return material.AlertDialog(
        backgroundColor: AyarTheme.surface,
        shape: material.RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: Text(
          title,
          style: AyarTheme.title.copyWith(color: AyarTheme.textPrimary),
        ),
        content: Text(
          message,
          style: AyarTheme.body.copyWith(color: AyarTheme.textPrimary),
        ),
        actions: [
          material.TextButton(
            onPressed: () => material.Navigator.of(ctx).pop(),
            child: Text(
              'OK',
              style: AyarTheme.body.copyWith(color: AyarTheme.gold),
            ),
          ),
        ],
      );
    },
  );
}
