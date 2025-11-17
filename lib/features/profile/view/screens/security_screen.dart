import 'package:ayar_app/features/profile/view/widgets/profile_components.dart';
import 'package:ayar_app/features/profile/view/widgets/profile_section_scaffold.dart';
import 'package:ayar_app/theme/ayar_theme.dart';
import 'package:ayar_app/ui/ayar_material.dart';

class SecurityScreen extends StatefulWidget {
  const SecurityScreen({super.key});

  @override
  State<SecurityScreen> createState() => _SecurityScreenState();
}

class _SecurityToggleItem {
  const _SecurityToggleItem({required this.label, required this.enabled});

  final String label;
  final bool enabled;

  _SecurityToggleItem copyWith({bool? enabled}) =>
      _SecurityToggleItem(label: label, enabled: enabled ?? this.enabled);
}

class _SecurityScreenState extends State<SecurityScreen> {
  late List<_SecurityToggleItem> _biometricToggles;
  late List<_SecurityToggleItem> _otpToggles;

  @override
  void initState() {
    super.initState();
    _biometricToggles = const [
      _SecurityToggleItem(label: 'App Startup', enabled: true),
      _SecurityToggleItem(label: 'Vault Accessibility', enabled: false),
    ];
    _otpToggles = const [
      _SecurityToggleItem(label: 'Jewellery Checkout', enabled: true),
      _SecurityToggleItem(label: 'Add Funds', enabled: false),
      _SecurityToggleItem(label: 'Withdraw Funds', enabled: true),
      _SecurityToggleItem(label: 'Buy Gold', enabled: false),
      _SecurityToggleItem(label: 'Sell Gold', enabled: true),
      _SecurityToggleItem(label: 'Buy Silver', enabled: false),
      _SecurityToggleItem(label: 'Sell Silver', enabled: true),
    ];
  }

  void _updateToggle(List<_SecurityToggleItem> list, int index, bool value) {
    setState(() {
      list[index] = list[index].copyWith(enabled: value);
    });
  }

  @override
  Widget build(BuildContext context) {
    return ProfileSectionScaffold(
      title: 'Security',
      icon: Icons.lock_outline,
      child: ListView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.only(bottom: 32),
        children: [
          Text('Security', style: AyarTheme.title.copyWith(fontSize: 18)),
          const SizedBox(height: 16),
          _SecurityToggleSection(
            title: 'Face ID / Biometrics',
            items: _biometricToggles,
            onChanged:
                (index, value) =>
                    _updateToggle(_biometricToggles, index, value),
          ),
          const SizedBox(height: 18),
          _SecurityToggleSection(
            title: 'OTP Verification',
            items: _otpToggles,
            onChanged:
                (index, value) => _updateToggle(_otpToggles, index, value),
          ),
        ],
      ),
    );
  }
}

class _SecurityToggleSection extends StatelessWidget {
  const _SecurityToggleSection({
    required this.title,
    required this.items,
    required this.onChanged,
  });

  final String title;
  final List<_SecurityToggleItem> items;
  final void Function(int index, bool value) onChanged;

  @override
  Widget build(BuildContext context) {
    return ProfileSectionCard(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: AyarTheme.hint.copyWith(color: Colors.white70)),
          const SizedBox(height: 16),
          for (int i = 0; i < items.length; i++) ...[
            _SecurityToggleTile(
              label: items[i].label,
              value: items[i].enabled,
              onChanged: (value) => onChanged(i, value),
            ),
            if (i + 1 < items.length)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Divider(
                  color: Colors.white.withOpacity(0.08),
                  thickness: 1,
                  height: 1,
                ),
              ),
          ],
        ],
      ),
    );
  }
}

class _SecurityToggleTile extends StatelessWidget {
  const _SecurityToggleTile({
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: AyarTheme.body.copyWith(color: Colors.white),
          ),
        ),
        Switch(
          value: value,
          onChanged: onChanged,
          activeColor: Colors.white,
          inactiveThumbColor: Colors.white,
          activeTrackColor: AyarTheme.success,
          inactiveTrackColor: Colors.white24,
          trackOutlineColor: MaterialStateProperty.all(Colors.transparent),
        ),
      ],
    );
  }
}
