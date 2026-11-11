import 'package:flutter/material.dart';

abstract final class HarvestUi {
  static const backgroundTop = Color(0xFFEEF7EA);
  static const backgroundBottom = Color(0xFFE3F1DE);
  static const green = Color(0xFF2E7D32);
  static const greenDark = Color(0xFF1F5E25);
  static const greenMedium = Color(0xFF4CAF50);
  static const greenHeroEnd = Color(0xFF43A047);
  static const greenLight = Color(0xFFE8F5E3);
  static const greenLighter = Color(0xFFDCEFD6);
  static const muted = Color(0xFF7A9A7C);
  static const amber = Color(0xFFF5A623);
  static const cream = Color(0xFFFFF8E1);
  static const cardRadius = 22.0;
  static const cardShadow = BoxShadow(
    color: Color(0x1A2E7D32),
    blurRadius: 14,
    offset: Offset(0, 4),
  );
}

class HarvestPageBackground extends StatelessWidget {
  const HarvestPageBackground({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [HarvestUi.backgroundTop, HarvestUi.backgroundBottom],
        ),
      ),
      child: child,
    );
  }
}

class HarvestAppHeader extends StatelessWidget {
  const HarvestAppHeader({
    required this.title,
    required this.subtitle,
    this.onBack,
    this.trailing,
    super.key,
  });

  final String title;
  final String subtitle;
  final VoidCallback? onBack;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 18),
      child: Row(
        children: [
          if (onBack == null)
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: HarvestUi.green,
                borderRadius: BorderRadius.circular(13),
              ),
              child:
                  const Icon(Icons.eco_rounded, color: Colors.white, size: 23),
            )
          else
            Material(
              color: Colors.white,
              shape: const CircleBorder(),
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: onBack,
                child: const SizedBox(
                  width: 40,
                  height: 40,
                  child: Icon(Icons.arrow_back_rounded, color: HarvestUi.green),
                ),
              ),
            ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: HarvestUi.greenDark,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Color(0xFF5FA063),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          if (trailing != null) ...[
            const SizedBox(width: 10),
            trailing!,
          ],
        ],
      ),
    );
  }
}

class HarvestCircleButton extends StatelessWidget {
  const HarvestCircleButton({
    required this.icon,
    required this.onPressed,
    this.badge = false,
    super.key,
  });

  final IconData icon;
  final VoidCallback onPressed;
  final bool badge;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Material(
          color: Colors.white,
          shape: const CircleBorder(),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: onPressed,
            child: SizedBox(
              width: 40,
              height: 40,
              child: Icon(icon, size: 20, color: HarvestUi.green),
            ),
          ),
        ),
        if (badge)
          Positioned(
            right: 1,
            top: 0,
            child: Container(
              width: 9,
              height: 9,
              decoration: BoxDecoration(
                color: HarvestUi.amber,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 1.5),
              ),
            ),
          ),
      ],
    );
  }
}

class HarvestCard extends StatelessWidget {
  const HarvestCard({
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.color = Colors.white,
    this.shadow = true,
    this.radius = HarvestUi.cardRadius,
    super.key,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color color;
  final bool shadow;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(radius),
        boxShadow: shadow ? const [HarvestUi.cardShadow] : null,
      ),
      child: child,
    );
  }
}

class HarvestHeroCard extends StatelessWidget {
  const HarvestHeroCard({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(HarvestUi.cardRadius),
      child: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [HarvestUi.green, HarvestUi.greenHeroEnd],
          ),
        ),
        child: Stack(
          children: [
            Positioned(
              right: -34,
              top: -38,
              child: Container(
                width: 110,
                height: 110,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
              ),
            ),
            Padding(padding: const EdgeInsets.all(16), child: child),
          ],
        ),
      ),
    );
  }
}

class HarvestSmallCaps extends StatelessWidget {
  const HarvestSmallCaps(this.text, {this.color = HarvestUi.muted, super.key});

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: TextStyle(
        color: color,
        fontSize: 10,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.5,
      ),
    );
  }
}

class HarvestSectionHeading extends StatelessWidget {
  const HarvestSectionHeading({
    required this.title,
    this.subtitle,
    this.action,
    this.onAction,
    super.key,
  });

  final String title;
  final String? subtitle;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: HarvestUi.greenDark,
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                if (subtitle != null) ...[
                  const SizedBox(height: 3),
                  Text(
                    subtitle!,
                    style:
                        const TextStyle(color: HarvestUi.muted, fontSize: 11),
                  ),
                ],
              ],
            ),
          ),
          if (action != null)
            TextButton(
              onPressed: onAction,
              style: TextButton.styleFrom(
                foregroundColor: HarvestUi.green,
                padding: EdgeInsets.zero,
                minimumSize: const Size(0, 28),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: Text(
                action!,
                style:
                    const TextStyle(fontWeight: FontWeight.w700, fontSize: 12),
              ),
            ),
        ],
      ),
    );
  }
}

class HarvestBadge extends StatelessWidget {
  const HarvestBadge({
    required this.label,
    this.color = HarvestUi.green,
    this.backgroundColor = HarvestUi.greenLight,
    super.key,
  });

  final String label;
  final Color color;
  final Color backgroundColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 10,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class HarvestStatTile extends StatelessWidget {
  const HarvestStatTile({
    required this.label,
    required this.value,
    this.strong = false,
    super.key,
  });

  final String label;
  final String value;
  final bool strong;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
      decoration: BoxDecoration(
        color: strong ? HarvestUi.greenLighter : HarvestUi.greenLight,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          HarvestSmallCaps(label),
          const SizedBox(height: 5),
          Text(
            value,
            style: const TextStyle(
              color: HarvestUi.greenDark,
              fontSize: 16,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class HarvestProgressBar extends StatelessWidget {
  const HarvestProgressBar({
    required this.value,
    required this.color,
    super.key,
  });

  final double value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(999),
      child: LinearProgressIndicator(
        value: value.clamp(0, 1),
        minHeight: 6,
        backgroundColor: HarvestUi.greenLight,
        valueColor: AlwaysStoppedAnimation<Color>(color),
      ),
    );
  }
}

class HarvestBarChart extends StatelessWidget {
  const HarvestBarChart({
    required this.values,
    required this.labels,
    required this.colors,
    this.height = 112,
    super.key,
  });

  final List<double> values;
  final List<String> labels;
  final List<Color> colors;
  final double height;

  @override
  Widget build(BuildContext context) {
    if (values.isEmpty) return SizedBox(height: height);
    final maxValue = values.reduce((a, b) => a > b ? a : b);
    return SizedBox(
      height: height,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: List.generate(values.length, (index) {
          final barHeight =
              maxValue <= 0 ? 0.0 : (values[index] / maxValue) * (height - 24);
          return Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                SizedBox(
                  height: height - 20,
                  child: Align(
                    alignment: Alignment.bottomCenter,
                    child: Container(
                      width: 22,
                      height: barHeight,
                      decoration: BoxDecoration(
                        color: colors[index],
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(9),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  labels[index],
                  style: const TextStyle(
                    color: HarvestUi.muted,
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          );
        }),
      ),
    );
  }
}

class HarvestPrimaryButton extends StatelessWidget {
  const HarvestPrimaryButton({
    required this.label,
    required this.onPressed,
    this.backgroundColor = HarvestUi.green,
    this.foregroundColor = Colors.white,
    this.icon,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final Color backgroundColor;
  final Color foregroundColor;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 48,
      child: ElevatedButton.icon(
        onPressed: onPressed,
        icon: icon == null ? const SizedBox.shrink() : Icon(icon, size: 18),
        label: Text(label),
        style: ElevatedButton.styleFrom(
          backgroundColor: backgroundColor,
          foregroundColor: foregroundColor,
          elevation: 0,
          shape: const StadiumBorder(),
          textStyle: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13),
        ),
      ),
    );
  }
}

class HarvestOutlineButton extends StatelessWidget {
  const HarvestOutlineButton({
    required this.label,
    required this.onPressed,
    this.icon,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 48,
      child: OutlinedButton.icon(
        onPressed: onPressed,
        icon: icon == null ? const SizedBox.shrink() : Icon(icon, size: 18),
        label: Text(label),
        style: OutlinedButton.styleFrom(
          foregroundColor: HarvestUi.green,
          side: const BorderSide(color: HarvestUi.greenLighter),
          shape: const StadiumBorder(),
          textStyle: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13),
        ),
      ),
    );
  }
}
