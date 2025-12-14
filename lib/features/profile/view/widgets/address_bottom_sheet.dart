import 'package:ayar_app/features/country/controller/country_controller.dart';
import 'package:ayar_app/features/profile/data/address_models.dart';
import 'package:ayar_app/features/state/controller/state_controller.dart';
import 'package:ayar_app/features/state/model/state.dart' as state_model;
import 'package:ayar_app/theme/ayar_theme.dart';
import 'package:ayar_app/ui/ayar_material.dart';
import 'package:ayar_app/widgets/ayar_button.dart';
import 'package:ayar_app/widgets/country_selector.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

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
  late final TextEditingController _fullName;
  late final TextEditingController _phone;
  late final TextEditingController _addressTitle;
  late final TextEditingController _company;
  late final TextEditingController _area;
  late final TextEditingController _block;
  late final TextEditingController _street;
  late final TextEditingController _house;
  late final TextEditingController _apartment;
  late final TextEditingController _floor;
  late final TextEditingController _jadda;
  late final TextEditingController _email;
  final _formKey = GlobalKey<FormState>();
  bool _submitting = false;
  state_model.State? _selectedState;

  @override
  void initState() {
    super.initState();
    final address = widget.address;
    final prefilledName =
        [
          if (address?.firstName?.isNotEmpty == true) address?.firstName,
          if (address?.lastName?.isNotEmpty == true) address?.lastName,
        ].whereType<String>().join(' ');
    _fullName = TextEditingController(text: prefilledName);
    _phone = TextEditingController(text: address?.phoneNumber ?? '');
    _addressTitle = TextEditingController(text: address?.addressLine ?? '');
    _company = TextEditingController(text: address?.company ?? '');
    _area = TextEditingController(text: address?.city ?? '');
    _block = TextEditingController();
    _street = TextEditingController();
    _house = TextEditingController();
    _apartment = TextEditingController();
    _floor = TextEditingController();
    _jadda = TextEditingController();
    _email = TextEditingController(text: address?.email ?? '');
    
    // Note: We'll set _selectedState after states are loaded in build method
  }

  @override
  void dispose() {
    _fullName.dispose();
    _phone.dispose();
    _addressTitle.dispose();
    _company.dispose();
    _area.dispose();
    _block.dispose();
    _street.dispose();
    _house.dispose();
    _apartment.dispose();
    _floor.dispose();
    _jadda.dispose();
    _email.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.address != null;
    final title = isEdit ? 'Edit Address' : 'Enter New Delivery Address';
    
    // Watch selected country
    final country = ref.watch(countryControllerProvider).selected;
    
    // Watch states for the selected country
    final stateListState = ref.watch(stateListControllerProvider(country.id));
    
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
      decoration: BoxDecoration(
        color: AyarTheme.charcoal,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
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
                      title,
                      style: AyarTheme.title.copyWith(
                        fontSize: 32,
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
                const SizedBox(height: 24),
                _AyarInput(
                  label: 'Full Name',
                  controller: _fullName,
                  validator: _required,
                ),
                const SizedBox(height: 16),
                _AyarInput(
                  label: 'Phone Number',
                  controller: _phone,
                  keyboardType: TextInputType.phone,
                  validator: _required,
                  prefix: const CountrySelector(),
                ),
                const SizedBox(height: 16),
                _AyarInput(label: 'Address Title', controller: _addressTitle),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: _StateDropdownField(
                        label: 'State / Province',
                        selectedState: _selectedState,
                        states: stateListState.states,
                        loading: stateListState.loading,
                        onChanged: (state) {
                          setState(() {
                            _selectedState = state;
                          });
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _AyarInput(label: 'Area', controller: _area),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: _AyarInput(label: 'Block', controller: _block),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _AyarInput(label: 'Street', controller: _street),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: _AyarInput(
                        label: 'House / Building No.',
                        controller: _house,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _AyarInput(
                        label: 'Apartment',
                        controller: _apartment,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: _AyarInput(label: 'Floor', controller: _floor),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _AyarInput(label: 'Jadda', controller: _jadda),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                const SizedBox(height: 24),
                AyarButton(
                  label: isEdit ? 'Update Address' : 'Continue',
                  loading: _submitting,
                  onPressed: _submitting ? null : _submit,
                  textStyle: AyarTheme.title.copyWith(
                    fontSize: 28,
                    fontWeight: FontWeight.w700,
                    height: 18 / 28,
                    letterSpacing: 0,
                    color: AyarTheme.charcoal,
                  ),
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
    setState(() => _submitting = true);
    final nameParts = _fullName.text.trim().split(' ');
    final firstName = nameParts.isNotEmpty ? nameParts.first : '';
    final lastName =
        nameParts.length > 1 ? nameParts.sublist(1).join(' ') : null;
    final line1 = _composeAddress();
    final line2 = _composeAddress2();
    final req = AddressRequest(
      id: widget.address?.id,
      firstName: firstName,
      lastName: lastName,
      email: _email.text.trim().isEmpty ? null : _email.text.trim(),
      company: _company.text.trim().isNotEmpty ? _company.text.trim() : null,
      address1: line1.isEmpty ? null : line1,
      address2: line2.isEmpty ? null : line2,
      city: _area.text.trim().isEmpty ? null : _area.text.trim(),
      county: _selectedState?.name,
      stateProvinceId: _selectedState?.id,
      zipPostalCode: null,
      phoneNumber: _phone.text.trim(),
    );
    Navigator.of(context).pop(req);
  }

  String _composeAddress() {
    final parts = <String>[
      if (_addressTitle.text.trim().isNotEmpty) _addressTitle.text.trim(),
      if (_block.text.trim().isNotEmpty) 'Block ${_block.text.trim()}',
      if (_street.text.trim().isNotEmpty) 'Street ${_street.text.trim()}',
      if (_house.text.trim().isNotEmpty) 'House ${_house.text.trim()}',
    ];
    return parts.join(', ');
  }

  String _composeAddress2() {
    final parts = <String>[
      if (_apartment.text.trim().isNotEmpty) 'Apartment ${_apartment.text.trim()}',
      if (_floor.text.trim().isNotEmpty) 'Floor ${_floor.text.trim()}',
      if (_jadda.text.trim().isNotEmpty) 'Jadda ${_jadda.text.trim()}',
    ];
    return parts.join(', ');
  }
}

class _AyarInput extends StatelessWidget {
  const _AyarInput({
    required this.label,
    required this.controller,
    this.keyboardType,
    this.validator,
    this.prefix,
  });

  final String label;
  final TextEditingController controller;
  final TextInputType? keyboardType;
  final String? Function(String?)? validator;
  final Widget? prefix;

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
            height: 20 / 20,
            letterSpacing: 0,
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          validator: validator,
          style: AyarTheme.body.copyWith(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.w500,
          ),
          decoration: InputDecoration(
            filled: true,
            fillColor: const Color(0xFF312F30),
            prefixIcon: prefix != null
                ? Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: prefix,
                  )
                : null,
            prefixIconConstraints:
                const BoxConstraints(minWidth: 0, minHeight: 0),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(color: Colors.white.withOpacity(0.08)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(color: AyarTheme.gold.withOpacity(0.6)),
            ),
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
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
  });

  final String label;
  final state_model.State? selectedState;
  final List<state_model.State> states;
  final bool loading;
  final ValueChanged<state_model.State?> onChanged;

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
            height: 20 / 20,
            letterSpacing: 0,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: const Color(0xFF312F30),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: Colors.white.withOpacity(0.08)),
          ),
          child: loading
              ? const Padding(
                  padding: EdgeInsets.symmetric(vertical: 16),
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
              : DropdownButtonHideUnderline(
                  child: DropdownButton<state_model.State>(
                    value: selectedState,
                    hint: Text(
                      'Select State',
                      style: AyarTheme.body.copyWith(color: Colors.white70),
                    ),
                    isExpanded: true,
                    dropdownColor: const Color(0xFF312F30),
                    icon: const Icon(Icons.keyboard_arrow_down, color: Colors.white),
                    items: states.isEmpty
                        ? [
                            DropdownMenuItem<state_model.State>(
                              value: null,
                              enabled: false,
                              child: Text(
                                'No states available',
                                style: AyarTheme.body.copyWith(
                                  color: Colors.white54,
                                ),
                              ),
                            ),
                          ]
                        : states
                            .map(
                              (state) => DropdownMenuItem<state_model.State>(
                                value: state,
                                child: Text(
                                  state.name,
                                  style: AyarTheme.body.copyWith(color: Colors.white),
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
