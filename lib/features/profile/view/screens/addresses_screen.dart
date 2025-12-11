import 'package:ayar_app/core/providers/app_router_provider.dart';
import 'package:ayar_app/features/profile/controller/address_controller.dart';
import 'package:ayar_app/features/profile/data/address_models.dart';
import 'package:ayar_app/features/profile/view/widgets/address_bottom_sheet.dart';
import 'package:ayar_app/features/profile/view/widgets/profile_components.dart';
import 'package:ayar_app/features/profile/view/widgets/profile_section_header.dart';
import 'package:ayar_app/features/profile/view/widgets/profile_section_scaffold.dart';
import 'package:ayar_app/theme/ayar_theme.dart';
import 'package:ayar_app/ui/ayar_material.dart';
import 'package:ayar_app/widgets/ayar_button.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class AddressesScreen extends ConsumerStatefulWidget {
  const AddressesScreen({super.key});

  @override
  ConsumerState<AddressesScreen> createState() => _AddressesScreenState();
}

class _AddressesScreenState extends ConsumerState<AddressesScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref.read(addressControllerProvider.notifier).load();
    });
  }

  @override
  Widget build(BuildContext context) {
    final addressState = ref.watch(addressControllerProvider);
    final loading = addressState.loading && addressState.items.isEmpty;
    final saving = addressState.saving;
    final items = addressState.items;

    return ProfileSectionScaffold(
      title: 'Addresses',
      icon: Icons.location_on_outlined,
      actions: [
        ProfileCircleButton(
          icon: Icons.add_location_alt_outlined,
          tooltip: 'Add Address',
          onTap: () => _openSheet(),
        ),
      ],
      child: RefreshIndicator(
        color: AyarTheme.gold,
        onRefresh: () => ref.read(addressControllerProvider.notifier).load(
              force: true,
            ),
        child: Builder(
          builder: (context) {
            if (loading) {
              return const Center(
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: 48),
                  child: CircularProgressIndicator(color: AyarTheme.gold),
                ),
              );
            }
            if (addressState.requiresAuth) {
              return _AddressLoginPrompt(onLogin: _openLoginSheet);
            }
            if (addressState.error != null && items.isEmpty) {
              return _AddressError(
                message: addressState.error!,
                onRetry: () => ref
                    .read(addressControllerProvider.notifier)
                    .load(force: true),
              );
            }
            if (items.isEmpty) {
              return _AddressEmptyState(onAdd: _openSheet);
            }
            return ListView.separated(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.only(bottom: 32),
              itemBuilder: (context, index) {
                final address = items[index];
                return ProfileSectionCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              address.displayName,
                              style: AyarTheme.title.copyWith(fontSize: 16),
                            ),
                          ),
                          if (addressState.saving)
                            const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      _AddressLine(label: 'Phone', value: address.displayPhone),
                      if (address.email?.isNotEmpty == true) ...[
                        const SizedBox(height: 6),
                        _AddressLine(label: 'Email', value: address.email!),
                      ],
                      const SizedBox(height: 12),
                      for (final line in address.displayLines) ...[
                        Text(
                          line,
                          style: AyarTheme.body.copyWith(color: Colors.white),
                        ),
                        const SizedBox(height: 4),
                      ],
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          _AddressButton(
                            label: 'Edit',
                            onTap: () => _openSheet(address: address),
                          ),
                          const Spacer(),
                          _AddressButton(
                            label: 'Remove Address',
                            filled: false,
                            onTap:
                                saving
                                    ? null
                                    : () => _deleteAddress(address.id),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
              separatorBuilder: (_, __) => const SizedBox(height: 18),
              itemCount: items.length,
            );
          },
        ),
      ),
    );
  }

  Future<void> _openSheet({CustomerAddress? address}) async {
    final request = await AddressBottomSheet.show(
      context,
      address: address,
    );
    if (!mounted || request == null) return;
    final error =
        await ref.read(addressControllerProvider.notifier).addOrUpdate(request);
    if (!mounted) return;
    if (error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error)),
      );
    }
  }

  Future<void> _deleteAddress(int id) async {
    final error = await ref.read(addressControllerProvider.notifier).delete(id);
    if (!mounted) return;
    if (error != null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(error),
      ));
    }
  }

  Future<void> _openLoginSheet() async {
    final router = ref.read(appRouterProvider);
    await router.openLoginSheet(context: context);
    if (!mounted) return;
    ref.read(addressControllerProvider.notifier).load(force: true);
  }
}

class _AddressLine extends StatelessWidget {
  const _AddressLine({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return RichText(
      text: context.l10n.translateSpan(
        TextSpan(
          style: AyarTheme.body.copyWith(color: Colors.white),
          children: [
            TextSpan(
              text: '$label: ',
              style: AyarTheme.body.copyWith(
                color: AyarTheme.textSecondary,
                fontWeight: FontWeight.w600,
              ),
            ),
            TextSpan(text: value),
          ],
        ),
      ),
    );
  }
}

class _AddressLoginPrompt extends StatelessWidget {
  const _AddressLoginPrompt({required this.onLogin});

  final VoidCallback onLogin;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 48, horizontal: 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.lock_outline, color: AyarTheme.gold.withOpacity(0.8)),
            const SizedBox(height: 12),
            Text(
              'Please sign in to manage your addresses',
              style: AyarTheme.title.copyWith(fontSize: 18),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'Add, edit, or delete your saved delivery addresses after signing in.',
              style: AyarTheme.body,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            AyarButton(
              label: 'Sign in',
              expanded: false,
              onPressed: onLogin,
            ),
          ],
        ),
      ),
    );
  }
}

class _AddressError extends StatelessWidget {
  const _AddressError({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 48, horizontal: 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.error_outline, color: AyarTheme.danger),
            const SizedBox(height: 8),
            Text(
              message,
              style: AyarTheme.body.copyWith(color: AyarTheme.textPrimary),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            AyarButton(
              label: 'Retry',
              expanded: false,
              onPressed: onRetry,
            ),
          ],
        ),
      ),
    );
  }
}

class _AddressEmptyState extends StatelessWidget {
  const _AddressEmptyState({required this.onAdd});

  final Future<void> Function() onAdd;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 24),
        child: Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: AyarTheme.surface.withOpacity(0.65),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: Colors.white.withOpacity(0.08)),
          ),
          padding: const EdgeInsets.fromLTRB(24, 32, 24, 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Oops!',
                style: AyarTheme.title.copyWith(
                  fontSize: 28,
                  fontWeight: FontWeight.w700,
                  height: 32 / 28,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 6),
              Text(
                'No Bank Account Found!',
                style: AyarTheme.title.copyWith(
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                  height: 30 / 24,
                  color: AyarTheme.textPrimary.withOpacity(0.9),
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              SizedBox(
                height: 200,
                child: Image.asset(
                  'assets/images/no_address_found.png',
                  fit: BoxFit.contain,
                  errorBuilder: (_, __, ___) {
                    return const Icon(
                      Icons.location_off_outlined,
                      size: 72,
                      color: AyarTheme.textSecondary,
                    );
                  },
                ),
              ),
              const SizedBox(height: 20),
              OutlinedButton.icon(
                onPressed: onAdd,
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: Color(0xFFFBE896), width: 0.25),
                  foregroundColor: AyarTheme.textPrimary,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                  ),
                ),
                icon: const Icon(Icons.add, color: Color(0xFFFBE896)),
                label: Text(
                  'Add Bank Accounts',
                  style: AyarTheme.title.copyWith(
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                    height: 18 / 24,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AddressButton extends StatelessWidget {
  const _AddressButton({
    required this.label,
    this.onTap,
    this.filled = true,
  });

  final String label;
  final VoidCallback? onTap;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final color = filled ? AyarTheme.gold : Colors.white.withOpacity(0.1);
    final textColor = filled ? AyarTheme.charcoal : Colors.white;
    return TextButton(
      onPressed: onTap,
      style: TextButton.styleFrom(
        backgroundColor: color,
        foregroundColor: textColor,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      child: Text(
        label,
        style: AyarTheme.body.copyWith(
          color: textColor,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
