import 'package:flutter/material.dart';
import 'package:smart_gebere/features/chamoth/presentation/widgets/green_plan_auth_ui.dart';

class GreenPlanPrimaryButton extends StatelessWidget {
  const GreenPlanPrimaryButton({
    required this.label,
    required this.onPressed,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) =>
      AuthGradientButton(label: label, onPressed: onPressed);
}
