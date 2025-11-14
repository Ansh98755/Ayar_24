import 'package:ayar_app/theme/ayar_theme.dart';
import 'package:flutter/material.dart';

import 'package:ayar_app/widgets/ayar_app_bar.dart';

class ProfileSectionScaffold extends StatelessWidget {
  const ProfileSectionScaffold({
    super.key,
    required this.title,
    required this.child,
    this.onRefresh,
    this.refreshLabel,
    this.countdownSeconds,
  });

  final String title;
  final Widget child;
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
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 0),
              child: Text(
                title,
                style: AyarTheme.title.copyWith(
                  fontSize: 22,
                  color: Colors.white,
                ),
              ),
            ),
            const SizedBox(height: 8),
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

class ProfilePlaceholder extends StatelessWidget {
  const ProfilePlaceholder({super.key, required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.inbox_outlined, size: 56, color: AyarTheme.gold),
          const SizedBox(height: AyarSpacing.md),
          Text(
            message,
            textAlign: TextAlign.center,
            style: AyarTheme.body.copyWith(
              color: Colors.white.withOpacity(0.85),
            ),
          ),
        ],
      ),
    );
  }
}
