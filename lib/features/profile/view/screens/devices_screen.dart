import 'package:ayar_app/features/profile/view/widgets/profile_components.dart';
import 'package:ayar_app/features/profile/view/widgets/profile_section_scaffold.dart';
import 'package:ayar_app/theme/ayar_theme.dart';
import 'package:ayar_app/ui/ayar_material.dart';

class DevicesScreen extends StatefulWidget {
  const DevicesScreen({super.key});

  @override
  State<DevicesScreen> createState() => _DevicesScreenState();
}

class _DeviceInfo {
  const _DeviceInfo({
    required this.name,
    required this.lastActivity,
    required this.location,
    required this.icon,
    required this.gradient,
  });

  final String name;
  final String lastActivity;
  final String location;
  final IconData icon;
  final List<Color> gradient;
}

const List<_DeviceInfo> _defaultDevices = [
  _DeviceInfo(
    name: 'Samsung S24 Ultra',
    lastActivity: 'Last Used: 12 October, 2025 | 10:35 PM',
    location: 'Block 5, Jahra, Kuwait | This Device',
    icon: Icons.smartphone,
    gradient: [Color(0xFF091E3A), Color(0xFF2F6893)],
  ),
  _DeviceInfo(
    name: 'Macbook Air M1',
    lastActivity: 'Signed in: 12 October, 2025 | 10:35 PM',
    location: 'Block 5, Jahra, Kuwait',
    icon: Icons.laptop_mac,
    gradient: [Color(0xFFD05355), Color(0xFFF99E4C)],
  ),
];

class _DevicesScreenState extends State<DevicesScreen> {
  late List<_DeviceInfo> _devices;

  @override
  void initState() {
    super.initState();
    _devices = List<_DeviceInfo>.from(_defaultDevices);
  }

  void _removeDevice(int index) {
    final removedDevice = _devices[index];
    setState(() {
      _devices.removeAt(index);
    });
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text('${removedDevice.name} removed')));
  }

  @override
  Widget build(BuildContext context) {
    return ProfileSectionScaffold(
      title: 'Devices',
      icon: Icons.devices_other,
      child:
          _devices.isEmpty
              ? const Center(
                child: ProfileEmptyState(
                  title: 'No Devices Found',
                  message: 'Your Ayar account is not linked to any devices.',
                ),
              )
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

  final _DeviceInfo device;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return ProfileSectionCard(
      padding: const EdgeInsets.all(18),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _DeviceThumbnail(icon: device.icon, gradient: device.gradient),
          const SizedBox(width: 16),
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
                const SizedBox(height: 6),
                Text(
                  device.lastActivity,
                  style: AyarTheme.body.copyWith(
                    color: Colors.white70,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  device.location,
                  style: AyarTheme.body.copyWith(
                    color: Colors.white70,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          TextButton(
            onPressed: onRemove,
            style: TextButton.styleFrom(
              foregroundColor: Colors.white,
              backgroundColor: Colors.white.withOpacity(0.08),
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            child: const Text('Remove'),
          ),
        ],
      ),
    );
  }
}

class _DeviceThumbnail extends StatelessWidget {
  const _DeviceThumbnail({required this.icon, required this.gradient});

  final IconData icon;
  final List<Color> gradient;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 70,
      height: 90,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: LinearGradient(
          colors: gradient,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: gradient.last.withOpacity(0.35),
            blurRadius: 16,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Icon(icon, color: Colors.white, size: 34),
    );
  }
}
