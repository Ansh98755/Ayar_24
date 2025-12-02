import 'dart:io';

import 'package:ayar_app/features/country/controller/country_controller.dart';
import 'package:ayar_app/features/profile/controller/delivery_delegates_controller.dart';
import 'package:ayar_app/features/profile/data/delivery_delegate_models.dart';
import 'package:ayar_app/l10n/ayar_localizations.dart';
import 'package:ayar_app/theme/ayar_theme.dart';
import 'package:ayar_app/widgets/country_selector.dart';
import 'package:ayar_app/ui/ayar_material.dart';
import 'package:ayar_app/widgets/ayar_button.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

class DelegateBottomSheet extends ConsumerStatefulWidget {
  const DelegateBottomSheet({
    super.key,
    this.delegate,
    this.onDeleted,
  });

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
            child: DelegateBottomSheet(delegate: delegate, onDeleted: onDeleted),
          ),
    );
  }

  @override
  ConsumerState<DelegateBottomSheet> createState() => _DelegateBottomSheetState();
}

class _DelegateBottomSheetState extends ConsumerState<DelegateBottomSheet> {
  late TextEditingController _nameController;
  late TextEditingController _contactController;
  bool _accepted = false;
  bool _saving = false;
  String? _downloadGuid;
  String? _fileName;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.delegate?.fullName);
    _contactController = TextEditingController(text: widget.delegate?.phone);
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
    final uploading = delegatesState.uploading;
    _downloadGuid ??= delegatesState.lastUploadGuid;

    return Container(
      decoration: BoxDecoration(
        color: AyarTheme.charcoal,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
      ),
      padding: const EdgeInsets.fromLTRB(24, 28, 24, 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _InputField(
            controller: _nameController,
            hintText: 'Joseph Jonnathen',
          ),
          const SizedBox(height: 16),
          _InputField(
            controller: _contactController,
            hintText: '51237071',
            prefix: const CountrySelector(),
          ),
          const SizedBox(height: 16),
          _CivilIdPreview(
            fileName: _fileName,
            uploading: uploading,
            onUpload: _pickAndUploadFile,
          ),
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Checkbox(
                value: _accepted,
                onChanged:
                    (value) => setState(() => _accepted = value ?? false),
                activeColor: AyarTheme.gold,
                side: const BorderSide(color: Colors.white54),
              ),
              Expanded(
                child: RichText(
                  text: context.l10n.translateSpan(
                    TextSpan(
                      style: AyarTheme.body.copyWith(fontSize: 14),
                      children: const [
                        TextSpan(text: 'I accept to the '),
                        TextSpan(
                          text: 'terms & conditions',
                          style: TextStyle(
                            color: AyarTheme.gold,
                            decoration: TextDecoration.underline,
                          ),
                        ),
                        TextSpan(text: ' for adding delivery delegates.'),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          AyarButton(
            label: isEditing ? 'Update' : 'Add Delegate',
            onPressed: _accepted && !saving ? () => _save(country.normalizedDialCode) : null,
            loading: saving,
          ),
          if (isEditing && widget.onDeleted != null) ...[
            const SizedBox(height: 12),
            AyarButton(
              label: 'Delete',
              variant: AyarButtonVariant.outline,
              onPressed: saving ? null : _delete,
              loading: saving,
            ),
          ],
        ],
      ),
    );
  }

  Future<void> _pickAndUploadFile() async {
    final picker = ImagePicker();
    final file = await picker.pickImage(source: ImageSource.gallery);
    if (file == null) return;
    final result = await ref
        .read(deliveryDelegatesControllerProvider.notifier)
        .uploadDocument(File(file.path));
    if (!mounted) return;
    if (result != null) {
      setState(() {
        _downloadGuid = result;
        _fileName = file.name;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('ID uploaded'),
          backgroundColor: AyarTheme.surface,
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Upload failed'),
          backgroundColor: AyarTheme.danger,
        ),
      );
    }
  }

  Future<void> _save(String dialCode) async {
    final name = _nameController.text.trim();
    final phone = _contactController.text.trim();
    if (name.isEmpty || phone.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Please fill all fields'),
          backgroundColor: AyarTheme.warning,
        ),
      );
      return;
    }
    setState(() => _saving = true);
    final success = await ref
        .read(deliveryDelegatesControllerProvider.notifier)
        .saveDelegate(
          id: widget.delegate?.id,
          fullName: name,
          phone: phone,
          dialCode: dialCode,
          downloadGuid: _downloadGuid,
        );
    if (mounted) {
      setState(() => _saving = false);
      if (success) {
        Navigator.of(context).maybePop();
      }
    }
  }

  Future<void> _delete() async {
    if (widget.delegate == null || widget.onDeleted == null) return;
    setState(() => _saving = true);
    final success = await widget.onDeleted!.call();
    if (mounted) {
      setState(() => _saving = false);
      if (success) Navigator.of(context).maybePop();
    }
  }
}

class _InputField extends StatelessWidget {
  const _InputField({required this.controller, this.hintText, this.prefix});

  final TextEditingController controller;
  final String? hintText;
  final Widget? prefix;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF2F2F32),
        borderRadius: BorderRadius.circular(18),
      ),
      child: TextField(
        controller: controller,
        decoration: InputDecoration(
          hintText: hintText,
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
    );
  }
}

class _CivilIdPreview extends StatelessWidget {
  const _CivilIdPreview({
    required this.onUpload,
    required this.uploading,
    this.fileName,
  });

  final VoidCallback onUpload;
  final bool uploading;
  final String? fileName;

  @override
  Widget build(BuildContext context) {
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
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF5D6C8D), Color(0xFF2E3B52)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: InkWell(
            onTap: uploading ? null : onUpload,
            child: Center(
              child:
                  uploading
                      ? const CircularProgressIndicator()
                      : Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.upload_file_rounded,
                            size: 64,
                            color: Colors.white70,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            fileName ?? 'Tap to upload ID',
                            style: AyarTheme.body.copyWith(
                              color: Colors.white70,
                            ),
                          ),
                        ],
                      ),
            ),
          ),
        ),
      ),
    );
  }
}
