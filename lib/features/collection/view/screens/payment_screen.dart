import 'dart:io';
import 'package:ayar_app/features/collection/controller/cart_controller.dart';
import 'package:ayar_app/features/collection/model/checkout_models.dart';
import 'package:ayar_app/features/collection/repository/checkout_repository.dart';
import 'package:ayar_app/theme/ayar_theme.dart';
import 'package:ayar_app/ui/ayar_material.dart';
import 'package:ayar_app/utils/currency_formatter.dart';
import 'package:ayar_app/widgets/ayar_button.dart';
import 'package:flutter/material.dart' hide Text;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_picker/image_picker.dart';

class PaymentView extends ConsumerStatefulWidget {
  const PaymentView({
    super.key,
    required this.onSubmit,
    this.submitLabel = 'Proceed',
  });

  final VoidCallback onSubmit;
  final String submitLabel;

  @override
  ConsumerState<PaymentView> createState() => PaymentViewState();
}

class PaymentViewState extends ConsumerState<PaymentView> {
  PaymentMethodDto? _selectedMethod;
  CheckoutPaymentMethodDto? _paymentMethods;
  bool _loading = true;
  int? _bankTransferDownloadId;

  @override
  void initState() {
    super.initState();
    _loadPaymentMethods();
  }

  Future<void> _loadPaymentMethods() async {
    try {
      final checkoutRepo = ref.read(checkoutRepositoryProvider);
      final methods = await checkoutRepo.getPaymentMethods();
      if (mounted) {
        setState(() {
          _paymentMethods = methods;
          _loading = false;
          // Select first selected method or first method
          if (methods.paymentMethods != null &&
              methods.paymentMethods!.isNotEmpty) {
            _selectedMethod = methods.paymentMethods!.firstWhere(
              (m) => m.selected,
              orElse: () => methods.paymentMethods!.first,
            );
          }
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  PaymentMethodDto? get selectedPaymentMethod => _selectedMethod;
  int? get bankTransferDownloadId => _bankTransferDownloadId;
  bool get useRewardPoints => _paymentMethods?.useRewardPoints ?? false;

  void setBankTransferDownloadId(int? downloadId) {
    if (mounted) {
      setState(() {
        // If -1 is passed, reset to null
        _bankTransferDownloadId = downloadId == -1 ? null : downloadId;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final cart = ref.watch(cartControllerProvider);
    final subtotal = cart.subtotalValue;
    final subtotalLabelRaw =
        cart.subtotalLabel.isNotEmpty
            ? cart.subtotalLabel
            : '${subtotal.toStringAsFixed(3)} KWD';
    final subtotalLabel = formatCurrencyForLanguage(context, subtotalLabelRaw);

    // Calculate delivery fee (if available from shipping method)
    final deliveryFee = 0.0; // TODO: Get from selected shipping method
    final grandTotal = subtotal + deliveryFee;

    final methods = _paymentMethods?.paymentMethods ?? [];

    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _CheckoutTile(
                  title: 'Items',
                  trailing: const Icon(
                    Icons.arrow_forward_ios,
                    color: Colors.white54,
                    size: 16,
                  ),
                ),
                const SizedBox(height: 16),
                if (_loading)
                  const Center(
                    child: CircularProgressIndicator(color: AyarTheme.gold),
                  )
                else if (methods.isEmpty)
                  Text(
                    'No payment methods available',
                    style: AyarTheme.body.copyWith(color: Colors.white70),
                  )
                else
                  ...methods.map((method) {
                    return _PaymentOptionTile(
                      method: method,
                      selected:
                          _selectedMethod?.paymentMethodSystemName ==
                          method.paymentMethodSystemName,
                      onTap: () => setState(() => _selectedMethod = method),
                      onDocumentUploaded:
                          (downloadId) => setBankTransferDownloadId(downloadId),
                    );
                  }).toList(),
                const SizedBox(height: 24),
                _GrandTotalCard(
                  cartTotal: subtotalLabel,
                  totalItems: cart.totalItems,
                  deliveryFee:
                      deliveryFee > 0
                          ? '${deliveryFee.toStringAsFixed(3)} KWD'
                          : null,
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
        _BottomTotalBar(
          label: 'Grand Total',
          value: formatCurrencyForLanguage(
            context,
            '${grandTotal.toStringAsFixed(3)} KWD',
          ),
          buttonLabel: widget.submitLabel,
          onTap: widget.onSubmit,
        ),
      ],
    );
  }
}

class _PaymentOptionTile extends StatefulWidget {
  const _PaymentOptionTile({
    required this.method,
    required this.selected,
    required this.onTap,
    this.onDocumentUploaded,
  });

  final PaymentMethodDto method;
  final bool selected;
  final VoidCallback onTap;
  final Function(int)? onDocumentUploaded;

  @override
  State<_PaymentOptionTile> createState() => _PaymentOptionTileState();
}

class _PaymentOptionTileState extends State<_PaymentOptionTile> {
  bool _expanded = false;

  @override
  void initState() {
    super.initState();
    // Auto-expand if bank transfer is already selected on initial load
    _checkAndExpandIfNeeded();
  }

  @override
  void didUpdateWidget(_PaymentOptionTile oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Auto-expand when bank transfer is selected
    if (!oldWidget.selected && widget.selected) {
      _checkAndExpandIfNeeded();
    }
  }

  void _checkAndExpandIfNeeded() {
    final hasBankAccounts =
        widget.method.companyBankAccounts != null &&
        widget.method.companyBankAccounts!.isNotEmpty;
    if (widget.selected && hasBankAccounts && !_expanded) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          setState(() => _expanded = true);
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final method = widget.method;
    final selected = widget.selected;
    final hasBankAccounts =
        method.companyBankAccounts != null &&
        method.companyBankAccounts!.isNotEmpty;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Column(
        children: [
          InkWell(
            onTap: widget.onTap,
            borderRadius: BorderRadius.circular(12),
            child: Ink(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AyarTheme.surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color:
                      selected
                          ? AyarTheme.gold.withOpacity(0.3)
                          : Colors.transparent,
                  width: selected ? 1.5 : 0,
                ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Container(
                    width: 20,
                    height: 20,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: selected ? AyarTheme.gold : Colors.white54,
                        width: 1.5,
                      ),
                    ),
                    child:
                        selected
                            ? Center(
                              child: Container(
                                width: 10,
                                height: 10,
                                decoration: BoxDecoration(
                                  color: AyarTheme.gold,
                                  shape: BoxShape.circle,
                                ),
                              ),
                            )
                            : null,
                  ),
                  const SizedBox(width: 12),
                  if (method.logoUrl != null && method.logoUrl!.isNotEmpty) ...[
                    Image.network(
                      method.logoUrl!,
                      width: 36,
                      height: 24,
                      fit: BoxFit.contain,
                      errorBuilder:
                          (context, error, stackTrace) => Container(
                            width: 36,
                            height: 24,
                            decoration: BoxDecoration(
                              color: AyarTheme.charcoal,
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Center(
                              child: Text(
                                (method.name ?? 'PAY').substring(
                                  0,
                                  (method.name ?? 'PAY').length > 4
                                      ? 4
                                      : (method.name ?? 'PAY').length,
                                ),
                                style: const TextStyle(
                                  fontSize: 8,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                    ),
                    const SizedBox(width: 12),
                  ],
                  Expanded(
                    child: Text(
                      method.name ?? 'Payment Method',
                      style: AyarTheme.title.copyWith(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  if (hasBankAccounts) ...[
                    const SizedBox(width: 8),
                    IconButton(
                      icon: Icon(
                        _expanded
                            ? Icons.keyboard_arrow_up
                            : Icons.keyboard_arrow_down,
                        color: Colors.white70,
                        size: 20,
                      ),
                      onPressed: () => setState(() => _expanded = !_expanded),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                    ),
                  ],
                ],
              ),
            ),
          ),
          if (hasBankAccounts && _expanded && selected)
            _BankAccountsExpansion(
              bankAccounts: method.companyBankAccounts!,
              onDocumentUploaded: widget.onDocumentUploaded,
            ),
        ],
      ),
    );
  }
}

class _CheckoutTile extends StatelessWidget {
  const _CheckoutTile({required this.title, this.trailing});

  final String title;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      decoration: BoxDecoration(
        color: AyarTheme.surface,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Text(
            title,
            style: AyarTheme.body.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w500,
            ),
          ),
          const Spacer(),
          trailing ?? const SizedBox.shrink(),
        ],
      ),
    );
  }
}

class _GrandTotalCard extends StatelessWidget {
  const _GrandTotalCard({
    required this.cartTotal,
    required this.totalItems,
    this.deliveryFee,
  });

  final String cartTotal;
  final int totalItems;
  final String? deliveryFee;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AyarTheme.surface,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          _TotalRow(
            label: 'Cart Total',
            value:
                'x $totalItems      ${formatCurrencyForLanguage(context, cartTotal)}',
          ),
          if (deliveryFee != null) ...[
            const SizedBox(height: 12),
            _TotalRow(
              label: 'Delivery',
              value:
                  '-          ${formatCurrencyForLanguage(context, deliveryFee)}',
            ),
          ],
        ],
      ),
    );
  }
}

class _TotalRow extends StatelessWidget {
  const _TotalRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: AyarTheme.body.copyWith(color: Colors.white70, fontSize: 18),
          ),
        ),
        Text(
          value,
          style: AyarTheme.body.copyWith(fontSize: 18, color: Colors.white),
        ),
      ],
    );
  }
}

class _BottomTotalBar extends StatelessWidget {
  const _BottomTotalBar({
    required this.label,
    required this.value,
    required this.buttonLabel,
    required this.onTap,
  });

  final String label;
  final String value;
  final String buttonLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final bottomPadding = MediaQuery.of(context).padding.bottom;
    return Container(
      height: 72.h,
      margin: EdgeInsets.fromLTRB(16.w, 4.h, 16.w, 8.h + bottomPadding),
      decoration: BoxDecoration(
        color: const Color(0xFF404040),
        borderRadius: BorderRadius.circular(20.r),
        border: Border(top: BorderSide(color: Colors.white.withOpacity(0.08))),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    label,
                    style: AyarTheme.hint.copyWith(
                      fontSize: 14.sp,
                      color: Colors.white70,
                      fontWeight: FontWeight.w400,
                      height: 1.2,
                    ),
                  ),
                  Text(
                    value,
                    style: AyarTheme.title.copyWith(
                      fontSize: 22.sp,
                      fontWeight: FontWeight.w700,
                      color: AyarTheme.gold,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            SizedBox(
              width: 140.w,
              child: AyarButton(
                label: buttonLabel,
                onPressed: onTap,
                expanded: false,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BankAccountsExpansion extends ConsumerStatefulWidget {
  const _BankAccountsExpansion({
    required this.bankAccounts,
    this.onDocumentUploaded,
  });

  final List<CompanyBankAccountDto> bankAccounts;
  final Function(int)? onDocumentUploaded;

  @override
  ConsumerState<_BankAccountsExpansion> createState() =>
      _BankAccountsExpansionState();
}

class _BankAccountsExpansionState
    extends ConsumerState<_BankAccountsExpansion> {
  File? _selectedImageFile;
  final ImagePicker _imagePicker = ImagePicker();
  bool _uploading = false;
  int? _uploadedDownloadId;

  Future<void> _pickImage(ImageSource source) async {
    try {
      final XFile? image = await _imagePicker.pickImage(
        source: source,
        imageQuality: 85,
      );
      if (image != null && mounted) {
        setState(() {
          _selectedImageFile = File(image.path);
          _uploadedDownloadId = null;
        });
        // Auto-upload after selection
        await _uploadDocument();
      }
    } catch (e) {
      // Handle error silently or show a message
    }
  }

  Future<void> _uploadDocument() async {
    if (_selectedImageFile == null) return;

    setState(() {
      _uploading = true;
    });

    try {
      final checkoutRepo = ref.read(checkoutRepositoryProvider);
      final response = await checkoutRepo.uploadDocument(_selectedImageFile!);

      if (mounted) {
        if (response.success && response.downloadId != null) {
          setState(() {
            _uploadedDownloadId = response.downloadId;
            _uploading = false;
          });

          // Notify parent about successful upload
          if (widget.onDocumentUploaded != null) {
            widget.onDocumentUploaded!(response.downloadId!);
          }
        } else {
          setState(() {
            _uploading = false;
          });
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _uploading = false;
        });
      }
    }
  }

  void _showImagePickerOptions() {
    showModalBottomSheet(
      context: context,
      backgroundColor: AyarTheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Upload Transaction Proof',
                  style: TextStyle(
                    fontFamily: AyarTheme.primaryFontFamily,
                    fontSize: 20,
                    fontWeight: FontWeight.w400,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _ImagePickerOption(
                      icon: Icons.camera_alt_rounded,
                      label: 'Camera',
                      onTap: () {
                        Navigator.pop(context);
                        _pickImage(ImageSource.camera);
                      },
                    ),
                    _ImagePickerOption(
                      icon: Icons.photo_library_rounded,
                      label: 'Gallery',
                      onTap: () {
                        Navigator.pop(context);
                        _pickImage(ImageSource.gallery);
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    if (widget.bankAccounts.isEmpty) return const SizedBox.shrink();

    return Container(
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AyarTheme.charcoal.withOpacity(0.5),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Title: "Bank Transfer"
          Text(
            'Bank Transfer',
            style: TextStyle(
              fontFamily: AyarTheme.primaryFontFamily,
              fontSize: 24,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.04 * 20, // 4% letter spacing
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 12),
          // Description
          Text(
            'Use below details to transfer the grand total to our bank accounts & upload the screenshot / transfer slip photo.',
            style: TextStyle(
              fontFamily: AyarTheme.primaryFontFamily,
              fontSize: 18,
              fontWeight: FontWeight.w400,
              letterSpacing: 0.03 * 18, // 3% letter spacing
              height: 1.0, // 100% line height
              color: Colors.white70,
            ),
          ),
          const SizedBox(height: 24),
          // Upload Transaction Proof Section
          Text(
            'Upload Transaction Proof - Only .jpg , .png.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: AyarTheme.primaryFontFamily,
              fontSize: 22,
              fontWeight: FontWeight.w400,
              height: 28 / 22, // line-height: 28px
              letterSpacing: 0,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 16),
          // Upload Button
          InkWell(
            onTap: _uploading ? null : _showImagePickerOptions,
            borderRadius: BorderRadius.circular(8),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 16),
              decoration: BoxDecoration(
                color: AyarTheme.surface,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color:
                      _uploadedDownloadId != null
                          ? AyarTheme.gold
                          : Colors.white24,
                  width: 1.5,
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (_uploading)
                    const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: AyarTheme.gold,
                      ),
                    )
                  else
                    Icon(
                      _uploadedDownloadId != null
                          ? Icons.check_circle
                          : Icons.cloud_upload_outlined,
                      color:
                          _uploadedDownloadId != null
                              ? AyarTheme.gold
                              : Colors.white70,
                      size: 20,
                    ),
                  const SizedBox(width: 8),
                  Text(
                    _uploading
                        ? 'Uploading...'
                        : _uploadedDownloadId != null
                        ? 'Uploaded Successfully'
                        : 'Choose File',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: AyarTheme.primaryFontFamily,
                      fontSize: 22,
                      fontWeight: FontWeight.w400,
                      height: 28 / 22,
                      letterSpacing: 0,
                      color:
                          _uploadedDownloadId != null
                              ? AyarTheme.gold
                              : Colors.white70,
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (_selectedImageFile != null) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color:
                    _uploadedDownloadId != null
                        ? AyarTheme.gold.withOpacity(0.1)
                        : AyarTheme.surface,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Icon(
                    _uploadedDownloadId != null
                        ? Icons.check_circle
                        : Icons.image,
                    color:
                        _uploadedDownloadId != null
                            ? AyarTheme.gold
                            : Colors.white70,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      _selectedImageFile!.path.split('/').last,
                      style: TextStyle(
                        fontFamily: AyarTheme.primaryFontFamily,
                        fontSize: 16,
                        color:
                            _uploadedDownloadId != null
                                ? AyarTheme.gold
                                : Colors.white70,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, size: 18),
                    color: Colors.white70,
                    onPressed: () {
                      setState(() {
                        _selectedImageFile = null;
                        _uploadedDownloadId = null;
                      });
                      if (widget.onDocumentUploaded != null) {
                        widget.onDocumentUploaded!(
                          -1,
                        ); // Signal reset (will be handled as null)
                      }
                    },
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 24),
          // Bank Accounts
          ...widget.bankAccounts.map((account) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Container(
                decoration: BoxDecoration(
                  border: Border.all(
                    color: Colors.white.withOpacity(0.2),
                    width: 1,
                  ),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Gold header with bank name
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 14,
                      ),
                      decoration: BoxDecoration(
                        border: Border(
                          bottom: BorderSide(
                            color: Colors.white.withOpacity(0.2),
                            width: 1,
                          ),
                        ),
                      ),
                      child: Text(
                        account.bankName ?? 'Bank Account',
                        style: AyarTheme.title.copyWith(
                          fontSize: 16,
                          color: AyarTheme.gold,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    // Card body with fields
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _CopyableField(
                            label: 'Bank:',
                            value: account.bankName ?? '-',
                          ),
                          _CopyableField(
                            label: 'Beneficiary Name:',
                            value: account.beneficiaryName ?? '-',
                          ),
                          _CopyableField(
                            label: 'Account Number:',
                            value: account.accountNumber ?? '-',
                          ),
                          _CopyableField(
                            label: 'IBAN:',
                            value: account.iban ?? '-',
                          ),
                          _CopyableField(
                            label: 'Swift Code:',
                            value: account.swiftCode ?? '-',
                            isLast: true,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        ],
      ),
    );
  }
}

class _CopyableField extends StatelessWidget {
  const _CopyableField({
    required this.label,
    required this.value,
    this.isLast = false,
  });

  final String label;
  final String value;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: isLast ? 0 : 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: AyarTheme.body.copyWith(
                    color: Colors.white54,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 1),
                Text(
                  value,
                  style: AyarTheme.body.copyWith(
                    color: Colors.white,
                    fontSize: 20,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          InkWell(
            onTap: () {
              Clipboard.setData(ClipboardData(text: value));
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('${label.replaceAll(':', '')} copied'),
                  duration: const Duration(milliseconds: 1200),
                  behavior: SnackBarBehavior.floating,
                ),
              );
            },
            borderRadius: BorderRadius.circular(8),
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: Icon(Icons.copy_outlined, size: 20, color: Colors.white54),
            ),
          ),
        ],
      ),
    );
  }
}

class _ImagePickerOption extends StatelessWidget {
  const _ImagePickerOption({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        decoration: BoxDecoration(
          color: AyarTheme.charcoal,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.white24, width: 1),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: AyarTheme.gold, size: 32),
            const SizedBox(height: 8),
            Text(
              label,
              style: TextStyle(
                fontFamily: AyarTheme.primaryFontFamily,
                fontSize: 16,
                color: Colors.white70,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
