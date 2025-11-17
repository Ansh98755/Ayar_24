import 'package:ayar_app/features/profile/data/profile_static_data.dart';
import 'package:ayar_app/theme/ayar_theme.dart';
import 'package:ayar_app/widgets/flag_prefix.dart';
import 'package:ayar_app/ui/ayar_material.dart';

const List<String> _kBankOptions = [
  'Central Bank Of Kuwait',
  'National Bank Of Kuwait',
  'Kuwait Finance House',
  'Burgan Bank',
];

class BankAccountBottomSheet extends StatefulWidget {
  const BankAccountBottomSheet({super.key, this.account});

  final PersonalBankAccount? account;

  bool get isEditing => account != null;

  static Future<void> show(
    BuildContext context, {
    PersonalBankAccount? account,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder:
          (ctx) => Padding(
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(ctx).viewInsets.bottom,
            ),
            child: BankAccountBottomSheet(account: account),
          ),
    );
  }

  @override
  State<BankAccountBottomSheet> createState() => _BankAccountBottomSheetState();
}

class _BankAccountBottomSheetState extends State<BankAccountBottomSheet> {
  late final TextEditingController _holderController;
  late final TextEditingController _phoneController;
  late final TextEditingController _ibanController;
  late final TextEditingController _confirmIbanController;
  late String _selectedBank;
  late List<String> _bankOptions;

  @override
  void initState() {
    super.initState();
    final account = widget.account;
    _holderController = TextEditingController(text: account?.accountHolder);
    _phoneController = TextEditingController();
    _ibanController = TextEditingController(text: account?.iban);
    _confirmIbanController = TextEditingController(text: account?.iban);
    _bankOptions = List<String>.from(_kBankOptions);
    if (account != null &&
        account.bankName.isNotEmpty &&
        !_bankOptions.contains(account.bankName)) {
      _bankOptions = [account.bankName, ..._bankOptions];
    }
    _selectedBank = account?.bankName ?? _bankOptions.first;
  }

  @override
  void dispose() {
    _holderController.dispose();
    _phoneController.dispose();
    _ibanController.dispose();
    _confirmIbanController.dispose();
    super.dispose();
  }

  void _submit() {
    if (_ibanController.text.trim().isEmpty ||
        _confirmIbanController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill the IBAN fields.')),
      );
      return;
    }
    if (_ibanController.text.trim() != _confirmIbanController.text.trim()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('IBAN numbers do not match.')),
      );
      return;
    }
    Navigator.of(context).maybePop();
  }

  @override
  Widget build(BuildContext context) {
    final title =
        widget.isEditing ? 'Edit Bank Account' : 'Add New Bank Account';
    final cta = widget.isEditing ? 'Save Changes' : 'Add Account';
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
              _AyarInput(
                label: 'Account Holder Name',
                controller: _holderController,
              ),
              const SizedBox(height: 12),
              _AyarInput(
                label: 'Linked Phone Number',
                controller: _phoneController,
                prefix: const FlagPrefix(),
                keyboardType: TextInputType.phone,
              ),
              const SizedBox(height: 12),
              _BankDropdown(
                label: 'Select Bank',
                value: _selectedBank,
                items: _bankOptions,
                onChanged:
                    (value) => setState(() {
                      _selectedBank = value!;
                    }),
              ),
              const SizedBox(height: 12),
              _AyarInput(
                label: 'Bank IBAN Number',
                controller: _ibanController,
                keyboardType: TextInputType.text,
                textCapitalization: TextCapitalization.characters,
              ),
              const SizedBox(height: 12),
              _AyarInput(
                label: 'Confirm Bank IBAN Number',
                controller: _confirmIbanController,
                keyboardType: TextInputType.text,
                textCapitalization: TextCapitalization.characters,
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _submit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AyarTheme.gold,
                    foregroundColor: AyarTheme.charcoal,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                  ),
                  child: Text(
                    cta,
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
    this.textCapitalization = TextCapitalization.none,
  });

  final String label;
  final TextEditingController controller;
  final TextInputType? keyboardType;
  final Widget? prefix;
  final TextCapitalization textCapitalization;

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
            textCapitalization: textCapitalization,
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

class _BankDropdown extends StatelessWidget {
  const _BankDropdown({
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
                        (bank) => DropdownMenuItem<String>(
                          value: bank,
                          child: Text(
                            bank,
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
