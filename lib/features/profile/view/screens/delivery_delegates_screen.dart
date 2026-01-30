import 'package:ayar_app/features/country/controller/country_controller.dart';
import 'package:ayar_app/features/profile/controller/delivery_delegates_controller.dart';
import 'package:ayar_app/features/profile/data/delivery_delegate_models.dart';
import 'package:ayar_app/features/profile/view/widgets/delegate_bottom_sheet.dart';
import 'package:ayar_app/features/profile/view/widgets/profile_section_header.dart';
import 'package:ayar_app/features/profile/view/widgets/profile_section_scaffold.dart';
import 'package:ayar_app/theme/ayar_theme.dart';
import 'package:ayar_app/ui/ayar_material.dart';
import 'package:ayar_app/widgets/api_error_dialog.dart';
import 'package:ayar_app/widgets/ayar_button.dart';
import 'package:ayar_app/core/providers/app_router_provider.dart';
import 'package:ayar_app/features/session/controller/app_session_controller.dart';
import 'package:ayar_app/router/app_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class DeliveryDelegatesScreen extends ConsumerStatefulWidget {
  const DeliveryDelegatesScreen({super.key});

  @override
  ConsumerState<DeliveryDelegatesScreen> createState() =>
      _DeliveryDelegatesScreenState();
}

class _DeliveryDelegatesScreenState
    extends ConsumerState<DeliveryDelegatesScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final loggedIn =
          ref.read(appSessionControllerProvider).valueOrNull?.loggedIn ?? false;
      if (loggedIn) {
        ref.read(deliveryDelegatesControllerProvider.notifier).loadDelegates();
      }
    });
  }

  Future<void> _promptLogin(BuildContext context) async {
    final router = ref.read(appRouterProvider);
    final result = await router.openLoginSheet(context: context);
    if (result == null) return;
    if (result.kycRequired) {
      if (!mounted) return;
      Navigator.of(context).pushNamed(
        AppRouter.kyc,
        arguments: KycArguments(phoneNumber: result.phoneNumber),
      );
      return;
    }
    await ref.read(appSessionControllerProvider.notifier).markLoggedIn();
    await ref
        .read(deliveryDelegatesControllerProvider.notifier)
        .loadDelegates(force: true);
  }

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(appSessionControllerProvider);
    final loggedIn = session.valueOrNull?.loggedIn ?? false;
    if (!loggedIn) {
      return ProfileSectionScaffold(
        title: 'Delivery Delegates',
        iconAssetPath: 'assets/icons/profile/delivery_delegate.png',
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 48, horizontal: 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.lock_outline,
                  color: AyarTheme.gold.withOpacity(0.8),
                  size: 48,
                ),
                const SizedBox(height: 12),
                Text(
                  'Please sign in to manage your delivery delegates',
                  style: AyarTheme.title.copyWith(fontSize: 18),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  'Add, edit, or delete your delivery delegates after signing in.',
                  style: AyarTheme.body,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                AyarButton(
                  label: 'Sign in',
                  expanded: false,
                  onPressed: () => _promptLogin(context),
                ),
              ],
            ),
          ),
        ),
      );
    }
    final state = ref.watch(deliveryDelegatesControllerProvider);
    ref.listen(deliveryDelegatesControllerProvider, (previous, next) {
      if (next.error != null && next.error != previous?.error) {
        showApiErrorDialog(context, message: next.error!);
      }
    });

    return ProfileSectionScaffold(
      title: 'Delivery Delegates',
      iconAssetPath: 'assets/icons/profile/delivery_delegate.png',
      actions: [
        ProfileCircleButton(
          assetPath: 'assets/icons/add_delegate_icon.png',
          tooltip: 'Add Delegate',
          onTap: () => _openBottomSheet(context),
        ),
      ],
      child:
          state.loading && state.delegates.isEmpty
              ? const Center(
                child: CircularProgressIndicator(color: AyarTheme.gold),
              )
              : RefreshIndicator(
                color: AyarTheme.gold,
                onRefresh:
                    () => ref
                        .read(deliveryDelegatesControllerProvider.notifier)
                        .loadDelegates(force: true),
                child:
                    state.delegates.isEmpty
                        ? LayoutBuilder(
                          builder: (context, constraints) {
                            return SingleChildScrollView(
                              physics: const AlwaysScrollableScrollPhysics(
                                parent: BouncingScrollPhysics(),
                              ),
                              child: ConstrainedBox(
                                constraints: BoxConstraints(
                                  minHeight: constraints.maxHeight,
                                ),
                                child: _DelegateEmptyState(
                                  onAdd: () => _openBottomSheet(context),
                                ),
                              ),
                            );
                          },
                        )
                        : ListView.separated(
                          physics: const AlwaysScrollableScrollPhysics(
                            parent: BouncingScrollPhysics(),
                          ),
                          padding: const EdgeInsets.only(bottom: 32),
                          itemBuilder: (context, index) {
                            final delegate = state.delegates[index];
                            final isPrimary = index == 0;
                            final dialCode =
                                ref
                                    .read(countryControllerProvider)
                                    .selected
                                    .normalizedDialCode;
                            final contactDisplay = _nationalNumberFromPhone(
                              delegate.phone,
                              dialCode,
                            );
                            return _DelegateCard(
                              delegate: delegate,
                              contactDisplay: contactDisplay,
                              isPrimary: isPrimary,
                              onEdit:
                                  () => _openBottomSheet(
                                    context,
                                    delegate: delegate,
                                  ),
                              onRemove:
                                  () => ref
                                      .read(
                                        deliveryDelegatesControllerProvider
                                            .notifier,
                                      )
                                      .deleteDelegate(delegate.id),
                            );
                          },
                          separatorBuilder:
                              (_, __) => const SizedBox(height: 16),
                          itemCount: state.delegates.length,
                        ),
              ),
    );
  }

  void _openBottomSheet(
    BuildContext context, {
    DeliveryDelegate? delegate,
  }) async {
    await DelegateBottomSheet.show(
      context,
      delegate: delegate,
      onDeleted:
          delegate == null
              ? null
              : () => ref
                  .read(deliveryDelegatesControllerProvider.notifier)
                  .deleteDelegate(delegate.id),
    );

    // Clear any unsaved upload state so next open does not show old image/data
    ref.read(deliveryDelegatesControllerProvider.notifier).clearLastUpload();

    // Refresh the list after the sheet closes (in case delegate was added/updated)
    if (mounted) {
      ref
          .read(deliveryDelegatesControllerProvider.notifier)
          .loadDelegates(force: true);
    }
  }
}

String _nationalNumberFromPhone(String fullPhone, String dialCode) {
  if (fullPhone.isEmpty || dialCode.isEmpty) return fullPhone.trim();
  String digits = fullPhone.trim();
  if (digits.startsWith('+')) digits = digits.substring(1);
  digits = digits.replaceAll(RegExp(r'\s'), '');
  if (digits.startsWith(dialCode)) {
    return digits.substring(dialCode.length).trim();
  }
  return fullPhone.trim();
}

class _DelegateCard extends StatelessWidget {
  const _DelegateCard({
    required this.delegate,
    required this.contactDisplay,
    required this.isPrimary,
    required this.onEdit,
    required this.onRemove,
  });

  final DeliveryDelegate delegate;
  final String contactDisplay;
  final bool isPrimary;
  final VoidCallback onEdit;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withOpacity(0.1)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Delegate Name column
          Expanded(
            child: _LabeledValue(
              label: 'Delegate Name',
              value: delegate.fullName,
            ),
          ),
          const SizedBox(width: 6),
          // Contact column with Edit button
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: _LabeledValue(label: 'Contact', value: contactDisplay),
                ),
                const SizedBox(width: 4),
                Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: TextButton(
                    onPressed: onEdit,
                    style: TextButton.styleFrom(
                      backgroundColor: Colors.white.withOpacity(0.08),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 4,
                      ),
                      minimumSize: Size.zero,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                    child: Text(
                      'Edit',
                      style: TextStyle(
                        fontSize: 16.sp,
                      ), // Increased from 11 to 16.sp for better visibility
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _LabeledValue extends StatelessWidget {
  const _LabeledValue({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        // Label: 18px, line-height 18px
        Text(
          label,
          style: TextStyle(
            fontFamily: AyarTheme.primaryFontFamily,
            fontWeight: FontWeight.w400,
            fontSize: 18,
            height: 1.0, // line-height 18px / fontSize 18px = 1.0
            letterSpacing: 0,
            color: Colors.white54,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 4),
        // Value: 20px, line-height 18px
        Text(
          value,
          style: TextStyle(
            fontFamily: AyarTheme.primaryFontFamily,
            fontWeight: FontWeight.w400,
            fontSize: 23,
            height: 0.9, // line-height 18px / fontSize 20px = 0.9
            letterSpacing: 0,
            color: Colors.white,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }
}

class _DelegateEmptyState extends StatelessWidget {
  const _DelegateEmptyState({required this.onAdd});

  final VoidCallback onAdd;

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
          'No Delegates Found!',
          style: AyarTheme.title.copyWith(
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: Colors.white54,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 40),
        Icon(
          Icons.local_shipping_outlined,
          size: 120,
          color: AyarTheme.gold.withOpacity(0.6),
        ),
        const SizedBox(height: 40),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 40),
          child: AyarButton(
            label: 'Add Delegate',
            onPressed: onAdd,
            expanded: true,
          ),
        ),
      ],
    );
  }
}
