import 'package:ayar_app/core/providers/app_router_provider.dart';
import 'package:ayar_app/features/profile/controller/device_controller.dart';
import 'package:ayar_app/features/profile/model/device_models.dart'
    as device_models;
import 'package:ayar_app/features/profile/view/widgets/profile_section_scaffold.dart';
import 'package:ayar_app/features/session/controller/app_session_controller.dart';
import 'package:ayar_app/theme/ayar_theme.dart';
import 'package:ayar_app/ui/ayar_material.dart';
import 'package:ayar_app/widgets/ayar_button.dart';
import 'package:flutter/material.dart' hide Text;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';

class DevicesScreen extends ConsumerStatefulWidget {
  const DevicesScreen({super.key});

  @override
  ConsumerState<DevicesScreen> createState() => _DevicesScreenState();
}

class _DevicesScreenState extends ConsumerState<DevicesScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final loggedIn =
          ref.read(appSessionControllerProvider).valueOrNull?.loggedIn ?? false;
      if (loggedIn) {
        ref.read(deviceControllerProvider.notifier).load();
      }
    });
  }

  void _removeDevice(int index) {
    final devices = ref.read(deviceControllerProvider).devices;
    if (index >= devices.length) return;

    final removedDevice = devices[index];
    if (removedDevice.isCurrentDevice) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Cannot remove the current device'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    // TODO: Implement remove device API call when available
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          '${removedDevice.displayName} removal not yet implemented',
        ),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _openLoginSheet() async {
    final router = ref.read(appRouterProvider);
    final result = await router.openLoginSheet(context: context);
    if (!mounted || result == null) return;
    await ref.read(appSessionControllerProvider.notifier).markLoggedIn();
    if (!mounted) return;
    ref.read(deviceControllerProvider.notifier).load(force: true);
  }

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(appSessionControllerProvider);
    final loggedIn = session.valueOrNull?.loggedIn ?? false;

    ref.listen<AsyncValue<AppSessionState>>(
      appSessionControllerProvider,
      (prev, next) {
        final wasLoggedIn = prev?.valueOrNull?.loggedIn ?? false;
        final isLoggedIn = next.valueOrNull?.loggedIn ?? false;
        if (!wasLoggedIn && isLoggedIn) {
          ref.read(deviceControllerProvider.notifier).load(force: true);
        }
      },
    );

    if (!loggedIn) {
      return ProfileSectionScaffold(
        title: 'Devices',
        iconAssetPath: 'assets/icons/devices.png',
        child: _DeviceLoginPrompt(onLogin: _openLoginSheet),
      );
    }

    final deviceState = ref.watch(deviceControllerProvider);
    return ProfileSectionScaffold(
      title: 'Devices',
      iconAssetPath: 'assets/icons/devices.png',
      child: _buildContent(deviceState),
    );
  }

  Widget _buildContent(DeviceState state) {
    if (state.loading && !state.hasLoaded) {
      return const Center(child: CircularProgressIndicator());
    }

    if (state.requiresAuth) {
      return _DeviceLoginPrompt(onLogin: _openLoginSheet);
    }

    if (state.error != null && state.devices.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 48, color: AyarTheme.danger),
            const SizedBox(height: 16),
            Text(
              state.error!,
              style: AyarTheme.body.copyWith(color: AyarTheme.danger),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () {
                ref.read(deviceControllerProvider.notifier).load(force: true);
              },
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    }

    if (state.devices.isEmpty) {
      return _DevicesEmptyState();
    }

    return RefreshIndicator(
      onRefresh: () async {
        await ref.read(deviceControllerProvider.notifier).load(force: true);
      },
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.only(bottom: 32.h),
        itemCount: state.devices.length + 1,
        separatorBuilder: (_, __) => SizedBox(height: 16.h),
        itemBuilder: (context, index) {
          if (index == 0) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Devices',
                  style: TextStyle(
                    fontFamily: AyarTheme.primaryFontFamily,
                    fontWeight: FontWeight.w700, // Bold
                    fontSize: 24.sp, // 24px with auto-scaling
                    height: 34 / 24, // line-height: 34px / fontSize: 24px
                    letterSpacing: 0.0,
                    color: Colors.white,
                  ),
                ),
                SizedBox(height: 12.h),
              ],
            );
          }
          final device = state.devices[index - 1];
          return _DeviceCard(
            device: device,
            onRemove: () => _removeDevice(index - 1),
          );
        },
      ),
    );
  }
}

class _DeviceCard extends StatelessWidget {
  const _DeviceCard({required this.device, required this.onRemove});

  final device_models.DeviceModel device;
  final VoidCallback onRemove;

  String _formatLastActivity() {
    if (device.lastActivityOnUtc.isNotEmpty) {
      // Try to parse and format the date if it's in ISO format
      try {
        final date = DateTime.parse(device.lastActivityOnUtc);
        final formatter = DateFormat('dd MMMM, yyyy | hh:mm a');
        return 'Last Used: ${formatter.format(date)}';
      } catch (e) {
        // If parsing fails, return as is
        return 'Last Used: ${device.lastActivityOnUtc}';
      }
    }
    return 'Last Used: Unknown';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.white.withOpacity(0.1)),
        borderRadius: BorderRadius.circular(8.r),
      ),
      child: Stack(
        children: [
          // Main content row
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Device image
                _DeviceImage(
                  deviceType: device.deviceTypeEnum,
                  imageUrl: device.deviceTypePicture,
                ),
                // Big vertical divider after image - height matches text content
                Container(
                  width: 2.w,
                  margin: EdgeInsets.symmetric(horizontal: 16.w),
                  color: Colors.white.withOpacity(0.2),
                ),
                // Device info - three text rows
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // First row: Device name - 20px, Regular (400), line-height 34px
                      Text(
                        device.displayName,
                        style: TextStyle(
                          fontFamily: AyarTheme.primaryFontFamily,
                          fontWeight: FontWeight.w400, // Regular
                          fontSize: 20.sp, // 20px with auto-scaling
                          height: 34 / 20, // line-height: 34px / fontSize: 20px
                          letterSpacing: 0.0,
                          color: Colors.white,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      SizedBox(height: 4.h),
                      // Second row: Last Used text - 18px, Regular (400), line-height 34px
                      Text(
                        _formatLastActivity(),
                        style: TextStyle(
                          fontFamily: AyarTheme.primaryFontFamily,
                          fontWeight: FontWeight.w400, // Regular
                          fontSize: 18.sp, // 18px with auto-scaling
                          height: 34 / 18, // line-height: 34px / fontSize: 18px
                          letterSpacing: 0.0,
                          color: Colors.white70,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      SizedBox(height: 4.h),
                      // Third row: "This Device" - 18px, Regular (400), line-height 34px
                      if (device.isCurrentDevice)
                        Text(
                          'This Device',
                          style: TextStyle(
                            fontFamily: AyarTheme.primaryFontFamily,
                            fontWeight: FontWeight.w400, // Regular
                            fontSize: 18.sp, // 18px with auto-scaling
                            height:
                                34 / 18, // line-height: 34px / fontSize: 18px
                            letterSpacing: 0.0,
                            color: Colors.white70,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          // Remove button positioned at top right corner
          Positioned(
            top: -10,
            right: 0,
            child: TextButton(
              onPressed: onRemove,
              style: TextButton.styleFrom(
                foregroundColor: Colors.white,
                backgroundColor: Colors.white.withOpacity(0.08),
                padding: EdgeInsets.zero,
                minimumSize: Size(60.w, 25.h), // 60x25 with auto-scaling
                fixedSize: Size(60.w, 25.h), // Fixed size as per Figma
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8.r), // 8px border-radius
                ),
              ),
              child: Text(
                'Remove',
                style: TextStyle(
                  fontFamily: AyarTheme.primaryFontFamily,
                  fontWeight: FontWeight.w400, // Regular
                  fontSize: 16.sp, // 16px with auto-scaling
                  height: 1.0, // line-height: 100%
                  letterSpacing: 0.0,
                  color: Colors.white,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DeviceImage extends StatelessWidget {
  const _DeviceImage({
    required this.deviceType,
    required this.imageUrl,
  });

  final device_models.DeviceType deviceType;
  final String imageUrl;

  @override
  Widget build(BuildContext context) {
    // Determine gradient and icon as fallback
    late List<Color> gradient;
    late IconData icon;
    late double iconSize;

    switch (deviceType) {
      case device_models.DeviceType.phone:
        gradient = [const Color(0xFF1A237E), const Color(0xFF3949AB)];
        icon = Icons.smartphone;
        iconSize = 32;
        break;
      case device_models.DeviceType.laptop:
        gradient = [const Color(0xFFE91E63), const Color(0xFFFF9800)];
        icon = Icons.laptop_mac;
        iconSize = 36;
        break;
      case device_models.DeviceType.tablet:
        gradient = [const Color(0xFF00BCD4), const Color(0xFF4CAF50)];
        icon = Icons.tablet_mac;
        iconSize = 34;
        break;
      case device_models.DeviceType.desktop:
        gradient = [const Color(0xFF607D8B), const Color(0xFF455A64)];
        icon = Icons.desktop_mac;
        iconSize = 36;
        break;
    }

    return Container(
      width: 80.w,
      height: 80.h,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16.r),
        gradient: LinearGradient(
          colors: gradient,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: imageUrl.isNotEmpty
          ? ClipRRect(
              borderRadius: BorderRadius.circular(16.r),
              child: Image.network(
                imageUrl,
                width: 80.w,
                height: 80.h,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Icon(icon, color: Colors.white, size: iconSize);
                },
              ),
            )
          : Icon(icon, color: Colors.white, size: iconSize),
    );
  }
}

class _DeviceLoginPrompt extends StatelessWidget {
  const _DeviceLoginPrompt({required this.onLogin});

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
              'Please sign in to manage your devices',
              style: AyarTheme.title.copyWith(fontSize: 18),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'View or remove your linked devices after signing in.',
              style: AyarTheme.body,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            AyarButton(label: 'Sign in', expanded: false, onPressed: onLogin),
          ],
        ),
      ),
    );
  }
}

class _DevicesEmptyState extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      child: Column(
        children: [
          const SizedBox(height: 60),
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
            'No Devices Found!',
            style: AyarTheme.title.copyWith(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: Colors.white54,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 32),
          Icon(
            Icons.devices_other,
            size: 80,
            color: AyarTheme.gold.withOpacity(0.5),
          ),
          const SizedBox(height: 16),
          Text(
            'Your Ayar account is not\nlinked to any devices.',
            style: AyarTheme.body.copyWith(color: Colors.white54, height: 1.5),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
