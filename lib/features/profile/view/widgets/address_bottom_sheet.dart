import 'package:ayar_app/features/profile/data/profile_static_data.dart';
import 'package:ayar_app/theme/ayar_theme.dart';
import 'package:ayar_app/widgets/flag_prefix.dart';
import 'package:ayar_app/ui/ayar_material.dart';

String _line(ProfileAddress? address, int index) {
  if (address == null) return '';
  if (index < address.addressLines.length) {
    return address.addressLines[index];
  }
  return '';
}

class AddressBottomSheet extends StatefulWidget {
  const AddressBottomSheet({super.key, this.address});

  final ProfileAddress? address;

  static Future<void> show(BuildContext context, {ProfileAddress? address}) {
    return showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder:
          (ctx) => Padding(
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(ctx).viewInsets.bottom,
            ),
            child: AddressBottomSheet(address: address),
          ),
    );
  }

  bool get isEdit => address != null;

  @override
  State<AddressBottomSheet> createState() => _AddressBottomSheetState();
}

class _AddressBottomSheetState extends State<AddressBottomSheet> {
  late final TextEditingController _name;
  late final TextEditingController _phone;
  late final TextEditingController _title;
  late final TextEditingController _block;
  late final TextEditingController _street;
  late final TextEditingController _house;
  late final TextEditingController _apartment;
  late final TextEditingController _floor;
  late final TextEditingController _jadda;

  String _governorate = 'Al-Asimah';
  String _area = 'Sharq';

  @override
  void initState() {
    super.initState();
    final address = widget.address;
    _name = TextEditingController(text: address?.name ?? '');
    _phone = TextEditingController(text: address?.phone ?? '');
    _title = TextEditingController(text: _line(address, 0));
    _block = TextEditingController(text: _line(address, 2));
    _street = TextEditingController(text: _line(address, 1));
    _house = TextEditingController(text: _line(address, 3));
    _apartment = TextEditingController();
    _floor = TextEditingController();
    _jadda = TextEditingController();
  }

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _title.dispose();
    _block.dispose();
    _street.dispose();
    _house.dispose();
    _apartment.dispose();
    _floor.dispose();
    _jadda.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.address != null;
    final title =
        isEdit ? 'Edit Address Details' : 'Enter New Delivery Address';
    return Container(
      decoration: BoxDecoration(
        color: AyarTheme.charcoal,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
      ),
      padding: const EdgeInsets.fromLTRB(24, 28, 24, 32),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Text(title, style: AyarTheme.title.copyWith(fontSize: 20)),
                  const Spacer(),
                  IconButton(
                    onPressed: () => Navigator.of(context).maybePop(),
                    icon: const Icon(Icons.close, color: Colors.white70),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              _AyarInput(label: 'Full Name', controller: _name),
              const SizedBox(height: 12),
              _AyarInput(
                label: 'Phone Number',
                controller: _phone,
                prefix: const FlagPrefix(),
                keyboardType: TextInputType.phone,
              ),
              const SizedBox(height: 12),
              _AyarInput(label: 'Address Title', controller: _title),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _DropdownField(
                      label: 'Governorate',
                      value: _governorate,
                      items: const ['Al-Asimah', 'Hawalli', 'Farwaniya'],
                      onChanged:
                          (value) => setState(() => _governorate = value!),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _DropdownField(
                      label: 'Area',
                      value: _area,
                      items: const ['Sharq', 'Qibla', 'Mirqab'],
                      onChanged: (value) => setState(() => _area = value!),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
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
              const SizedBox(height: 12),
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
              const SizedBox(height: 12),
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
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.of(context).maybePop(),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AyarTheme.gold,
                    foregroundColor: AyarTheme.charcoal,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                  ),
                  child: Text(
                    'Continue',
                    style: AyarTheme.title.copyWith(fontSize: 16),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AyarInput extends StatelessWidget {
  const _AyarInput({
    required this.label,
    required this.controller,
    this.keyboardType,
    this.prefix,
  });

  final String label;
  final TextEditingController controller;
  final TextInputType? keyboardType;
  final Widget? prefix;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AyarTheme.hint.copyWith(color: Colors.white70)),
        const SizedBox(height: 6),
        Container(
          decoration: BoxDecoration(
            color: const Color(0xFF2F2F32),
            borderRadius: BorderRadius.circular(18),
          ),
          child: TextField(
            controller: controller,
            keyboardType: keyboardType,
            decoration: InputDecoration(
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 14,
              ),
              prefixIcon:
                  prefix == null
                      ? null
                      : Padding(
                        padding: const EdgeInsetsDirectional.only(
                          start: 12,
                          end: 8,
                        ),
                        child: prefix,
                      ),
            ),
            style: AyarTheme.body.copyWith(color: Colors.white),
          ),
        ),
      ],
    );
  }
}

class _DropdownField extends StatelessWidget {
  const _DropdownField({
    required this.label,
    required this.value,
    required this.items,
    required this.onChanged,
  });

  final String label;
  final String value;
  final List<String> items;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AyarTheme.hint.copyWith(color: Colors.white70)),
        const SizedBox(height: 6),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: const Color(0xFF2F2F32),
            borderRadius: BorderRadius.circular(18),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: value,
              isExpanded: true,
              dropdownColor: AyarTheme.surface,
              iconEnabledColor: Colors.white70,
              items:
                  items
                      .map(
                        (e) => DropdownMenuItem<String>(
                          value: e,
                          child: Text(
                            e,
                            style: AyarTheme.body.copyWith(color: Colors.white),
                          ),
                        ),
                      )
                      .toList(),
              onChanged: onChanged,
            ),
          ),
        ),
      ],
    );
  }
}
