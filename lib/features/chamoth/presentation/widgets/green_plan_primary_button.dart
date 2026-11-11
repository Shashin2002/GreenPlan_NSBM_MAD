import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:smart_gebere/features/chamoth/presentation/widgets/green_plan_auth_ui.dart';

/// Choose the existing shared auth button or the modern GreenPlan solid button.
enum GreenPlanPrimaryButtonVariant { authGradient, solidGreen }

class GreenPlanPrimaryButton extends StatelessWidget {
  const GreenPlanPrimaryButton({
    required this.label,
    required this.onPressed,
    this.variant = GreenPlanPrimaryButtonVariant.authGradient,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;

  /// Defaults to the previous authentication design so existing callers keep
  /// their appearance. Opt in to [GreenPlanPrimaryButtonVariant.solidGreen]
  /// on screens that use the modern solid-green primary-action style.
  final GreenPlanPrimaryButtonVariant variant;

  @override
  Widget build(BuildContext context) {
    if (variant == GreenPlanPrimaryButtonVariant.authGradient) {
      return AuthGradientButton(label: label, onPressed: onPressed);
    }

    return SizedBox(
      width: double.infinity,
      height: 54,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF1F5D3B),
          foregroundColor: Colors.white,
          disabledBackgroundColor: const Color(0xFF9AB8A6),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        child: Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
