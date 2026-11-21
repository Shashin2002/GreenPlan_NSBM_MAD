import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:smart_gebere/l10n/app_localizations.dart';

const financeGreen = Color(0xFF2C8032);
const financeInk = Color(0xFF195D25);
const financeBackground = Color(0xFFF1F8E8);
const financeMuted = Color(0xFF929CAF);

/// Uses the parent panel's available width, including when embedded in Home.
class FinanceResponsiveGrid extends StatelessWidget {
  const FinanceResponsiveGrid({
    required this.children,
    super.key,
    this.metrics = false,
  });
  final List<Widget> children;
  final bool metrics;
  @override
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (context, constraints) {
          final columns = metrics
              ? (constraints.maxWidth >= 900 ? 4 : 2)
              : (constraints.maxWidth >= 800 ? 2 : 1);
          final width = (constraints.maxWidth - (columns - 1) * 16) / columns;
          return Wrap(
            spacing: 16,
            runSpacing: 4,
            children: [
              for (final child in children)
                SizedBox(width: width, child: child),
            ],
          );
        },
      );
}

String money(num value) => 'Rs. ${NumberFormat('#,##0.##').format(value)}';
String compactMoney(num value) => value.abs() >= 1000
    ? 'Rs. ${NumberFormat('0.#').format(value / 1000)}k'
    : money(value);
String cropEmoji(String? emoji) =>
    emoji != null && emoji.isNotEmpty ? emoji : '🌱';

class FinanceCard extends StatelessWidget {
  const FinanceCard({
    required this.child,
    super.key,
    this.color = Colors.white,
    this.padding = 20,
    this.radius = 28,
    this.borderColor,
  });
  final Widget child;
  final Color color;
  final double padding;
  final double radius;
  final Color? borderColor;
  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        margin: const EdgeInsets.only(bottom: 12),
        padding: EdgeInsets.all(padding),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(radius),
          border: borderColor == null ? null : Border.all(color: borderColor!),
          boxShadow: [
            BoxShadow(
              color: financeInk.withValues(alpha: .045),
              blurRadius: 24,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Material(type: MaterialType.transparency, child: child),
      );
}

Widget financeTitle(BuildContext context, String title) => Padding(
      padding: const EdgeInsets.only(top: 10, bottom: 12),
      child: Text(
        AppLocalizations.of(context).inlineText(title),
        style: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w800,
          color: financeInk,
        ),
      ),
    );
Widget financeLabel(BuildContext context, String label) => Padding(
      padding: const EdgeInsets.only(bottom: 10, top: 8),
      child: Text(
        AppLocalizations.of(context).inlineText(label).toUpperCase(),
        style: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: Color(0xFF737D8F),
        ),
      ),
    );
Widget financeButton(
  BuildContext context,
  String label,
  VoidCallback? onPressed, {
  bool outlined = false,
  IconData? icon,
}) =>
    SizedBox(
      height: 54,
      child: outlined
          ? OutlinedButton(
              onPressed: onPressed,
              style: OutlinedButton.styleFrom(
                foregroundColor: financeGreen,
                backgroundColor: Colors.white,
                side: const BorderSide(color: Color(0xFFB3F0C5)),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(19),
                ),
              ),
              child: Text(
                AppLocalizations.of(context).inlineText(label),
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
            )
          : FilledButton(
              onPressed: onPressed,
              style: FilledButton.styleFrom(
                backgroundColor: financeGreen,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(19),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (icon != null) ...[
                    Icon(icon, size: 20),
                    const SizedBox(width: 8),
                  ],
                  Flexible(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        AppLocalizations.of(context).inlineText(label),
                        style: const TextStyle(fontWeight: FontWeight.w800),
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
InputDecoration financeInput(
  BuildContext context,
  String hint, {
  Widget? prefix,
  String? suffix,
}) =>
    InputDecoration(
      hintText: AppLocalizations.of(context).inlineText(hint),
      hintStyle: const TextStyle(color: financeMuted, fontSize: 14),
      filled: true,
      fillColor: financeBackground,
      prefixIcon: prefix,
      suffixText: suffix,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: const BorderSide(color: Color(0xFFD1F8DD)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: const BorderSide(color: Color(0xFFD1F8DD)),
      ),
    );

class FinanceBars extends StatelessWidget {
  const FinanceBars({
    required this.values,
    required this.labels,
    super.key,
    this.footer,
    this.colors,
  });
  final List<double> values;
  final List<String> labels;
  final List<Color>? colors;
  final Widget? footer;
  @override
  Widget build(BuildContext context) {
    final max = values.fold<double>(0, (a, b) => a > b ? a : b);
    final min = values.fold<double>(0, (a, b) => a < b ? a : b);
    final span = max == min ? 1.0 : max - min;
    final baseline = max == 0 && min == 0 ? 132.0 : max / span * 132;
    return FinanceCard(
      child: Column(
        children: [
          SizedBox(
            height: 160,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: List.generate(
                values.length,
                (i) => Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Tooltip(
                          message:
                              '${labels[i]}: ${NumberFormat('#,##0.##').format(values[i])}',
                          child: SizedBox(
                            height: 132,
                            child: Stack(
                              children: [
                                Positioned(
                                  left: 0,
                                  right: 0,
                                  top: values[i] < 0
                                      ? baseline
                                      : (baseline -
                                              (values[i].abs() / span * 132)
                                                  .clamp(2, 132))
                                          .clamp(0, 132),
                                  height: (values[i].abs() / span * 132)
                                      .clamp(2, 132),
                                  child: Container(
                                    decoration: BoxDecoration(
                                      color: values[i] < 0
                                          ? Colors.redAccent
                                          : colors?[i] ??
                                              (values[i] == max
                                                  ? financeGreen
                                                  : const Color(0xFF49AF4E)),
                                      borderRadius: const BorderRadius.vertical(
                                        top: Radius.circular(13),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        SizedBox(
                          height: 14,
                          width: double.infinity,
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              labels[i],
                              style: const TextStyle(
                                fontSize: 10,
                                color: financeMuted,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          const Divider(height: 28, color: Color(0xFFE4F7E8)),
          if (footer != null) footer!,
        ],
      ),
    );
  }
}

class FinanceFormShell extends StatelessWidget {
  const FinanceFormShell({
    required this.title,
    required this.subtitle,
    required this.children,
    super.key,
    this.trailing = '',
    this.closeButton = false,
    this.topPadding = 22,
    this.maxWidth = 520,
    this.titleFontSize = 24,
  });
  final String title, subtitle, trailing;
  final List<Widget> children;
  final bool closeButton;
  final double topPadding;
  final double maxWidth;
  final double titleFontSize;
  @override
  Widget build(BuildContext context) => Theme(
        data: Theme.of(context).copyWith(
          scaffoldBackgroundColor: financeBackground,
          colorScheme: ColorScheme.fromSeed(seedColor: financeGreen),
          textTheme: Theme.of(context).textTheme.apply(
                bodyColor: financeInk,
                displayColor: financeInk,
              ),
          chipTheme: Theme.of(context)
              .chipTheme
              .copyWith(shape: const StadiumBorder()),
          outlinedButtonTheme: OutlinedButtonThemeData(
            style: OutlinedButton.styleFrom(
              foregroundColor: financeInk,
              backgroundColor: financeBackground,
              minimumSize: const Size(double.infinity, 54),
              side: const BorderSide(color: Color(0xFFD1F8DD)),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
              ),
            ),
          ),
        ),
        child: Scaffold(
          body: SafeArea(
            child: Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: maxWidth),
                child: SingleChildScrollView(
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  padding: EdgeInsets.fromLTRB(
                    MediaQuery.sizeOf(context).width < 380 ? 12 : 22,
                    MediaQuery.sizeOf(context).height < 750 ? 20 : topPadding,
                    MediaQuery.sizeOf(context).width < 380 ? 12 : 22,
                    22,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          IconButton.filledTonal(
                            style: IconButton.styleFrom(
                              backgroundColor: Colors.white,
                              foregroundColor: financeGreen,
                            ),
                            onPressed: () => Navigator.pop(context),
                            tooltip: closeButton
                                ? AppLocalizations.of(context).message('close')
                                : AppLocalizations.of(context).message('back'),
                            icon: Icon(
                              closeButton ? Icons.close : Icons.arrow_back,
                            ),
                          ),
                          Text(
                            AppLocalizations.of(context).catalogText(trailing),
                            style: const TextStyle(
                              color: Color(0xFF737D8F),
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      Text(
                        AppLocalizations.of(context).inlineText(title),
                        style: TextStyle(
                          color: financeInk,
                          fontSize: titleFontSize,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        subtitle,
                        style: const TextStyle(color: Color(0xFF737D8F)),
                      ),
                      const SizedBox(height: 22),
                      ...children,
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      );
}
