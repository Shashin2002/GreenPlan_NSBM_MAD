import 'package:flutter/material.dart';

abstract final class FertilizerUiTheme {
  static const primary = Color(0xFF2E7D32);
  static const darkGreen = Color(0xFF1B5E20);
  static const pageBackground = Color(0xFFF4F7F2);
  static const surfaceBorder = Color(0xFFDDEBDD);
  static const bodyText = Color(0xFF24352A);
  static const secondaryText = Color(0xFF52665A);
}

class FertilizerSurfaceCard extends StatelessWidget {
  const FertilizerSurfaceCard({
    required this.child,
    this.padding = const EdgeInsets.all(18),
    this.margin = EdgeInsets.zero,
    this.color = Colors.white,
    this.borderColor = FertilizerUiTheme.surfaceBorder,
    this.borderRadius = 18,
    super.key,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry margin;
  final Color color;
  final Color borderColor;
  final double borderRadius;

  @override
  Widget build(BuildContext context) => Card(
        margin: margin,
        elevation: 0,
        color: color,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(borderRadius),
          side: BorderSide(color: borderColor),
        ),
        child: Padding(padding: padding, child: child),
      );
}
