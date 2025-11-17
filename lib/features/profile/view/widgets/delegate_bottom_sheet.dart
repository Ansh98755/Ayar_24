import 'package:ayar_app/theme/ayar_theme.dart';
import 'package:ayar_app/widgets/flag_prefix.dart';
import 'package:ayar_app/ui/ayar_material.dart';

class DelegateBottomSheet extends StatefulWidget {
  const DelegateBottomSheet({
    super.key,
    required this.name,
    required this.contact,
  });

  final String name;
  final String contact;

  static Future<void> show(
    BuildContext context, {
    required String name,
    required String contact,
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
            child: DelegateBottomSheet(name: name, contact: contact),
          ),
    );
  }

  @override
  State<DelegateBottomSheet> createState() => _DelegateBottomSheetState();
}

class _DelegateBottomSheetState extends State<DelegateBottomSheet> {
  late TextEditingController _nameController;
  late TextEditingController _contactController;
  bool _accepted = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.name);
    _contactController = TextEditingController(text: widget.contact);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _contactController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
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
            prefix: const FlagPrefix(),
          ),
          const SizedBox(height: 16),
          _CivilIdPreview(),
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
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed:
                  _accepted ? () => Navigator.of(context).maybePop() : null,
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
    );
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
          child: const Center(
            child: Icon(Icons.credit_card, size: 120, color: Colors.white70),
          ),
        ),
      ),
    );
  }
}
