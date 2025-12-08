import 'package:ayar_app/features/profile/controller/delivery_delegates_controller.dart';
import 'package:ayar_app/features/profile/data/delivery_delegate_models.dart';
import 'package:ayar_app/features/profile/view/widgets/delegate_bottom_sheet.dart';
import 'package:ayar_app/features/profile/view/widgets/profile_components.dart';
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
        ref
            .read(deliveryDelegatesControllerProvider.notifier)
            .loadDelegates();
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
        icon: Icons.local_shipping_outlined,
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Login required to manage delegates.',
                style: AyarTheme.body.copyWith(color: AyarTheme.textPrimary),
              ),
              const SizedBox(height: 12),
              AyarButton(
                label: 'Login',
                onPressed: () => _promptLogin(context),
              ),
            ],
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
      icon: Icons.local_shipping_outlined,
      actions: [
        ProfileCircleButton(
          icon: Icons.person_add_alt_1,
          tooltip: 'Add Delegate',
          onTap: () => _openBottomSheet(context),
        ),
      ],
      child: state.loading && state.delegates.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: () =>
                  ref
                      .read(deliveryDelegatesControllerProvider.notifier)
                      .loadDelegates(force: true),
              child: ListView.separated(
                physics: const AlwaysScrollableScrollPhysics(
                  parent: BouncingScrollPhysics(),
                ),
                padding: const EdgeInsets.only(bottom: 32),
                itemBuilder: (context, index) {
                  if (state.delegates.isEmpty) {
                    return const ProfileEmptyState(
                      title: 'No Delegates Added',
                      message:
                          'Start by adding a delegate to handle deliveries.',
                    );
                  }
                  final delegate = state.delegates[index];
                  return ProfileSectionCard(
                    onTap: () => _openBottomSheet(context, delegate: delegate),
                    child: Row(
                      children: [
                        Container(
                          width: 56,
                          height: 56,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(18),
                            color: Colors.white.withOpacity(0.08),
                          ),
                          child: Icon(Icons.badge, color: AyarTheme.gold),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Delegate Name', style: AyarTheme.hint),
                              Text(
                                delegate.fullName,
                                style: AyarTheme.body.copyWith(
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text('Contact', style: AyarTheme.hint),
                              Text(
                                delegate.phone,
                                style: AyarTheme.body.copyWith(
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                        TextButton(
                          onPressed: () =>
                              _openBottomSheet(context, delegate: delegate),
                          style: TextButton.styleFrom(
                            backgroundColor: Colors.white.withOpacity(0.08),
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 18,
                              vertical: 10,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                          child: const Text('Edit'),
                        ),
                      ],
                    ),
                  );
                },
                separatorBuilder: (_, __) => const SizedBox(height: 18),
                itemCount: state.delegates.isEmpty
                    ? 1
                    : state.delegates.length,
              ),
            ),
    );
  }

  void _openBottomSheet(
    BuildContext context, {
    DeliveryDelegate? delegate,
  }) {
    DelegateBottomSheet.show(
      context,
      delegate: delegate,
      onDeleted: delegate == null
          ? null
          : () => ref
              .read(deliveryDelegatesControllerProvider.notifier)
              .deleteDelegate(delegate.id),
    );
  }
}
