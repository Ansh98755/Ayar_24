import 'package:ayar_app/core/providers/app_router_provider.dart';
import 'package:ayar_app/features/country/controller/country_controller.dart';
import 'package:ayar_app/features/country/model/country.dart';
import 'package:ayar_app/features/profile/controller/customer_info_controller.dart';
import 'package:ayar_app/features/profile/data/customer_info_models.dart';
import 'package:ayar_app/features/profile/view/widgets/profile_components.dart';
import 'package:ayar_app/theme/ayar_theme.dart';
import 'package:ayar_app/utils/url_helper.dart';
import 'package:ayar_app/features/chat/view/gold_gpt_bottom_sheet.dart';
import 'package:ayar_app/features/main_screen/widgets/main_screen_app_bar.dart';
import 'package:ayar_app/features/notifications/notification_launcher.dart';
import 'package:ayar_app/widgets/ayar_button.dart';
import 'package:ayar_app/ui/ayar_material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class MyProfileScreen extends ConsumerStatefulWidget {
  const MyProfileScreen({super.key});

  @override
  ConsumerState<MyProfileScreen> createState() => _MyProfileScreenState();
}

class _MyProfileScreenState extends ConsumerState<MyProfileScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref.read(customerInfoControllerProvider.notifier).load();
    });
  }

  @override
  Widget build(BuildContext context) {
    final country = ref.watch(countryControllerProvider).selected;
    final infoState = ref.watch(customerInfoControllerProvider);
    final info = infoState.info;

    return Scaffold(
      backgroundColor: AyarTheme.charcoal,
      body: Column(
        children: [
          // MainScreenAppBar - matches collection tab positioning exactly
          MainScreenAppBar(
            onBellTap: () => NotificationLauncher.open(context),
            onGoldTap: () => GoldGptBottomSheet.show(context),
          ),
          // Simple app bar with only back button
          const _ProfileAppBar(),
          // Content
          Expanded(child: _buildContent(infoState, info, country)),
        ],
      ),
    );
  }

  Widget _buildContent(
    CustomerInfoState infoState,
    CustomerInfo? info,
    Country country,
  ) {
    if (infoState.requiresAuth) {
      return _ProfileAuthMessage(
        onLogin: () async {
          final router = ref.read(appRouterProvider);
          await router.openLoginSheet(context: context);
          if (!mounted) return;
          ref.read(customerInfoControllerProvider.notifier).load(force: true);
        },
      );
    }

    if (infoState.loading && info == null) {
      return const Center(
        child: CircularProgressIndicator(color: AyarTheme.gold),
      );
    }

    if (infoState.error != null && info == null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.error_outline, color: AyarTheme.danger, size: 48),
              const SizedBox(height: 12),
              Text(
                infoState.error!,
                style: AyarTheme.body.copyWith(color: AyarTheme.textPrimary),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              AyarButton(
                label: 'Retry',
                expanded: false,
                onPressed:
                    () => ref
                        .read(customerInfoControllerProvider.notifier)
                        .load(force: true),
              ),
            ],
          ),
        ),
      );
    }

    final resolvedInfo =
        info ??
        CustomerInfo(
          firstName: '—',
          lastName: '',
          phone: '${country.displayDialCode} —',
          email: '—',
        );

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          // Profile Avatar with gold border
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: AyarTheme.gold, width: 3),
            ),
            child: CircleAvatar(
              radius: 56,
              backgroundColor: const Color(0xFF2A2A2A),
              backgroundImage:
                  resolvedInfo.pictureUrl?.isNotEmpty == true
                      ? NetworkImage(resolvedInfo.pictureUrl!)
                      : null,
              onBackgroundImageError:
                  resolvedInfo.pictureUrl != null ? (_, __) {} : null,
              child:
                  resolvedInfo.pictureUrl?.isNotEmpty == true
                      ? null
                      : Icon(Icons.person, color: AyarTheme.gold, size: 52),
            ),
          ),
          const SizedBox(height: 16),
          // Name
          Text(
            _capitalizeWords(resolvedInfo.fullName),
            style: TextStyle(
              fontFamily: AyarTheme.primaryFontFamily,
              fontSize: 24,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
            textAlign: TextAlign.center,
          ),

          // Verification Status
          Text(
            resolvedInfo.verificationLabel,
            style: TextStyle(
              fontFamily: AyarTheme.primaryFontFamily,
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          // Dotted Divider
          const ProfileDotDivider(),
          const SizedBox(height: 24),
          // Full Name Field
          _ProfileField(label: 'Full Name', value: resolvedInfo.fullName),
          const SizedBox(height: 20),
          // Phone Number Field
          _ProfileField(
            label: 'Phone Number',
            child: Row(
              children: [
                // Country flag
                Container(
                  width: 48,
                  height: 32,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(6),
                    color: Colors.white,
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: _buildCountryFlag(country.iso),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    resolvedInfo.phone ?? '—',
                    style: AyarTheme.body.copyWith(
                      color: Colors.white,
                      fontSize: 22,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          // Contact/Email Field
          _ProfileField(
            label: 'Contact',
            value: resolvedInfo.email ?? 'Not provided',
          ),
          const SizedBox(height: 20),
          // Civil ID Number Field
          _ProfileField(
            label: 'Civil ID Number',
            value: resolvedInfo.civilId ?? 'Not provided',
          ),
          const SizedBox(height: 20),
          // Civil ID Label
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'Civil ID',
              style: TextStyle(
                fontFamily: AyarTheme.primaryFontFamily,
                fontSize: 20,
                fontWeight: FontWeight.w400,
                color: Colors.white70,
                height: 1.0, // line-height: 20px / font-size: 20px = 1.0
              ),
            ),
          ),
          const SizedBox(height: 10),
          // Civil ID Image Preview
          _CivilIdPreview(
            civilIdUrl: resolvedInfo.civilIdDownloadUrl,
            civilIdNumber: resolvedInfo.civilId,
          ),
          const SizedBox(height: 40),
        ],
      ),
    );
  }

  String _capitalizeWords(String text) {
    if (text.isEmpty) return text;
    return text
        .split(' ')
        .map((word) {
          if (word.isEmpty) return word;
          return word[0].toUpperCase() + word.substring(1).toLowerCase();
        })
        .join(' ');
  }

  Widget _buildCountryFlag(String iso) {
    final upperIso = iso.toUpperCase();

    // Use image assets for UK and Kuwait flags
    if (upperIso == 'KW') {
      return Image.asset(
        'assets/icons/flag_kuwait.png',
        width: 48,
        height: 32,
        fit: BoxFit.cover,
        errorBuilder:
            (_, __, ___) => Center(
              child: Text(
                _isoToFlagEmoji(iso),
                style: const TextStyle(fontSize: 20),
              ),
            ),
      );
    }

    if (upperIso == 'GB' || upperIso == 'UK') {
      return Image.asset(
        'assets/icons/flag_uk.png',
        width: 48,
        height: 32,
        fit: BoxFit.cover,
        errorBuilder:
            (_, __, ___) => Center(
              child: Text(
                _isoToFlagEmoji(iso),
                style: const TextStyle(fontSize: 20),
              ),
            ),
      );
    }

    // Fallback to emoji for other countries
    return Center(
      child: Text(_isoToFlagEmoji(iso), style: const TextStyle(fontSize: 20)),
    );
  }
}

String _isoToFlagEmoji(String iso) {
  if (iso.length != 2) return '🏳️';
  final upper = iso.toUpperCase();
  final first = upper.codeUnitAt(0) - 0x41 + 0x1F1E6;
  final second = upper.codeUnitAt(1) - 0x41 + 0x1F1E6;
  return String.fromCharCodes([first, second]);
}

class _ProfileAppBar extends StatelessWidget {
  const _ProfileAppBar();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
      child: Row(
        children: [
          // Back button
          IconButton(
            onPressed: () => Navigator.of(context).maybePop(),
            icon: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.08),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.chevron_left,
                color: Colors.white,
                size: 28,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProfileAuthMessage extends StatelessWidget {
  const _ProfileAuthMessage({required this.onLogin});

  final VoidCallback onLogin;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.lock_outline,
              color: AyarTheme.gold.withOpacity(0.8),
              size: 52,
            ),
            const SizedBox(height: 16),
            Text(
              'Please sign in to view your profile',
              style: AyarTheme.title.copyWith(fontSize: 18),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'Your personal details will appear here after you log in.',
              style: AyarTheme.body.copyWith(color: Colors.white70),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            AyarButton(label: 'Sign in', expanded: false, onPressed: onLogin),
          ],
        ),
      ),
    );
  }
}

class _CivilIdPreview extends StatelessWidget {
  const _CivilIdPreview({this.civilIdUrl, this.civilIdNumber});

  final String? civilIdUrl;
  final String? civilIdNumber;

  @override
  Widget build(BuildContext context) {
    final hasImage = civilIdUrl != null && civilIdUrl!.isNotEmpty;

    // Debug logging
    if (kDebugMode) {
      debugPrint('[CivilIdPreview] civilIdUrl: $civilIdUrl');
      debugPrint('[CivilIdPreview] hasImage: $hasImage');
      if (civilIdUrl != null && civilIdUrl!.isNotEmpty) {
        final fullUrl = UrlHelper.buildFullUrl(civilIdUrl);
        debugPrint('[CivilIdPreview] fullUrl: $fullUrl');
      }
    }

    return Container(
      height: 200,
      width: double.infinity,
      decoration: BoxDecoration(
        color: const Color(0xFF2E2E2E),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.1)),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child:
            hasImage
                ? Stack(
                  fit: StackFit.expand,
                  children: [
                    // Civil ID Image
                    Image.network(
                      UrlHelper.buildFullUrl(civilIdUrl),
                      fit: BoxFit.cover,
                      loadingBuilder: (context, child, loadingProgress) {
                        if (loadingProgress == null) return child;
                        return Container(
                          color: const Color(0xFF2E2E2E),
                          child: Center(
                            child: CircularProgressIndicator(
                              color: AyarTheme.gold,
                              value:
                                  loadingProgress.expectedTotalBytes != null
                                      ? loadingProgress.cumulativeBytesLoaded /
                                          loadingProgress.expectedTotalBytes!
                                      : null,
                            ),
                          ),
                        );
                      },
                      errorBuilder: (context, error, stackTrace) {
                        return _buildPlaceholder(
                          label: 'Unable to load Civil ID',
                          showNumber: civilIdNumber,
                        );
                      },
                    ),
                    // Civil ID Number overlay (if available)
                    if (civilIdNumber != null && civilIdNumber!.isNotEmpty)
                      Positioned(
                        bottom: 0,
                        left: 0,
                        right: 0,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Colors.transparent,
                                Colors.black.withOpacity(0.8),
                              ],
                            ),
                          ),
                          child: Text(
                            'ID: $civilIdNumber',
                            style: AyarTheme.body.copyWith(
                              color: Colors.white,
                              fontSize:
                                  16.sp, // Increased from 12 to 16.sp for better visibility
                              fontWeight: FontWeight.w500,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ),
                  ],
                )
                : _buildPlaceholder(
                  label: 'No Civil ID uploaded',
                  showNumber: civilIdNumber,
                ),
      ),
    );
  }

  Widget _buildPlaceholder({required String label, String? showNumber}) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF5D6C8D), Color(0xFF2E3B52)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.credit_card, color: Colors.white38, size: 48),
            const SizedBox(height: 12),
            Text(
              label,
              style: AyarTheme.body.copyWith(
                color: Colors.white70,
                fontSize:
                    18.sp, // Increased from 14 to 18.sp for better visibility
              ),
              textAlign: TextAlign.center,
            ),
            if (showNumber != null && showNumber.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                'ID: $showNumber',
                style: AyarTheme.body.copyWith(
                  color: Colors.white54,
                  fontSize:
                      16.sp, // Increased from 12 to 16.sp for better visibility
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ProfileField extends StatelessWidget {
  const _ProfileField({required this.label, this.value, this.child});

  final String label;
  final String? value;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontFamily: AyarTheme.primaryFontFamily,
            fontSize: 20,
            fontWeight: FontWeight.w400,
            color: const Color(0xFFD9D9D9),
            height: 1.0, // line-height: 20px / font-size: 20px = 1.0
          ),
        ),
        const SizedBox(height: 10),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
          decoration: BoxDecoration(
            color: const Color(0xFF404040),
            borderRadius: BorderRadius.circular(10),
          ),
          child:
              child ??
              Text(
                value ?? '',
                style: AyarTheme.body.copyWith(
                  color: Colors.white,
                  fontSize: 22,
                ),
              ),
        ),
      ],
    );
  }
}

class _EditProfileSheet extends StatefulWidget {
  const _EditProfileSheet({required this.info});

  final CustomerInfo info;

  @override
  State<_EditProfileSheet> createState() => _EditProfileSheetState();
}

class _EditProfileSheetState extends State<_EditProfileSheet> {
  late final TextEditingController _firstName;
  late final TextEditingController _lastName;
  late final TextEditingController _email;
  late final TextEditingController _phone;
  late final TextEditingController _street1;
  late final TextEditingController _street2;
  late final TextEditingController _city;
  late final TextEditingController _county;
  late final TextEditingController _zip;
  final _formKey = GlobalKey<FormState>();
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final info = widget.info;
    _firstName = TextEditingController(text: info.firstName ?? '');
    _lastName = TextEditingController(text: info.lastName ?? '');
    _email = TextEditingController(text: info.email ?? '');
    _phone = TextEditingController(text: info.phone ?? '');
    _street1 = TextEditingController(text: info.streetAddress ?? '');
    _street2 = TextEditingController(text: info.streetAddress2 ?? '');
    _city = TextEditingController(text: info.city ?? '');
    _county = TextEditingController(text: info.county ?? '');
    _zip = TextEditingController(text: info.zipPostalCode ?? '');
  }

  @override
  void dispose() {
    _firstName.dispose();
    _lastName.dispose();
    _email.dispose();
    _phone.dispose();
    _street1.dispose();
    _street2.dispose();
    _city.dispose();
    _county.dispose();
    _zip.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AyarTheme.charcoal,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      ),
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Text(
                      'Edit Profile',
                      style: AyarTheme.title.copyWith(fontSize: 20),
                    ),
                    const Spacer(),
                    IconButton(
                      onPressed:
                          _saving
                              ? null
                              : () => Navigator.of(context).maybePop(),
                      icon: const Icon(Icons.close, color: Colors.white70),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                _Input(
                  controller: _firstName,
                  label: 'First Name',
                  validator: _required,
                ),
                const SizedBox(height: 12),
                _Input(controller: _lastName, label: 'Last Name'),
                const SizedBox(height: 12),
                _Input(
                  controller: _email,
                  label: 'Email',
                  keyboardType: TextInputType.emailAddress,
                ),
                const SizedBox(height: 12),
                _Input(
                  controller: _phone,
                  label: 'Phone',
                  keyboardType: TextInputType.phone,
                  validator: _required,
                  maxLength: 8,
                ),
                const SizedBox(height: 12),
                _Input(controller: _street1, label: 'Street Address'),
                const SizedBox(height: 12),
                _Input(controller: _street2, label: 'Street Address 2'),
                const SizedBox(height: 12),
                _Input(controller: _city, label: 'City'),
                const SizedBox(height: 12),
                _Input(controller: _county, label: 'County'),
                const SizedBox(height: 12),
                _Input(controller: _zip, label: 'Zip/Postal Code'),
                const SizedBox(height: 18),
                AyarButton(
                  label: 'Save Changes',
                  loading: _saving,
                  onPressed: _saving ? null : _submit,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String? _required(String? value) {
    if (value == null || value.trim().isEmpty) return 'Required';
    return null;
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    final req = CustomerInfoUpdateRequest(
      firstName: _firstName.text.trim(),
      lastName: _lastName.text.trim(),
      email: _email.text.trim().isEmpty ? null : _email.text.trim(),
      phone: _phone.text.trim(),
      streetAddress: _street1.text.trim().isEmpty ? null : _street1.text.trim(),
      streetAddress2:
          _street2.text.trim().isEmpty ? null : _street2.text.trim(),
      city: _city.text.trim().isEmpty ? null : _city.text.trim(),
      county: _county.text.trim().isEmpty ? null : _county.text.trim(),
      zipPostalCode: _zip.text.trim().isEmpty ? null : _zip.text.trim(),
    );
    Navigator.of(context).pop(req);
  }
}

class _Input extends StatelessWidget {
  const _Input({
    required this.controller,
    required this.label,
    this.keyboardType,
    this.validator,
    this.maxLength,
  });

  final TextEditingController controller;
  final String label;
  final TextInputType? keyboardType;
  final String? Function(String?)? validator;
  final int? maxLength;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AyarTheme.body.copyWith(color: Colors.white70)),
        const SizedBox(height: 6),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          validator: validator,
          maxLength: maxLength,
          inputFormatters:
              maxLength != null && keyboardType == TextInputType.phone
                  ? [FilteringTextInputFormatter.digitsOnly]
                  : null,
          style: AyarTheme.body.copyWith(color: Colors.white),
          decoration: InputDecoration(
            filled: true,
            fillColor: Colors.white.withOpacity(0.04),
            counterText: '',
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(18),
              borderSide: BorderSide(color: Colors.white.withOpacity(0.08)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(18),
              borderSide: BorderSide(color: AyarTheme.gold.withOpacity(0.6)),
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 14,
            ),
          ),
        ),
      ],
    );
  }
}
