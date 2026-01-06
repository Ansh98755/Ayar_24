import 'package:ayar_app/features/profile/controller/bank_accounts_controller.dart';
import 'package:ayar_app/features/profile/data/bank_account_models.dart';
import 'package:ayar_app/theme/ayar_theme.dart';
import 'package:ayar_app/widgets/country_selector.dart';
import 'package:ayar_app/ui/ayar_material.dart';
import 'package:ayar_app/widgets/ayar_button.dart';
import 'package:ayar_app/features/session/controller/app_session_controller.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class BankAccountBottomSheet extends ConsumerStatefulWidget {
  const BankAccountBottomSheet({super.key, this.account});

  final BankAccount? account;

  bool get isEditing => account != null;

  static Future<void> show(
    BuildContext context, {
    BankAccount? account,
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
  ConsumerState<BankAccountBottomSheet> createState() =>
      _BankAccountBottomSheetState();
}

class _BankAccountBottomSheetState
    extends ConsumerState<BankAccountBottomSheet> {
  late final TextEditingController _holderController;
  late final TextEditingController _phoneController;
  late final TextEditingController _ibanController;
  late final TextEditingController _confirmIbanController;
  late final TextEditingController _accountNumberController;
  late final TextEditingController _swiftController;
  int? _selectedBankId;

  @override
  void initState() {
    super.initState();
    final account = widget.account;
    // Only pre-fill data when editing, not when adding new
    _holderController =
        TextEditingController(text: account?.accountHolderName ?? '');
    _phoneController = TextEditingController(text: '');
    _accountNumberController =
        TextEditingController(text: account?.accountNumber ?? '');
    _swiftController = TextEditingController(text: account?.swiftCode ?? '');
    _ibanController = TextEditingController(text: account?.iban ?? '');
    _confirmIbanController = TextEditingController(text: account?.iban ?? '');
    // Reset selected bank when adding new account
    _selectedBankId = account?.bankId;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final loggedIn =
          ref.read(appSessionControllerProvider).valueOrNull?.loggedIn ?? false;
      if (loggedIn) {
        ref.read(bankAccountsControllerProvider.notifier).load();
      }
    });
  }

  @override
  void dispose() {
    _holderController.dispose();
    _phoneController.dispose();
    _ibanController.dispose();
    _confirmIbanController.dispose();
    _accountNumberController.dispose();
    _swiftController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(bankAccountsControllerProvider);
    final loggedIn =
        ref.watch(appSessionControllerProvider).valueOrNull?.loggedIn ?? false;
    if (!loggedIn) {
      return Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: AyarTheme.surface,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Login required to manage bank accounts.',
              style: AyarTheme.body.copyWith(color: AyarTheme.textPrimary),
            ),
            const SizedBox(height: 12),
            AyarButton(
              label: 'Close',
              onPressed: () => Navigator.of(context).maybePop(),
            ),
          ],
        ),
      );
    }
    final title =
        widget.isEditing ? 'Edit Bank Account' : 'Add New Bank Account';
    final cta = widget.isEditing ? 'Save Changes' : 'Add Account';
    final saving = state.saving;

    final banks = state.companyBanks;
    final selectedBankName =
        banks.firstWhere(
          (b) => b.bankId == _selectedBankId,
          orElse: () => const CompanyBankAccount(
            bankId: 0,
            bankName: '',
            beneficiaryName: '',
            accountNumber: '',
            iban: '',
            swiftCode: '',
          ),
        ).bankName;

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
                prefix: const CountrySelector(),
                keyboardType: TextInputType.phone,
                maxLength: 8,
              ),
              const SizedBox(height: 12),
              _BankDropdown(
                label: 'Select Bank',
                value: _selectedBankId,
                items: banks,
                displayValue: selectedBankName,
                onChanged: (value) => setState(() => _selectedBankId = value),
                loading: state.loading && banks.isEmpty,
              ),
              const SizedBox(height: 12),
              _AyarInput(
                label: 'Account Number',
                controller: _accountNumberController,
                keyboardType: TextInputType.number,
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
              const SizedBox(height: 12),
              _AyarInput(
                label: 'Swift Code',
                controller: _swiftController,
                keyboardType: TextInputType.text,
              ),
              const SizedBox(height: 20),
              AyarButton(
                label: cta,
                onPressed: saving ? null : _submit,
                loading: saving,
              ),
              if (widget.isEditing) ...[
                const SizedBox(height: 12),
                AyarButton(
                  label: 'Set Default',
                  variant: AyarButtonVariant.outline,
                  onPressed: saving
                      ? null
                      : () => ref
                          .read(bankAccountsControllerProvider.notifier)
                          .setDefault(widget.account!.id),
                  loading: saving,
                ),
                const SizedBox(height: 12),
                AyarButton(
                  label: 'Delete',
                  variant: AyarButtonVariant.outline,
                  onPressed: saving
                      ? null
                      : () => ref
                          .read(bankAccountsControllerProvider.notifier)
                          .delete(widget.account!.id)
                          .then((ok) {
                            if (ok) Navigator.of(context).maybePop();
                          }),
                  loading: saving,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  void _submit() async {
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
    if (_selectedBankId == null || _selectedBankId == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a bank.')),
      );
      return;
    }
    final notifier = ref.read(bankAccountsControllerProvider.notifier);
    final success = await notifier.save(
      id: widget.account?.id,
      bankId: _selectedBankId!,
      accountHolderName: _holderController.text.trim(),
      accountNumber: _accountNumberController.text.trim(),
      iban: _ibanController.text.trim(),
      swiftCode: _swiftController.text.trim(),
    );
    if (success && mounted) {
      Navigator.of(context).maybePop();
    }
  }
}

class _AyarInput extends StatelessWidget {
  const _AyarInput({
    required this.label,
    required this.controller,
    this.keyboardType,
    this.prefix,
    this.textCapitalization = TextCapitalization.none,
    this.maxLength,
  });

  final String label;
  final TextEditingController controller;
  final TextInputType? keyboardType;
  final Widget? prefix;
  final TextCapitalization textCapitalization;
  final int? maxLength;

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
            maxLength: maxLength,
            inputFormatters: maxLength != null && keyboardType == TextInputType.phone
                ? [FilteringTextInputFormatter.digitsOnly]
                : null,
            decoration: InputDecoration(
              border: InputBorder.none,
              counterText: '',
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
    required this.displayValue,
    this.loading = false,
  });

  final String label;
  final int? value;
  final List<CompanyBankAccount> items;
  final ValueChanged<int?> onChanged;
  final String displayValue;
  final bool loading;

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
            child: DropdownButton<int>(
              value: value == 0 ? null : value,
              isExpanded: true,
              dropdownColor: AyarTheme.surface,
              iconEnabledColor: Colors.white70,
              items:
                  items
                      .map(
                        (bank) => DropdownMenuItem<int>(
                          value: bank.bankId,
                          child: Text(
                            bank.bankName,
                            style: AyarTheme.body.copyWith(color: Colors.white),
                          ),
                        ),
                      )
                      .toList(),
              hint: loading
                  ? const Text(
                      'Loading banks...',
                      style: TextStyle(color: Colors.white70),
                    )
                  : Text(
                      displayValue.isEmpty ? 'Select Bank' : displayValue,
                      style: AyarTheme.body.copyWith(color: Colors.white),
                    ),
              onChanged: onChanged,
            ),
          ),
        ),
      ],
    );
  }
}
