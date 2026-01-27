import 'dart:convert';
import 'dart:io';

import 'package:ayar_app/features/country/controller/country_controller.dart';
import 'package:ayar_app/features/profile/data/address_models.dart';
import 'package:ayar_app/features/state/controller/state_controller.dart';
import 'package:ayar_app/features/state/model/state.dart' as state_model;
import 'package:ayar_app/theme/ayar_theme.dart';
import 'package:ayar_app/ui/ayar_material.dart';
import 'package:ayar_app/widgets/ayar_button.dart';
import 'package:ayar_app/widgets/country_selector.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// #region agent log
void _log(
  String location,
  String message,
  Map<String, dynamic> data, {
  String? hypothesisId,
}) {
  try {
    final logFile = File(
      '/Users/naveenchoudhary/Documents/AyarApp/ayar_app/.cursor/debug.log',
    );
    final entry = jsonEncode({
      'timestamp': DateTime.now().millisecondsSinceEpoch,
      'location': location,
      'message': message,
      'data': data,
      'sessionId': 'debug-session',
      'runId': 'run1',
      if (hypothesisId != null) 'hypothesisId': hypothesisId,
    });
    logFile.writeAsStringSync('$entry\n', mode: FileMode.append);
  } catch (_) {}
}
// #endregion

class AddressBottomSheet extends ConsumerStatefulWidget {
  const AddressBottomSheet({super.key, this.address});

  final CustomerAddress? address;

  static Future<AddressRequest?> show(
    BuildContext context, {
    CustomerAddress? address,
  }) {
    return showModalBottomSheet<AddressRequest?>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(ctx).viewInsets.bottom,
          ),
          child: AddressBottomSheet(address: address),
        );
      },
    );
  }

  bool get isEdit => address != null;

  @override
  ConsumerState<AddressBottomSheet> createState() => _AddressBottomSheetState();
}

class _AddressBottomSheetState extends ConsumerState<AddressBottomSheet> {
  late final TextEditingController _firstName;
  late final TextEditingController _lastName;
  late final TextEditingController _phone;
  late final TextEditingController _email;
  late final TextEditingController _city;
  late final TextEditingController _address1;
  late final TextEditingController _address2;
  final _formKey = GlobalKey<FormState>();
  bool _submitting = false;
  state_model.State? _selectedState;

  /// If [phoneNumber] is in "countryId:number" format, returns the number part only.
  static String _phoneForDisplay(String? phoneNumber) {
    if (phoneNumber == null || phoneNumber.isEmpty) return '';
    final colonIndex = phoneNumber.indexOf(':');
    if (colonIndex >= 0 && colonIndex < phoneNumber.length - 1) {
      return phoneNumber.substring(colonIndex + 1).trim();
    }
    return phoneNumber.trim();
  }

  @override
  void initState() {
    super.initState();
    final address = widget.address;
    _firstName = TextEditingController(text: address?.firstName ?? '');
    _lastName = TextEditingController(text: address?.lastName ?? '');
    _phone = TextEditingController(text: _phoneForDisplay(address?.phoneNumber));
    _email = TextEditingController(text: address?.email ?? '');
    _city = TextEditingController(text: address?.city ?? '');
    _address1 = TextEditingController(text: address?.address1 ?? '');
    _address2 = TextEditingController(text: address?.address2 ?? '');

    // Reset selected state when adding new address
    if (address == null) {
      _selectedState = null;
    }
    // Note: We'll set _selectedState from address after states are loaded in build method
  }

  @override
  void dispose() {
    _firstName.dispose();
    _lastName.dispose();
    _phone.dispose();
    _email.dispose();
    _city.dispose();
    _address1.dispose();
    _address2.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.address != null;
    final title = isEdit ? 'Edit Address' : 'Enter New Delivery Address';

    // Watch selected country
    final countryState = ref.watch(countryControllerProvider);
    final country = countryState.selected;

    debugPrint(
      '[AddressBottomSheet] Selected country: ${country.name} (id: ${country.id})',
    );

    // Watch states for the selected country
    final stateListState = ref.watch(stateListControllerProvider(country.id));

    debugPrint(
      '[AddressBottomSheet] States loading: ${stateListState.loading}',
    );
    debugPrint(
      '[AddressBottomSheet] States count: ${stateListState.states.length}',
    );
    debugPrint(
      '[AddressBottomSheet] States error: ${stateListState.errorMessage}',
    );

    // Initialize selected state from address if editing
    if (isEdit &&
        _selectedState == null &&
        widget.address?.stateProvinceId != null &&
        stateListState.states.isNotEmpty) {
      try {
        final matchingState = stateListState.states.firstWhere(
          (s) => s.id == widget.address!.stateProvinceId,
        );
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) {
            setState(() {
              _selectedState = matchingState;
            });
          }
        });
      } catch (_) {
        // State not found, leave as null
      }
    }

    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.85,
      ),
      decoration: BoxDecoration(
        color: const Color(0xFF404040),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
      ),
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Text(
                  title,
                  style: AyarTheme.title.copyWith(
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                    height: 1,
                    letterSpacing: 0.2,
                    color: Colors.white,
                  ),
                ),
                const Spacer(),
                IconButton(
                  onPressed: () => Navigator.of(context).maybePop(),
                  icon: Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white70, width: 1.2),
                    ),
                    padding: const EdgeInsets.all(6),
                    child: const Icon(
                      Icons.close,
                      color: Colors.white70,
                      size: 16,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Flexible(
              child: SingleChildScrollView(
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: _AyarInput(
                              label: 'First Name',
                              controller: _firstName,
                              validator: _required,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _AyarInput(
                              label: 'Last Name',
                              controller: _lastName,
                              validator: _required,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      _AyarInput(
                        label: 'Phone Number',
                        controller: _phone,
                        keyboardType: TextInputType.phone,
                        validator: _required,
                        prefix: const CountrySelector(),
                        maxLength: 8,
                      ),
                      const SizedBox(height: 12),
                      _AyarInput(
                        label: 'Email',
                        controller: _email,
                        keyboardType: TextInputType.emailAddress,
                        validator: _required,
                      ),
                      const SizedBox(height: 12),
                      _StateDropdownField(
                        label: 'State / Province',
                        selectedState: _selectedState,
                        states: stateListState.states,
                        loading: stateListState.loading,
                        errorMessage: stateListState.errorMessage,
                        onRetry: () {
                          ref
                              .read(
                                stateListControllerProvider(
                                  country.id,
                                ).notifier,
                              )
                              .refresh();
                        },
                        onChanged: (state) {
                          setState(() {
                            _selectedState = state;
                          });
                        },
                      ),
                      const SizedBox(height: 12),
                      _AyarInput(
                        label: 'City',
                        controller: _city,
                        validator: _required,
                      ),
                      const SizedBox(height: 12),
                      _AyarInput(
                        label: 'Address 1',
                        controller: _address1,
                        validator: _required,
                      ),
                      const SizedBox(height: 12),
                      _AyarInput(label: 'Address 2', controller: _address2),
                      const SizedBox(height: 16),
                      AyarButton(
                        label: isEdit ? 'Update Address' : 'Add Address',
                        loading: _submitting,
                        onPressed: _submitting ? null : _submit,
                        textStyle: AyarTheme.title.copyWith(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          height: 1,
                          letterSpacing: 0,
                          color: AyarTheme.charcoal,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String? _required(String? value) {
    if (value == null || value.trim().isEmpty) return 'Required';
    return null;
  }

  void _submit() {
    // #region agent log
    _log(
      'address_bottom_sheet.dart:_submit',
      'Submit button pressed',
      {'isEdit': widget.address != null, 'addressId': widget.address?.id},
      hypothesisId: 'A',
    );
    // #endregion

    final isValid = _formKey.currentState!.validate();
    // #region agent log
    _log(
      'address_bottom_sheet.dart:_submit',
      'Form validation result',
      {'isValid': isValid},
      hypothesisId: 'A',
    );
    // #endregion

    if (!isValid) return;

    setState(() => _submitting = true);

    final countryState = ref.read(countryControllerProvider);
    final country = countryState.selected;

    // #region agent log
    _log(
      'address_bottom_sheet.dart:_submit',
      'Form data before request creation',
      {
        'firstName': _firstName.text.trim(),
        'lastName': _lastName.text.trim(),
        'phoneNumber': _phone.text.trim(),
        'email': _email.text.trim(),
        'address1': _address1.text.trim(),
        'address2': _address2.text.trim(),
        'city': _city.text.trim(),
        'selectedStateId': _selectedState?.id,
        'selectedStateName': _selectedState?.name,
        'countryId': country.id,
        'countryName': country.name,
      },
      hypothesisId: 'B,C',
    );
    // #endregion

    // Phone number is always sent as dialCode:phoneNumber (e.g. 965:99999999)
    final phoneValue = _phone.text.trim();
    final dialCode = country.normalizedDialCode;
    final phoneNumberWithCountry =
        phoneValue.isNotEmpty ? '$dialCode:$phoneValue' : null;

    final req = AddressRequest(
      id: widget.address?.id,
      firstName: _firstName.text.trim(),
      lastName: _lastName.text.trim(),
      email: _email.text.trim(),
      countryId: country.id,
      stateProvinceId: _selectedState?.id,
      county: _selectedState?.name,
      city: _city.text.trim(),
      address1: _address1.text.trim(),
      address2: _address2.text.trim().isEmpty ? null : _address2.text.trim(),
      phoneNumber: phoneNumberWithCountry,
    );

    // #region agent log
    _log(
      'address_bottom_sheet.dart:_submit',
      'AddressRequest created',
      {'requestJson': req.toJson()},
      hypothesisId: 'D',
    );
    // #endregion

    // #region agent log
    _log(
      'address_bottom_sheet.dart:_submit',
      'Popping bottom sheet with request',
      {},
      hypothesisId: 'A',
    );
    // #endregion

    Navigator.of(context).pop(req);
  }
}

class _AyarInput extends StatelessWidget {
  const _AyarInput({
    required this.label,
    required this.controller,
    this.keyboardType,
    this.validator,
    this.prefix,
    this.maxLength,
  });

  final String label;
  final TextEditingController controller;
  final TextInputType? keyboardType;
  final String? Function(String?)? validator;
  final Widget? prefix;
  final int? maxLength;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AyarTheme.hint.copyWith(
            color: const Color(0xFFD9D9D9),
            fontSize: 21,
            fontWeight: FontWeight.w400,
            height: 20 / 20,
            letterSpacing: 0,
          ),
        ),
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
          style: AyarTheme.body.copyWith(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.w500,
          ),
          decoration: InputDecoration(
            filled: true,
            fillColor: const Color(0xFF312F30),
            counterText: '',
            prefixIcon:
                prefix != null
                    ? Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: prefix,
                    )
                    : null,
            prefixIconConstraints: const BoxConstraints(
              minWidth: 0,
              minHeight: 0,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(color: Colors.white.withOpacity(0.00)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(color: AyarTheme.gold.withOpacity(0.6)),
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 12,
            ),
          ),
        ),
      ],
    );
  }
}

class _StateDropdownField extends StatelessWidget {
  const _StateDropdownField({
    required this.label,
    required this.selectedState,
    required this.states,
    required this.loading,
    required this.onChanged,
    this.errorMessage,
    this.onRetry,
  });

  final String label;
  final state_model.State? selectedState;
  final List<state_model.State> states;
  final bool loading;
  final ValueChanged<state_model.State?> onChanged;
  final String? errorMessage;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AyarTheme.hint.copyWith(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.w400,
            height: 1,
            letterSpacing: 0,
          ),
        ),
        const SizedBox(height: 6),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: const Color(0xFF312F30),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color:
                  errorMessage != null
                      ? Colors.red.withOpacity(0.5)
                      : Colors.white.withOpacity(0.08),
            ),
          ),
          child:
              loading
                  ? const Padding(
                    padding: EdgeInsets.symmetric(vertical: 12),
                    child: Center(
                      child: SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white70,
                        ),
                      ),
                    ),
                  )
                  : errorMessage != null
                  ? Padding(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Failed to load states',
                            style: AyarTheme.body.copyWith(
                              color: Colors.red.shade300,
                              fontSize: 14,
                            ),
                          ),
                        ),
                        if (onRetry != null)
                          GestureDetector(
                            onTap: onRetry,
                            child: const Icon(
                              Icons.refresh,
                              color: Colors.white70,
                              size: 20,
                            ),
                          ),
                      ],
                    ),
                  )
                  : DropdownButtonHideUnderline(
                    child: DropdownButton<state_model.State>(
                      value: selectedState,
                      hint: Text(
                        states.isEmpty ? 'No states available' : 'Select State',
                        style: AyarTheme.body.copyWith(
                          color: Colors.white70,
                          fontSize: 16,
                        ),
                      ),
                      isExpanded: true,
                      dropdownColor: const Color(0xFF312F30),
                      icon: const Icon(
                        Icons.keyboard_arrow_down,
                        color: Colors.white,
                      ),
                      items:
                          states
                              .map(
                                (state) => DropdownMenuItem<state_model.State>(
                                  value: state,
                                  child: Text(
                                    state.name,
                                    style: AyarTheme.body.copyWith(
                                      color: Colors.white,
                                      fontSize: 16,
                                    ),
                                  ),
                                ),
                              )
                              .toList(),
                      onChanged: states.isEmpty ? null : onChanged,
                    ),
                  ),
        ),
      ],
    );
  }
}
