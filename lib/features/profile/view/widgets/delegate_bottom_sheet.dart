import 'dart:io';

import 'package:ayar_app/features/country/controller/country_controller.dart';
import 'package:ayar_app/features/profile/controller/delivery_delegates_controller.dart';
import 'package:ayar_app/features/profile/data/delivery_delegate_models.dart';
import 'package:ayar_app/l10n/ayar_localizations.dart';
import 'package:ayar_app/theme/ayar_theme.dart';
import 'package:ayar_app/utils/url_helper.dart';
import 'package:ayar_app/widgets/country_selector.dart';
import 'package:ayar_app/ui/ayar_material.dart';
import 'package:ayar_app/widgets/ayar_button.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart' as flutter;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class DelegateBottomSheet extends ConsumerStatefulWidget {
  const DelegateBottomSheet({super.key, this.delegate, this.onDeleted});

  final DeliveryDelegate? delegate;
  final Future<bool> Function()? onDeleted;

  static Future<void> show(
    BuildContext context, {
    DeliveryDelegate? delegate,
    Future<bool> Function()? onDeleted,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder:
          (_) => Padding(
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(context).viewInsets.bottom,
            ),
            child: DelegateBottomSheet(
              delegate: delegate,
              onDeleted: onDeleted,
            ),
          ),
    );
  }

  @override
  ConsumerState<DelegateBottomSheet> createState() =>
      _DelegateBottomSheetState();
}

class _DelegateBottomSheetState extends ConsumerState<DelegateBottomSheet> {
  static const int _nameMinLength = 2;
  static const int _nameMaxLength = 100;
  static const int _phoneLength = 8;

  late TextEditingController _nameController;
  late TextEditingController _contactController;
  bool _accepted = false;
  bool _saving = false;
  bool _deleting = false;
  String? _downloadGuid;
  String? _fileName;
  File? _selectedImageFile;
  String? _uploadError;
  String? _nameError;
  String? _phoneError;
  String? _civilIdError;

  @override
  void initState() {
    super.initState();
    // Only pre-fill data when editing, not when adding new
    _nameController = TextEditingController(
      text: widget.delegate?.fullName ?? '',
    );
    final rawPhone = widget.delegate?.phone ?? '';
    final contactText =
        rawPhone.isEmpty ? '' : _nationalNumberFromFullPhone(rawPhone);
    _contactController = TextEditingController(text: contactText);
    // Reset all fields when adding new delegate
    if (widget.delegate == null) {
      _downloadGuid = null;
      _fileName = null;
      _accepted = false;
      _selectedImageFile = null;
      _uploadError = null;
    } else {
      // When editing, use existing delegate's download GUID if available
      _downloadGuid = widget.delegate?.identificationDocumentUrl;
      // Pre-fill file name if document exists
      if (_downloadGuid != null && _downloadGuid!.isNotEmpty) {
        _fileName = 'ID Document';
      }
    }
  }

  /// Strips the selected country's dial code from the full phone so the
  /// field shows only the national number (country flag already shows dial code).
  String _nationalNumberFromFullPhone(String fullPhone) {
    if (fullPhone.isEmpty) return fullPhone;
    final dialCode =
        ref.read(countryControllerProvider).selected.normalizedDialCode;
    if (dialCode.isEmpty) return fullPhone.trim();
    String digits = fullPhone.trim();
    if (digits.startsWith('+')) digits = digits.substring(1);
    digits = digits.replaceAll(RegExp(r'\s'), '');
    if (digits.startsWith(dialCode)) {
      return digits.substring(dialCode.length).trim();
    }
    return fullPhone.trim();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _contactController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final delegatesState = ref.watch(deliveryDelegatesControllerProvider);
    final countryState = ref.watch(countryControllerProvider);
    final country = countryState.selected;
    final isEditing = widget.delegate != null;
    final saving = _saving || delegatesState.saving;
    final deleting = _deleting;
    final busy = saving || deleting;
    final uploading = delegatesState.uploading;

    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.9,
      ),
      decoration: BoxDecoration(
        color: const Color(0xFF404040),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
      ),
      padding: const EdgeInsets.fromLTRB(24, 28, 24, 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Flexible(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  _InputField(
                    controller: _nameController,
                    hintText: 'Full Name',
                    errorText: _nameError,
                    onChanged: () => setState(() => _nameError = null),
                  ),
                  const SizedBox(height: 16),
                  _InputField(
                    controller: _contactController,
                    hintText: 'Phone Number',
                    prefix: const CountrySelector(),
                    maxLength: _phoneLength,
                    keyboardType: TextInputType.phone,
                    errorText: _phoneError,
                    onChanged: () => setState(() => _phoneError = null),
                  ),
                  const SizedBox(height: 16),
                  _CivilIdPreview(
                    fileName: _fileName,
                    uploading: uploading,
                    imageFile: _selectedImageFile,
                    downloadUrl:
                        delegatesState.lastUploadUrl ??
                        widget.delegate?.identificationDocumentUrl,
                    uploadError: _uploadError ?? _civilIdError,
                    onUpload: _pickAndUploadFile,
                  ),
                  const SizedBox(height: 16),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Checkbox(
                        value: _accepted,
                        onChanged:
                            (value) => setState(() {
                              _accepted = value ?? false;
                              if (_accepted) _civilIdError = null;
                            }),
                        activeColor: AyarTheme.gold,
                        side: const BorderSide(color: Colors.white54),
                        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: RichText(
                          textAlign: TextAlign.left,
                          text: context.l10n.translateSpan(
                            TextSpan(
                              style: AyarTheme.body.copyWith(
                                fontSize: 18.sp,
                              ), // Increased from 14 to 18.sp
                              children: const [
                                TextSpan(text: 'I accept to the '),
                                TextSpan(
                                  text: 'terms & conditions',
                                  style: TextStyle(
                                    color: AyarTheme.gold,
                                    decoration: TextDecoration.underline,
                                  ),
                                ),
                                TextSpan(
                                  text: ' for adding delivery delegates.',
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          AyarButton(
            label: isEditing ? 'Update' : 'Add Delegate',
            onPressed:
                _accepted && !busy
                    ? () => _save(country.normalizedDialCode)
                    : null,
            loading: saving,
          ),
          if (isEditing && widget.onDeleted != null) ...[
            const SizedBox(height: 12),
            AyarButton(
              label: 'Delete',
              variant: AyarButtonVariant.outline,
              onPressed: busy ? null : _delete,
              loading: deleting,
            ),
          ],
        ],
      ),
    );
  }

  Future<void> _pickAndUploadFile() async {
    debugPrint('[DelegateBottomSheet] Picking image from gallery...');
    final picker = ImagePicker();
    final file = await picker.pickImage(source: ImageSource.gallery);
    if (file == null) {
      debugPrint('[DelegateBottomSheet] No file selected');
      return;
    }

    debugPrint(
      '[DelegateBottomSheet] File selected: ${file.path}, name: ${file.name}',
    );

    // Store the selected image file for preview
    setState(() {
      _selectedImageFile = File(file.path);
      _fileName = file.name;
      _uploadError = null;
    });

    // Upload in background
    debugPrint('[DelegateBottomSheet] Uploading document in background...');

    final result = await ref
        .read(deliveryDelegatesControllerProvider.notifier)
        .uploadDocument(File(file.path));

    if (!mounted) return;

    if (result != null) {
      debugPrint(
        '[DelegateBottomSheet] Upload successful - DownloadGuid: $result',
      );
      setState(() {
        _downloadGuid = result;
        _uploadError = null;
        _civilIdError = null;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: flutter.Text('ID uploaded successfully'),
          backgroundColor: AyarTheme.success,
          duration: const Duration(seconds: 2),
        ),
      );
    } else {
      debugPrint('[DelegateBottomSheet] Upload failed');
      setState(() {
        _uploadError = 'Upload failed. Please try again.';
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: flutter.Text('Upload failed. Please try again.'),
          backgroundColor: AyarTheme.danger,
          duration: const Duration(seconds: 3),
        ),
      );
    }
  }

  /// Validates all fields. Returns true if valid. Sets _nameError, _phoneError,
  /// _civilIdError and returns false otherwise.
  bool _validate() {
    final name = _nameController.text.trim();
    final phone = _contactController.text.trim();
    String? nameError;
    String? phoneError;
    String? civilIdError;

    // Full name
    if (name.isEmpty) {
      nameError = 'Full name is required';
    } else if (name.length < _nameMinLength) {
      nameError = 'Full name must be at least $_nameMinLength characters';
    } else if (name.length > _nameMaxLength) {
      nameError = 'Full name must be at most $_nameMaxLength characters';
    }

    // Phone number (national digits only, 8 digits for Kuwait)
    if (phone.isEmpty) {
      phoneError = 'Phone number is required';
    } else if (phone.length != _phoneLength) {
      phoneError = 'Phone number must be $_phoneLength digits';
    } else if (!RegExp(r'^\d+$').hasMatch(phone)) {
      phoneError = 'Phone number must contain only digits';
    }

    // Civil ID document (required when adding new delegate)
    final isNewDelegate = widget.delegate == null;
    if (isNewDelegate && _downloadGuid == null && _selectedImageFile == null) {
      civilIdError = 'Please upload Civil ID document';
    }

    // Terms & conditions (required for add; we already disable button when !_accepted)
    if (!_accepted) {
      // Show once if they somehow trigger save without accepting
      civilIdError ??= 'Please accept the terms & conditions';
    }

    setState(() {
      _nameError = nameError;
      _phoneError = phoneError;
      _civilIdError = civilIdError;
    });

    return nameError == null && phoneError == null && civilIdError == null;
  }

  void _showValidationSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: flutter.Text(
          message,
          style: AyarTheme.body.copyWith(color: Colors.black),
        ),
        backgroundColor: AyarTheme.gold,
      ),
    );
  }

  Future<void> _save(String dialCode) async {
    final name = _nameController.text.trim();
    final phone = _contactController.text.trim();

    debugPrint(
      '[DelegateBottomSheet] Saving delegate - name: $name, phone: $phone, dialCode: $dialCode',
    );
    debugPrint('[DelegateBottomSheet] downloadGuid: $_downloadGuid');
    debugPrint('[DelegateBottomSheet] isEditing: ${widget.delegate != null}');

    if (!_validate()) {
      final firstError =
          _nameError ??
          _phoneError ??
          _civilIdError ??
          'Please fix the errors below';
      _showValidationSnackBar(firstError);
      return;
    }

    setState(() => _saving = true);

    // Use downloadGuid from local state or from controller state (from upload)
    final delegatesState = ref.read(deliveryDelegatesControllerProvider);
    final guidToUse = _downloadGuid ?? delegatesState.lastUploadGuid;

    debugPrint('[DelegateBottomSheet] Using downloadGuid: $guidToUse');

    final success = await ref
        .read(deliveryDelegatesControllerProvider.notifier)
        .saveDelegate(
          id: widget.delegate?.id,
          fullName: name,
          phone: phone,
          dialCode: dialCode,
          downloadGuid: guidToUse,
        );

    if (mounted) {
      setState(() => _saving = false);
      if (success) {
        debugPrint(
          '[DelegateBottomSheet] Delegate saved successfully, closing sheet',
        );
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: flutter.Text(
              widget.delegate == null
                  ? 'Delegate added successfully'
                  : 'Delegate updated successfully',
            ),
            backgroundColor: AyarTheme.success,
            duration: const Duration(seconds: 2),
          ),
        );
        Navigator.of(context).maybePop();
      } else {
        debugPrint('[DelegateBottomSheet] Failed to save delegate');
        final error = delegatesState.error;
        if (error != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: flutter.Text(error),
              backgroundColor: AyarTheme.danger,
              duration: const Duration(seconds: 3),
            ),
          );
        }
      }
    }
  }

  Future<void> _delete() async {
    if (widget.delegate == null || widget.onDeleted == null) return;
    setState(() => _deleting = true);
    final success = await widget.onDeleted!.call();
    if (mounted) {
      setState(() => _deleting = false);
      if (success) Navigator.of(context).maybePop();
    }
  }
}

class _InputField extends StatelessWidget {
  const _InputField({
    required this.controller,
    this.hintText,
    this.prefix,
    this.maxLength,
    this.keyboardType,
    this.errorText,
    this.onChanged,
  });

  final TextEditingController controller;
  final String? hintText;
  final Widget? prefix;
  final int? maxLength;
  final TextInputType? keyboardType;
  final String? errorText;
  final VoidCallback? onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          decoration: BoxDecoration(
            color: const Color(0xFF2F2F32),
            borderRadius: BorderRadius.circular(18),
            border:
                errorText != null
                    ? Border.all(color: AyarTheme.gold, width: 1)
                    : null,
          ),
          child: TextField(
            controller: controller,
            maxLength: maxLength,
            keyboardType: keyboardType,
            onChanged: onChanged != null ? (_) => onChanged!() : null,
            inputFormatters:
                maxLength != null
                    ? [FilteringTextInputFormatter.digitsOnly]
                    : null,
            decoration: InputDecoration(
              hintText: hintText,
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
        if (errorText != null && errorText!.isNotEmpty) ...[
          const SizedBox(height: 6),
          Text(
            errorText!,
            style: AyarTheme.body.copyWith(color: AyarTheme.gold, fontSize: 12),
          ),
        ],
      ],
    );
  }
}

class _CivilIdPreview extends StatelessWidget {
  const _CivilIdPreview({
    required this.onUpload,
    required this.uploading,
    this.fileName,
    this.imageFile,
    this.downloadUrl,
    this.uploadError,
  });

  final VoidCallback onUpload;
  final bool uploading;
  final String? fileName;
  final File? imageFile;
  final String? downloadUrl;
  final String? uploadError;

  @override
  Widget build(BuildContext context) {
    // Show preview if we have a local image file or a download URL
    final hasPreview =
        imageFile != null || (downloadUrl != null && downloadUrl!.isNotEmpty);

    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF2F2F32),
        borderRadius: BorderRadius.circular(24),
      ),
      padding: const EdgeInsets.all(12),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: Container(
          height: 200,
          decoration:
              hasPreview
                  ? null
                  : const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Color(0xFF5D6C8D), Color(0xFF2E3B52)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
          child: Stack(
            children: [
              // Image preview or placeholder
              if (hasPreview)
                Positioned.fill(
                  child:
                      imageFile != null
                          ? Image.file(
                            imageFile!,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                              return _buildPlaceholder();
                            },
                          )
                          : downloadUrl != null
                          ? Image.network(
                            UrlHelper.buildFullUrl(downloadUrl),
                            fit: BoxFit.cover,
                            loadingBuilder: (context, child, loadingProgress) {
                              if (loadingProgress == null) return child;
                              return const Center(
                                child: CircularProgressIndicator(),
                              );
                            },
                            errorBuilder: (context, error, stackTrace) {
                              return _buildPlaceholder();
                            },
                          )
                          : _buildPlaceholder(),
                )
              else
                _buildPlaceholder(),

              // Upload overlay
              if (uploading)
                Positioned.fill(
                  child: Container(
                    color: Colors.black.withOpacity(0.5),
                    child: const Center(
                      child: CircularProgressIndicator(color: AyarTheme.gold),
                    ),
                  ),
                ),

              // Error message overlay
              if (uploadError != null && !uploading)
                Positioned(
                  bottom: 8,
                  left: 8,
                  right: 8,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AyarTheme.danger.withOpacity(0.9),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: flutter.Text(
                      uploadError!,
                      style: AyarTheme.body.copyWith(
                        color: Colors.white,
                        fontSize:
                            16.sp, // Increased from 12 to 16.sp for better visibility
                      ),
                      textAlign: flutter.TextAlign.center,
                      maxLines: 2,
                      overflow: flutter.TextOverflow.ellipsis,
                    ),
                  ),
                ),

              // Success indicator
              if (!uploading && hasPreview && uploadError == null)
                Positioned(
                  top: 8,
                  right: 8,
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: AyarTheme.success.withOpacity(0.9),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.check,
                      color: Colors.white,
                      size: 16,
                    ),
                  ),
                ),

              // Tap to upload overlay (when not uploading and no preview)
              if (!hasPreview && !uploading)
                Positioned.fill(
                  child: InkWell(
                    onTap: onUpload,
                    child: Container(color: Colors.transparent),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPlaceholder() {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF5D6C8D), Color(0xFF2E3B52)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.upload_file_rounded,
              size: 64,
              color: Colors.white70,
            ),
            const SizedBox(height: 8),
            flutter.Text(
              fileName ?? 'Tap to upload ID',
              style: AyarTheme.body.copyWith(color: Colors.white70),
            ),
          ],
        ),
      ),
    );
  }
}
