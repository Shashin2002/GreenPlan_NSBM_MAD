import 'package:flutter/material.dart';

abstract final class FertilizerUiTheme {
  static const primary = Color(0xFF07951A);
  static const darkGreen = Color(0xFF1B5E20);
  static const pageBackground = Color(0xFFF7F9F8);
  static const surfaceBorder = Color(0xFFDDEBDD);
  static const bodyText = Color(0xFF24352A);
  static const secondaryText = Color(0xFF52665A);
}

/// Shared greenhouse-inspired title banner for the fertilizer preparation flow.
class FertilizerPageBanner extends StatelessWidget {
  const FertilizerPageBanner({
    required this.title,
    required this.subtitle,
    required this.icon,
    super.key,
  });

  final String title;
  final String subtitle;
  final IconData icon;

  @override
  Widget build(BuildContext context) => Container(
        constraints: const BoxConstraints(minHeight: 112),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage('assets/dashboard_greenhouse_photo.jpg'),
            fit: BoxFit.cover,
            colorFilter: ColorFilter.mode(Color(0xA6064B25), BlendMode.darken),
          ),
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
        ),
        child: Row(
          children: [
            if (Navigator.of(context).canPop()) ...[
              IconButton(
                tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                onPressed: () => Navigator.of(context).maybePop(),
                icon: const Icon(Icons.arrow_back_rounded),
                color: Colors.white,
                iconSize: 28,
              ),
              const SizedBox(width: 8),
            ],
            Container(
              width: 54,
              height: 54,
              decoration: BoxDecoration(
                color: const Color(0xFF24B900),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(icon, color: Colors.white, size: 30),
            ),
            const SizedBox(width: 18),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    subtitle,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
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
        elevation: 2,
        shadowColor: const Color(0x180D3C20),
        color: color,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(borderRadius),
          side: BorderSide(color: borderColor),
        ),
        child: Padding(padding: padding, child: child),
      );
}
