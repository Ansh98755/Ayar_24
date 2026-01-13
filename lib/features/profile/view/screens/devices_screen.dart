import 'package:ayar_app/features/profile/view/widgets/profile_section_scaffold.dart';
import 'package:ayar_app/theme/ayar_theme.dart';
import 'package:ayar_app/ui/ayar_material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class DevicesScreen extends StatefulWidget {
  const DevicesScreen({super.key});

  @override
  State<DevicesScreen> createState() => _DevicesScreenState();
}

enum DeviceType { phone, laptop, tablet, desktop }

class DeviceInfo {
  const DeviceInfo({
    required this.id,
    required this.name,
    required this.lastActivity,
    required this.location,
    required this.deviceType,
    this.isCurrentDevice = false,
    this.imageUrl,
  });

  final String id;
  final String name;
  final String lastActivity;
  final String location;
  final DeviceType deviceType;
  final bool isCurrentDevice;
  final String? imageUrl;
}

const List<DeviceInfo> _defaultDevices = [
  DeviceInfo(
    id: '1',
    name: 'Samsung S24 Ultra',
    lastActivity: 'Last Used: 12 October, 2025 | 10:35 PM',
    location: 'Block 5, Jahra, Kuwait',
    deviceType: DeviceType.phone,
    isCurrentDevice: true,
  ),
  DeviceInfo(
    id: '2',
    name: 'Macbook Air M1',
    lastActivity: 'Signed in: 12 October, 2025 | 10:35 PM',
    location: 'Block 5, Jahra, Kuwait',
    deviceType: DeviceType.laptop,
    isCurrentDevice: false,
  ),
];

class _DevicesScreenState extends State<DevicesScreen> {
  late List<DeviceInfo> _devices;

  @override
  void initState() {
    super.initState();
    _devices = List<DeviceInfo>.from(_defaultDevices);
  }

  void _removeDevice(int index) {
    final removedDevice = _devices[index];
    if (removedDevice.isCurrentDevice) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Cannot remove the current device'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }
    setState(() {
      _devices.removeAt(index);
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${removedDevice.name} removed'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ProfileSectionScaffold(
      title: 'Devices',
      iconAssetPath: 'assets/icons/devices.png',
      child: _devices.isEmpty
          ? _DevicesEmptyState()
          : ListView.separated(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.only(bottom: 32),
              itemCount: _devices.length + 1,
              separatorBuilder: (_, __) => const SizedBox(height: 16),
              itemBuilder: (context, index) {
                if (index == 0) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Devices',
                        style: AyarTheme.title.copyWith(fontSize: 18),
                      ),
                      const SizedBox(height: 12),
                    ],
                  );
                }
                final device = _devices[index - 1];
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

  final DeviceInfo device;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AyarTheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.05)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Device image
          _DeviceImage(deviceType: device.deviceType),
          const SizedBox(width: 16),
          // Device info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  device.name,
                  style: AyarTheme.body.copyWith(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  device.lastActivity,
                  style: AyarTheme.body.copyWith(
                    color: Colors.white70,
                    fontSize: 16.sp, // Increased from 13 to 16.sp for better visibility
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        device.location,
                        style: AyarTheme.body.copyWith(
                          color: Colors.white70,
                          fontSize: 16.sp, // Increased from 13 to 16.sp for better visibility
                        ),
                      ),
                    ),
                    if (device.isCurrentDevice) ...[
                      Text(
                        '  |  ',
                        style: AyarTheme.body.copyWith(
                          color: Colors.white54,
                          fontSize: 16.sp, // Increased from 13 to 16.sp for better visibility
                        ),
                      ),
                      Text(
                        'This Device',
                        style: AyarTheme.body.copyWith(
                          color: Colors.white70,
                          fontSize: 16.sp, // Increased from 13 to 16.sp for better visibility
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          // Remove button
          TextButton(
            onPressed: onRemove,
            style: TextButton.styleFrom(
              foregroundColor: Colors.white,
              backgroundColor: Colors.white.withOpacity(0.08),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              minimumSize: Size.zero,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text('Remove'),
          ),
        ],
      ),
    );
  }
}

class _DeviceImage extends StatelessWidget {
  const _DeviceImage({required this.deviceType});

  final DeviceType deviceType;

  @override
  Widget build(BuildContext context) {
    // Determine gradient and icon based on device type
    List<Color> gradient;
    IconData icon;
    double iconSize;

    switch (deviceType) {
      case DeviceType.phone:
        gradient = [const Color(0xFF1A237E), const Color(0xFF3949AB)];
        icon = Icons.smartphone;
        iconSize = 32;
        break;
      case DeviceType.laptop:
        gradient = [const Color(0xFFE91E63), const Color(0xFFFF9800)];
        icon = Icons.laptop_mac;
        iconSize = 36;
        break;
      case DeviceType.tablet:
        gradient = [const Color(0xFF00BCD4), const Color(0xFF4CAF50)];
        icon = Icons.tablet_mac;
        iconSize = 34;
        break;
      case DeviceType.desktop:
        gradient = [const Color(0xFF607D8B), const Color(0xFF455A64)];
        icon = Icons.desktop_mac;
        iconSize = 36;
        break;
    }

    return Container(
      width: 80,
      height: 80,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: LinearGradient(
          colors: gradient,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Icon(icon, color: Colors.white, size: iconSize),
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
            style: AyarTheme.body.copyWith(
              color: Colors.white54,
              height: 1.5,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
