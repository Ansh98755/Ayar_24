import 'package:ayar_app/core/providers/app_router_provider.dart';
import 'package:ayar_app/features/profile/controller/address_controller.dart';
import 'package:ayar_app/features/profile/data/address_models.dart';
import 'package:ayar_app/features/profile/view/widgets/address_bottom_sheet.dart';
import 'package:ayar_app/features/profile/view/widgets/profile_section_scaffold.dart';
import 'package:ayar_app/theme/ayar_theme.dart';
import 'package:ayar_app/ui/ayar_material.dart' hide Text;
import 'package:ayar_app/widgets/ayar_button.dart';
import 'package:flutter/material.dart';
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
        iconAssetPath: 'assets/icons/profile/addresses.png',
      actions: [
        Tooltip(
          message: 'Add Address',
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: () => _openSheet(),
              borderRadius: BorderRadius.circular(22),
              child: Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.08),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Image.asset(
                    'assets/icons/add_address_icon.png',
                    width: 24,
                    height: 24,
                  ),
                ),
              ),
            ),
          ),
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
              return LayoutBuilder(
                builder: (context, constraints) {
                  return SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(
                      parent: BouncingScrollPhysics(),
                    ),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: constraints.maxHeight,
                      ),
                      child: _AddressEmptyState(onAdd: _openSheet),
                    ),
                  );
                },
              );
            }
            return ListView.separated(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.only(bottom: 32),
              itemBuilder: (context, index) {
                final address = items[index];
                final isDefault = index == 0; // First address is default
                return _AddressCard(
                  address: address,
                  isDefault: isDefault,
                  saving: saving,
                  onEdit: () => _openSheet(address: address),
                  onRemove: () => _deleteAddress(address.id),
                  onSetDefault: () {
                    // Handle setting as default if needed
                  },
                );
              },
              separatorBuilder: (_, __) => const SizedBox(height: 16),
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

String _getFullName(CustomerAddress address) {
  final name =
      '${(address.firstName ?? '').trim()} ${(address.lastName ?? '').trim()}'
          .trim();
  if (name.isNotEmpty) return name;
  return 'Not provided';
}

class _AddressCard extends StatelessWidget {
  const _AddressCard({
    required this.address,
    required this.isDefault,
    required this.saving,
    required this.onEdit,
    required this.onRemove,
    required this.onSetDefault,
  });

  final CustomerAddress address;
  final bool isDefault;
  final bool saving;
  final VoidCallback onEdit;
  final VoidCallback onRemove;
  final VoidCallback onSetDefault;

  @override
  Widget build(BuildContext context) {
    final addressTitle = isDefault
        ? 'Personal / Default Address'
        : address.displayName.isNotEmpty
            ? address.displayName
            : 'House Address';

    return Container(
      decoration: BoxDecoration(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Colors.white.withOpacity(0.1),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header with title and checkbox
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    addressTitle,
                    style: TextStyle(
                      fontFamily: AyarTheme.primaryFontFamily,
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                      height: 1.0,
                      letterSpacing: 0,
                      color: AyarTheme.gold,
                    ),
                  ),
                ),
                // Checkbox
                GestureDetector(
                  onTap: onSetDefault,
                  child: Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      color: isDefault ? AyarTheme.gold : Colors.transparent,
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(
                        color: isDefault ? AyarTheme.gold : Colors.white38,
                        width: 2,
                      ),
                    ),
                    child: isDefault
                        ? const Icon(
                            Icons.check,
                            size: 16,
                            color: Colors.black,
                          )
                        : null,
                  ),
                ),
              ],
            ),
          ),
          // Card body
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Name and Edit button row
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: RichText(
                        text: TextSpan(
                          style: TextStyle(
                            fontFamily: AyarTheme.primaryFontFamily,
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                            height: 1.0,
                            letterSpacing: 0,
                            color: Colors.white,
                          ),
                          children: [
                            TextSpan(
                              text: 'Name: ',
                            ),
                            TextSpan(
                              text: _getFullName(address),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    // Edit button
                    TextButton(
                      onPressed: onEdit,
                      style: TextButton.styleFrom(
                        backgroundColor: Colors.white.withOpacity(0.08),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: Text(
                        'Edit',
                        style: TextStyle(
                          fontFamily: AyarTheme.primaryFontFamily,
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                // Phone
                Text(
                  'Phone: ${address.displayPhone}',
                  style: TextStyle(
                    fontFamily: AyarTheme.primaryFontFamily,
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    height: 1.0,
                    letterSpacing: 0,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 12),
                // Address lines
                for (final line in address.displayLines)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Text(
                      line,
                      style: TextStyle(
                        fontFamily: AyarTheme.primaryFontFamily,
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        height: 1.0,
                        letterSpacing: 0,
                        color: Colors.white,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          // Remove button
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: saving ? null : onRemove,
                style: TextButton.styleFrom(
                  backgroundColor: Colors.white.withOpacity(0.08),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: Text(
                  'Remove Address',
                  style: TextStyle(
                    fontFamily: AyarTheme.primaryFontFamily,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),
          ),
        ],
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
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          'Oops!',
          style: AyarTheme.title.copyWith(
            fontSize: 24,
            fontWeight: FontWeight.w600,
            color: Colors.white70,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 8),
        Text(
          'No Addresses Found!',
          style: AyarTheme.title.copyWith(
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: Colors.white54,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 40),
        Icon(
          Icons.location_off_outlined,
          size: 120,
          color: AyarTheme.gold.withOpacity(0.6),
        ),
        const SizedBox(height: 40),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 40),
          child: AyarButton(
            label: 'Add Address',
            onPressed: onAdd,
            expanded: true,
          ),
        ),
      ],
    );
  }
}
