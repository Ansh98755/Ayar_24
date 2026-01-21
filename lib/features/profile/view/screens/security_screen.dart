import 'package:ayar_app/features/profile/view/widgets/profile_section_scaffold.dart';
import 'package:ayar_app/theme/ayar_theme.dart';
import 'package:ayar_app/ui/ayar_material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

// Security settings keys for persistence
class SecurityKeys {
  static const String biometricAppStartup = 'security_biometric_app_startup';
  static const String biometricVaultAccess = 'security_biometric_vault_access';
  static const String otpJewelleryCheckout = 'security_otp_jewellery_checkout';
  static const String otpAddFunds = 'security_otp_add_funds';
  static const String otpWithdrawFunds = 'security_otp_withdraw_funds';
  static const String otpBuyGold = 'security_otp_buy_gold';
  static const String otpSellGold = 'security_otp_sell_gold';
  static const String otpBuySilver = 'security_otp_buy_silver';
  static const String otpSellSilver = 'security_otp_sell_silver';
}

// Provider for security settings
final securitySettingsProvider =
    StateNotifierProvider<SecuritySettingsNotifier, SecuritySettings>((ref) {
      return SecuritySettingsNotifier();
    });

class SecuritySettings {
  const SecuritySettings({
    this.appStartupBiometric = false,
    this.vaultAccessBiometric = false,
    this.otpJewelleryCheckout = false,
    this.otpAddFunds = false,
    this.otpWithdrawFunds = true,
    this.otpBuyGold = false,
    this.otpSellGold = true,
    this.otpBuySilver = false,
    this.otpSellSilver = true,
    this.isLoading = true,
  });

  final bool appStartupBiometric;
  final bool vaultAccessBiometric;
  final bool otpJewelleryCheckout;
  final bool otpAddFunds;
  final bool otpWithdrawFunds;
  final bool otpBuyGold;
  final bool otpSellGold;
  final bool otpBuySilver;
  final bool otpSellSilver;
  final bool isLoading;

  SecuritySettings copyWith({
    bool? appStartupBiometric,
    bool? vaultAccessBiometric,
    bool? otpJewelleryCheckout,
    bool? otpAddFunds,
    bool? otpWithdrawFunds,
    bool? otpBuyGold,
    bool? otpSellGold,
    bool? otpBuySilver,
    bool? otpSellSilver,
    bool? isLoading,
  }) {
    return SecuritySettings(
      appStartupBiometric: appStartupBiometric ?? this.appStartupBiometric,
      vaultAccessBiometric: vaultAccessBiometric ?? this.vaultAccessBiometric,
      otpJewelleryCheckout: otpJewelleryCheckout ?? this.otpJewelleryCheckout,
      otpAddFunds: otpAddFunds ?? this.otpAddFunds,
      otpWithdrawFunds: otpWithdrawFunds ?? this.otpWithdrawFunds,
      otpBuyGold: otpBuyGold ?? this.otpBuyGold,
      otpSellGold: otpSellGold ?? this.otpSellGold,
      otpBuySilver: otpBuySilver ?? this.otpBuySilver,
      otpSellSilver: otpSellSilver ?? this.otpSellSilver,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

class SecuritySettingsNotifier extends StateNotifier<SecuritySettings> {
  SecuritySettingsNotifier() : super(const SecuritySettings()) {
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();

    state = state.copyWith(
      appStartupBiometric:
          prefs.getBool(SecurityKeys.biometricAppStartup) ?? false,
      vaultAccessBiometric:
          prefs.getBool(SecurityKeys.biometricVaultAccess) ?? false,
      otpJewelleryCheckout:
          prefs.getBool(SecurityKeys.otpJewelleryCheckout) ?? false,
      otpAddFunds: prefs.getBool(SecurityKeys.otpAddFunds) ?? false,
      otpWithdrawFunds: prefs.getBool(SecurityKeys.otpWithdrawFunds) ?? true,
      otpBuyGold: prefs.getBool(SecurityKeys.otpBuyGold) ?? false,
      otpSellGold: prefs.getBool(SecurityKeys.otpSellGold) ?? true,
      otpBuySilver: prefs.getBool(SecurityKeys.otpBuySilver) ?? false,
      otpSellSilver: prefs.getBool(SecurityKeys.otpSellSilver) ?? true,
      isLoading: false,
    );
  }

  Future<void> updateSetting(String key, bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(key, value);

    switch (key) {
      case SecurityKeys.biometricAppStartup:
        state = state.copyWith(appStartupBiometric: value);
        break;
      case SecurityKeys.biometricVaultAccess:
        state = state.copyWith(vaultAccessBiometric: value);
        break;
      case SecurityKeys.otpJewelleryCheckout:
        state = state.copyWith(otpJewelleryCheckout: value);
        break;
      case SecurityKeys.otpAddFunds:
        state = state.copyWith(otpAddFunds: value);
        break;
      case SecurityKeys.otpWithdrawFunds:
        state = state.copyWith(otpWithdrawFunds: value);
        break;
      case SecurityKeys.otpBuyGold:
        state = state.copyWith(otpBuyGold: value);
        break;
      case SecurityKeys.otpSellGold:
        state = state.copyWith(otpSellGold: value);
        break;
      case SecurityKeys.otpBuySilver:
        state = state.copyWith(otpBuySilver: value);
        break;
      case SecurityKeys.otpSellSilver:
        state = state.copyWith(otpSellSilver: value);
        break;
    }
  }
}

class SecurityScreen extends ConsumerWidget {
  const SecurityScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(securitySettingsProvider);
    final notifier = ref.read(securitySettingsProvider.notifier);

    return ProfileSectionScaffold(
      title: 'Security',
      iconAssetPath: 'assets/icons/profile/security.png',
      child:
          settings.isLoading
              ? const Center(
                child: CircularProgressIndicator(color: AyarTheme.gold),
              )
              : ListView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.only(bottom: 32),
                children: [
                  // Section title
                  Text(
                    'Security',
                    style: AyarTheme.title.copyWith(fontSize: 18),
                  ),
                  const SizedBox(height: 16),
                  // Face ID / Biometrics section
                  _SecuritySection(
                    title: 'Face ID / Biometrics',
                    children: [
                      _SecurityToggleRow(
                        label: 'App Startup',
                        value: settings.appStartupBiometric,
                        onChanged:
                            (value) => notifier.updateSetting(
                              SecurityKeys.biometricAppStartup,
                              value,
                            ),
                      ),
                      _SecurityToggleRow(
                        label: 'Vault Accessibility',
                        value: settings.vaultAccessBiometric,
                        isLast: true,
                        onChanged:
                            (value) => notifier.updateSetting(
                              SecurityKeys.biometricVaultAccess,
                              value,
                            ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  // OTP Verification section
                  _SecuritySection(
                    title: 'OTP Verification',
                    children: [
                      _SecurityToggleRow(
                        label: 'Jewellery Checkout',
                        value: settings.otpJewelleryCheckout,
                        onChanged:
                            (value) => notifier.updateSetting(
                              SecurityKeys.otpJewelleryCheckout,
                              value,
                            ),
                      ),
                      _SecurityToggleRow(
                        label: 'Add Funds',
                        value: settings.otpAddFunds,
                        onChanged:
                            (value) => notifier.updateSetting(
                              SecurityKeys.otpAddFunds,
                              value,
                            ),
                      ),
                      _SecurityToggleRow(
                        label: 'Withdraw Funds',
                        value: settings.otpWithdrawFunds,
                        onChanged:
                            (value) => notifier.updateSetting(
                              SecurityKeys.otpWithdrawFunds,
                              value,
                            ),
                      ),
                      _SecurityToggleRow(
                        label: 'Buy Gold',
                        value: settings.otpBuyGold,
                        onChanged:
                            (value) => notifier.updateSetting(
                              SecurityKeys.otpBuyGold,
                              value,
                            ),
                      ),
                      _SecurityToggleRow(
                        label: 'Sell Gold',
                        value: settings.otpSellGold,
                        onChanged:
                            (value) => notifier.updateSetting(
                              SecurityKeys.otpSellGold,
                              value,
                            ),
                      ),
                      _SecurityToggleRow(
                        label: 'Buy Silver',
                        value: settings.otpBuySilver,
                        onChanged:
                            (value) => notifier.updateSetting(
                              SecurityKeys.otpBuySilver,
                              value,
                            ),
                      ),
                      _SecurityToggleRow(
                        label: 'Sell Silver',
                        value: settings.otpSellSilver,
                        isLast: true,
                        onChanged:
                            (value) => notifier.updateSetting(
                              SecurityKeys.otpSellSilver,
                              value,
                            ),
                      ),
                    ],
                  ),
                ],
              ),
    );
  }
}

class _SecuritySection extends StatelessWidget {
  const _SecuritySection({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AyarTheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.05)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Section header
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Text(
              title,
              style: AyarTheme.body.copyWith(
                color: Colors.white54,
                fontSize:
                    20.sp, // Increased from 14 to 18.sp for better visibility
              ),
            ),
          ),
          // Toggle items
          ...children,
        ],
      ),
    );
  }
}

class _SecurityToggleRow extends StatelessWidget {
  const _SecurityToggleRow({
    required this.label,
    required this.value,
    required this.onChanged,
    this.isLast = false,
  });

  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  style: AyarTheme.body.copyWith(
                    color: Colors.white,
                    fontSize: 24,
                  ),
                ),
              ),
              Switch(
                value: value,
                onChanged: onChanged,
                activeColor: Colors.white,
                inactiveThumbColor: Colors.white,
                activeTrackColor: const Color(0xFF4CAF50), // Green
                inactiveTrackColor: Colors.white24,
                trackOutlineColor: WidgetStateProperty.all(Colors.transparent),
                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                thumbIcon: WidgetStateProperty.all(
                  const Icon(Icons.circle, size: 18, color: Colors.white),
                ),
              ),
            ],
          ),
        ),
        if (!isLast)
          Divider(
            color: Colors.white.withOpacity(0.05),
            height: 1,
            thickness: 1,
            indent: 16,
            endIndent: 16,
          ),
      ],
    );
  }
}
