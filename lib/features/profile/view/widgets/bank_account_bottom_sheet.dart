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

  static Future<void> show(BuildContext context, {BankAccount? account}) {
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
  String? _holderError;
  String? _bankError;
  String? _accountNumberError;
  String? _ibanError;
  String? _confirmIbanError;
  String? _swiftError;

  @override
  void initState() {
    super.initState();
    final account = widget.account;
    // Only pre-fill data when editing, not when adding new
    _holderController = TextEditingController(
      text: account?.accountHolderName ?? '',
    );
    _phoneController = TextEditingController(text: '');
    _accountNumberController = TextEditingController(
      text: account?.accountNumber ?? '',
    );
    _swiftController = TextEditingController(text: account?.swiftCode ?? '');
    _ibanController = TextEditingController(text: account?.iban ?? '');
    _confirmIbanController = TextEditingController(text: account?.iban ?? '');
    // Reset selected bank when adding new account
    _selectedBankId = account?.bankId;
    _attachErrorClearListeners();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(bankAccountsControllerProvider.notifier).loadBanks();
    });
  }

  void _attachErrorClearListeners() {
    _holderController.addListener(() {
      if (_holderError != null && _holderController.text.trim().isNotEmpty) {
        setState(() => _holderError = null);
      }
    });
    _accountNumberController.addListener(() {
      if (_accountNumberError != null &&
          _accountNumberController.text.trim().isNotEmpty) {
        setState(() => _accountNumberError = null);
      }
    });
    _ibanController.addListener(() {
      if (_ibanError != null && _ibanController.text.trim().isNotEmpty) {
        setState(() => _ibanError = null);
      }
    });
    _confirmIbanController.addListener(() {
      if (_confirmIbanError != null &&
          _confirmIbanController.text.trim().isNotEmpty) {
        setState(() => _confirmIbanError = null);
      }
    });
    _swiftController.addListener(() {
      if (_swiftError != null && _swiftController.text.trim().isNotEmpty) {
        setState(() => _swiftError = null);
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

    final banks = state.banks;
    final selectedBankName =
        banks
            .firstWhere(
              (b) => b.id == _selectedBankId,
              orElse: () => const Bank(id: 0, name: ''),
            )
            .name;

    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF404040),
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
                errorText: _holderError,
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
                errorText: _bankError,
                onChanged:
                    (value) => setState(() {
                      _selectedBankId = value;
                      _bankError = null;
                    }),
                loading: state.loadingBanks && banks.isEmpty,
              ),
              const SizedBox(height: 12),
              _AyarInput(
                label: 'Account Number',
                controller: _accountNumberController,
                keyboardType: TextInputType.number,
                errorText: _accountNumberError,
              ),
              const SizedBox(height: 12),
              _AyarInput(
                label: 'Bank IBAN Number',
                controller: _ibanController,
                keyboardType: TextInputType.text,
                textCapitalization: TextCapitalization.characters,
                errorText: _ibanError,
              ),
              const SizedBox(height: 12),
              _AyarInput(
                label: 'Confirm Bank IBAN Number',
                controller: _confirmIbanController,
                keyboardType: TextInputType.text,
                textCapitalization: TextCapitalization.characters,
                errorText: _confirmIbanError,
              ),
              const SizedBox(height: 12),
              _AyarInput(
                label: 'Swift Code',
                controller: _swiftController,
                keyboardType: TextInputType.text,
                errorText: _swiftError,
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
                  onPressed:
                      saving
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
                  onPressed:
                      saving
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
    setState(() {
      _holderError = null;
      _bankError = null;
      _accountNumberError = null;
      _ibanError = null;
      _confirmIbanError = null;
      _swiftError = null;
    });

    if (_holderController.text.trim().isEmpty) {
      setState(() {
        _holderError = 'Please enter account holder name.';
      });
      return;
    }
    if (_selectedBankId == null || _selectedBankId == 0) {
      setState(() {
        _bankError = 'Please select a bank.';
      });
      return;
    }
    if (_accountNumberController.text.trim().isEmpty) {
      setState(() {
        _accountNumberError = 'Please enter account number.';
      });
      return;
    }
    final iban = _ibanController.text.trim();
    final confirmIban = _confirmIbanController.text.trim();
    if (iban.isEmpty || confirmIban.isEmpty) {
      setState(() {
        _ibanError = 'Please fill the IBAN fields.';
        _confirmIbanError = 'Please fill the IBAN fields.';
      });
      return;
    }
    if (iban != confirmIban) {
      setState(() {
        _confirmIbanError = 'IBAN numbers do not match.';
      });
      return;
    }
    if (_swiftController.text.trim().isEmpty) {
      setState(() {
        _swiftError = 'Please enter swift code.';
      });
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
      await notifier.load(force: true);
      Navigator.of(context).maybePop();
    } else if (mounted) {
      final error = ref.read(bankAccountsControllerProvider).error;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error ?? 'Failed to save bank account.')),
      );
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
    this.errorText,
  });

  final String label;
  final TextEditingController controller;
  final TextInputType? keyboardType;
  final Widget? prefix;
  final TextCapitalization textCapitalization;
  final int? maxLength;
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AyarTheme.hint.copyWith(
            color: const Color(0xFFD9D9D9),
            fontSize: 20,
            fontWeight: FontWeight.w400,
            height: 20 / 20,
            letterSpacing: 0,
          ),
        ),
        const SizedBox(height: 6),
        Container(
          decoration: BoxDecoration(
            color: const Color(0xFF312F30),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: errorText != null ? Colors.red : Colors.transparent,
            ),
          ),
          child: TextField(
            controller: controller,
            keyboardType: keyboardType,
            textCapitalization: textCapitalization,
            maxLength: maxLength,
            inputFormatters:
                maxLength != null && keyboardType == TextInputType.phone
                    ? [FilteringTextInputFormatter.digitsOnly]
                    : null,
            decoration: InputDecoration(
              border: InputBorder.none,
              counterText: '',
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 10,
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
            style: AyarTheme.body.copyWith(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.w400,
              height: 20 / 20,
              letterSpacing: 0,
            ),
          ),
        ),
        if (errorText != null) ...[
          const SizedBox(height: 6),
          Text(
            errorText!,
            style: AyarTheme.body.copyWith(color: Colors.red, fontSize: 14),
          ),
        ],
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
    this.errorText,
  });

  final String label;
  final int? value;
  final List<Bank> items;
  final ValueChanged<int?> onChanged;
  final String displayValue;
  final bool loading;
  final String? errorText;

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
            border: Border.all(
              color: errorText != null ? Colors.red : Colors.transparent,
            ),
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
                          value: bank.id,
                          child: Text(
                            bank.name,
                            style: AyarTheme.body.copyWith(color: Colors.white),
                          ),
                        ),
                      )
                      .toList(),
              hint:
                  loading
                      ? const Text(
                        'Loading banks...',
                        style: TextStyle(color: Colors.white70),
                      )
                      : Text(
                        displayValue.isEmpty ? 'Select Bank' : displayValue,
                        style: AyarTheme.body.copyWith(color: Colors.white),
                      ),
              onChanged: loading || items.isEmpty ? null : onChanged,
            ),
          ),
        ),
        if (errorText != null) ...[
          const SizedBox(height: 6),
          Text(
            errorText!,
            style: AyarTheme.body.copyWith(color: Colors.red, fontSize: 14),
          ),
        ],
      ],
    );
  }
}
