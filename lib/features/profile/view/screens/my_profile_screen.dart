import 'package:ayar_app/core/providers/app_router_provider.dart';
import 'package:ayar_app/features/country/controller/country_controller.dart';
import 'package:ayar_app/features/profile/controller/customer_info_controller.dart';
import 'package:ayar_app/features/profile/data/customer_info_models.dart';
import 'package:ayar_app/features/profile/view/widgets/profile_components.dart';
import 'package:ayar_app/features/profile/view/widgets/profile_section_scaffold.dart';
import 'package:ayar_app/theme/ayar_theme.dart';
import 'package:ayar_app/widgets/ayar_button.dart';
import 'package:ayar_app/widgets/country_selector.dart';
import 'package:ayar_app/ui/ayar_material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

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

    Widget content;
    if (infoState.requiresAuth) {
      content = _ProfileAuthMessage(onLogin: () async {
        final router = ref.read(appRouterProvider);
        await router.openLoginSheet(context: context);
        if (!mounted) return;
        ref.read(customerInfoControllerProvider.notifier).load(force: true);
      });
    } else if (infoState.loading && info == null) {
      content = const Center(
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 60),
          child: CircularProgressIndicator(color: AyarTheme.gold),
        ),
      );
    } else if (infoState.error != null && info == null) {
      content = Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 60),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.error_outline, color: AyarTheme.danger),
              const SizedBox(height: 8),
              Text(
                infoState.error!,
                style: AyarTheme.body.copyWith(color: AyarTheme.textPrimary),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              AyarButton(
                label: 'Retry',
                expanded: false,
                onPressed: () => ref
                    .read(customerInfoControllerProvider.notifier)
                    .load(force: true),
              ),
            ],
          ),
        ),
      );
    } else {
      final resolvedInfo =
          info ??
          CustomerInfo(
            firstName: '—',
            lastName: '',
            phone: '${country.displayDialCode} —',
            email: '—',
          );
      content = SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ProfileSectionCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  CircleAvatar(
                    radius: 48,
                    backgroundColor: Colors.white.withOpacity(0.05),
                    backgroundImage:
                        resolvedInfo.pictureUrl?.isNotEmpty == true
                            ? NetworkImage(resolvedInfo.pictureUrl!)
                            : null,
                    onBackgroundImageError:
                        resolvedInfo.pictureUrl != null ? (_, __) {} : null,
                    child:
                        resolvedInfo.pictureUrl?.isNotEmpty == true
                            ? null
                            : const Icon(Icons.person, color: AyarTheme.gold),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    resolvedInfo.fullName,
                    style: AyarTheme.title.copyWith(fontSize: 20),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    resolvedInfo.verificationLabel,
                    style: AyarTheme.body.copyWith(color: AyarTheme.gold),
                  ),
                  const SizedBox(height: 20),
                  const ProfileDotDivider(),
                  const SizedBox(height: 24),
                  ProfileInfoField(
                    label: 'Full Name',
                    value: resolvedInfo.fullName,
                  ),
                  const SizedBox(height: 16),
                  ProfileInfoField(
                    label: 'Phone Number',
                    value: resolvedInfo.phone ?? '${country.displayDialCode} —',
                    leading: const CountrySelector(enableSelection: false),
                  ),
                  const SizedBox(height: 16),
                  ProfileInfoField(
                    label: 'Contact',
                    value: resolvedInfo.email ?? 'Not provided',
                  ),
                  const SizedBox(height: 16),
                  ProfileInfoField(
                    label: 'Civil ID Number',
                    value: resolvedInfo.civilId ?? 'Not provided',
                  ),
                  const SizedBox(height: 20),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Civil ID',
                      style: AyarTheme.hint.copyWith(color: Colors.white70),
                    ),
                  ),
                  const SizedBox(height: 10),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(18),
                    child: Container(
                      height: 180,
                      width: double.infinity,
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          colors: [Color(0xFF404040), Color(0xFF333333)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                      ),
                      child:
                          resolvedInfo.civilIdDownloadUrl?.isNotEmpty == true
                              ? Image.network(
                                resolvedInfo.civilIdDownloadUrl!,
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) => _CivilIdPlaceholder(
                                  label: 'Unable to load Civil ID preview',
                                ),
                              )
                              : const _CivilIdPlaceholder(
                                label: 'Civil ID Preview',
                              ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      );
    }

    return ProfileSectionScaffold(
      title: 'My Profile',
      icon: Icons.person_outline,
      actions: [
        IconButton(
          onPressed: info == null || infoState.requiresAuth || infoState.loading
              ? null
              : () => _openEditSheet(info),
          icon: const Icon(Icons.edit, color: AyarTheme.gold),
          tooltip: 'Edit profile',
        ),
      ],
      child: content,
    );
  }

  Future<void> _openEditSheet(CustomerInfo info) async {
    final result = await showModalBottomSheet<CustomerInfoUpdateRequest?>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(ctx).viewInsets.bottom,
          ),
          child: _EditProfileSheet(info: info),
        );
      },
    );
    if (!mounted || result == null) return;
    final error = await ref
        .read(customerInfoControllerProvider.notifier)
        .update(result);
    if (!mounted) return;
    if (error != null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(error),
      ));
    }
  }
}

class _ProfileAuthMessage extends StatelessWidget {
  const _ProfileAuthMessage({required this.onLogin});

  final VoidCallback onLogin;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 60, horizontal: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.lock_outline, color: AyarTheme.gold.withOpacity(0.8)),
            const SizedBox(height: 12),
            Text(
              'Please sign in to view your profile',
              style: AyarTheme.title.copyWith(fontSize: 18),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'Your personal details will appear here after you log in.',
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

class _CivilIdPlaceholder extends StatelessWidget {
  const _CivilIdPlaceholder({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(
        label,
        style: AyarTheme.body.copyWith(
          color: Colors.white70,
          letterSpacing: 0.2,
        ),
        textAlign: TextAlign.center,
      ),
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
                      onPressed: _saving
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
  });

  final TextEditingController controller;
  final String label;
  final TextInputType? keyboardType;
  final String? Function(String?)? validator;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AyarTheme.hint.copyWith(color: Colors.white70)),
        const SizedBox(height: 6),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          validator: validator,
          style: AyarTheme.body.copyWith(color: Colors.white),
          decoration: InputDecoration(
            filled: true,
            fillColor: Colors.white.withOpacity(0.04),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(18),
              borderSide: BorderSide(color: Colors.white.withOpacity(0.08)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(18),
              borderSide: BorderSide(color: AyarTheme.gold.withOpacity(0.6)),
            ),
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          ),
        ),
      ],
    );
  }
}
