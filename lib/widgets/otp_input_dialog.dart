import 'package:ayar_app/theme/ayar_theme.dart';
import 'package:ayar_app/ui/ayar_material.dart';
import 'package:ayar_app/widgets/otp_boxes.dart';
import 'package:flutter/material.dart' as material;

class OtpInputDialog extends StatefulWidget {
  const OtpInputDialog({
    super.key,
    this.message = 'Please enter the OTP to proceed transaction.',
    this.actionLabel = 'Proceed',
    this.length = 6,
    this.iconAsset = 'assets/icons/otp_dialog_icon.png',
  });

  final String message;
  final String actionLabel;
  final int length;
  final String iconAsset;

  static Future<String?> show(
    BuildContext context, {
    String message = 'Please enter the OTP to proceed transaction.',
    String actionLabel = 'Proceed',
    int length = 6,
    String iconAsset = 'assets/icons/otp_dialog_icon.png',
    bool barrierDismissible = true,
  }) {
    return material.showDialog<String>(
      context: context,
      barrierDismissible: barrierDismissible,
      builder:
          (_) => OtpInputDialog(
            message: message,
            actionLabel: actionLabel,
            length: length,
            iconAsset: iconAsset,
          ),
    );
  }

  @override
  State<OtpInputDialog> createState() => _OtpInputDialogState();
}

class _OtpInputDialogState extends State<OtpInputDialog> {
  String _otp = '';

  void _updateOtp(String value) {
    setState(() => _otp = value);
  }

  @override
  Widget build(BuildContext context) {
    final isComplete = _otp.length == widget.length;
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      child: Container(
        decoration: BoxDecoration(
          color: AyarTheme.surface,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: Colors.white.withOpacity(0.08)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.5),
              blurRadius: 24,
              offset: const Offset(0, 16),
            ),
          ],
        ),
        padding: const EdgeInsets.fromLTRB(24, 22, 24, 26),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withOpacity(0.12),
                border: Border.all(color: Colors.white.withOpacity(0.2)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.35),
                    blurRadius: 12,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Center(
                child: Image.asset(
                  widget.iconAsset,
                  width: 30,
                  height: 30,
                  fit: BoxFit.contain,
                ),
              ),
            ),
            const SizedBox(height: 14),
            Text(
              widget.message,
              textAlign: TextAlign.center,
              style: AyarTheme.body.copyWith(
                color: Colors.white70,
                height: 1.4,
                fontSize: 18,
              ),
            ),
            const SizedBox(height: 18),
            OtpBoxes(
              length: widget.length,
              onChanged: _updateOtp,
              onCompleted: _updateOtp,
              activeBorderColor: AyarTheme.gold,
              inactiveBorderColor: AyarTheme.gold.withOpacity(0.7),
            ),
            const SizedBox(height: 22),
            SizedBox(
              width: 160,
              height: 44,
              child: ElevatedButton(
                onPressed:
                    isComplete ? () => Navigator.of(context).pop(_otp) : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AyarTheme.gold,
                  foregroundColor: AyarTheme.charcoal,
                  disabledBackgroundColor: AyarTheme.gold.withOpacity(0.4),
                  disabledForegroundColor: AyarTheme.charcoal.withOpacity(0.6),
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(22),
                  ),
                ),
                child: Text(
                  widget.actionLabel,
                  style: AyarTheme.body.copyWith(
                    fontWeight: FontWeight.w700,
                    color: AyarTheme.charcoal,
                    fontSize: 24,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
