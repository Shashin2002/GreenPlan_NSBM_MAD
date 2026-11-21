import 'package:flutter/material.dart';
import 'package:smart_gebere/l10n/app_localizations.dart';

const designerGreen = Color(0xFF008C20);
const designerDark = Color(0xFF004522);

class DesignerTheme extends StatelessWidget {
  const DesignerTheme({required this.child, super.key});
  final Widget child;
  @override
  Widget build(BuildContext context) => Theme(
        data: Theme.of(context).copyWith(
          scaffoldBackgroundColor: const Color(0xFFF7FCF7),
          colorScheme: Theme.of(context).colorScheme.copyWith(
                primary: designerGreen,
                secondary: const Color(0xFF72CE20),
                surface: const Color(0xFFFBFEFB),
              ),
          appBarTheme: const AppBarTheme(
            backgroundColor: designerDark,
            foregroundColor: Colors.white,
            elevation: 0,
            centerTitle: false,
            titleTextStyle:
                TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(24)),
            ),
          ),
          inputDecorationTheme: InputDecorationTheme(
            filled: true,
            fillColor: Colors.white,
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFFD6E2D8)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFFD6E2D8)),
            ),
          ),
          filledButtonTheme: FilledButtonThemeData(
            style: FilledButton.styleFrom(
              backgroundColor: designerGreen,
              foregroundColor: Colors.white,
              minimumSize: const Size(0, 48),
              textStyle: const TextStyle(fontWeight: FontWeight.w800),
              shape: const StadiumBorder(),
            ),
          ),
          outlinedButtonTheme: OutlinedButtonThemeData(
            style: OutlinedButton.styleFrom(
              foregroundColor: designerGreen,
              side: const BorderSide(color: designerGreen),
              shape: const StadiumBorder(),
            ),
          ),
        ),
        child: child,
      );
}

class DesignerSteps extends StatelessWidget {
  const DesignerSteps({required this.current, super.key});
  final int current;
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 24, top: 4),
        child: Row(
          children: [
            for (var i = 0; i < 4; i++)
              Expanded(
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Container(
                            height: 1.5,
                            color: i == 0
                                ? Colors.transparent
                                : const Color(0xFFD6E2D8),
                          ),
                        ),
                        Container(
                          width: 30,
                          height: 30,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: i <= current
                                ? const LinearGradient(
                                    begin: Alignment.topCenter,
                                    end: Alignment.bottomCenter,
                                    colors: [Color(0xFF8AE329), designerGreen],
                                  )
                                : null,
                            color: i > current ? Colors.white : null,
                            border: Border.all(
                              color: i <= current
                                  ? const Color(0xFF79CA42)
                                  : const Color(0xFFD2D9D3),
                            ),
                          ),
                          alignment: Alignment.center,
                          child: i < current
                              ? const Icon(
                                  Icons.check,
                                  size: 19,
                                  color: Colors.white,
                                )
                              : RichText(
                                  text: TextSpan(
                                    text: '${i + 1}',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w800,
                                      color: i <= current
                                          ? Colors.white
                                          : designerDark,
                                    ),
                                  ),
                                ),
                        ),
                        Expanded(
                          child: Container(
                            height: 1.5,
                            color: i == 3
                                ? Colors.transparent
                                : const Color(0xFFD6E2D8),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 7),
                    Text(
                      [
                        AppLocalizations.of(context).message('uiBasicSetup'),
                        AppLocalizations.of(context).message('uiLayoutConfig'),
                        AppLocalizations.of(context).message('uiReviewCost'),
                        AppLocalizations.of(context).message('uiSaveManage'),
                      ][i],
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: i == current
                            ? designerGreen
                            : const Color(0xFF526258),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      );
}

class DesignerArtwork extends StatelessWidget {
  const DesignerArtwork({this.height = 120, super.key});
  final double height;
  @override
  Widget build(BuildContext context) => ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: Image.asset(
          'assets/dashboard_greenhouse.png',
          alignment: Alignment.centerRight,
          height: height,
          width: double.infinity,
          fit: BoxFit.cover,
        ),
      );
}

class DesignerWizardChrome extends InheritedWidget {
  const DesignerWizardChrome({
    required this.actions,
    required super.child,
    super.key,
  });
  final Widget actions;
  static Widget? actionsOf(BuildContext context) => context
      .dependOnInheritedWidgetOfExactType<DesignerWizardChrome>()
      ?.actions;
  @override
  bool updateShouldNotify(DesignerWizardChrome oldWidget) =>
      actions != oldWidget.actions;
}

/// The parent Home shell continues to own the bottom navigation.
class DesignerWizardPage extends StatelessWidget {
  const DesignerWizardPage({
    required this.title,
    required this.step,
    required this.children,
    this.onBack,
    this.footer,
    super.key,
  });
  final String title;
  final int step;
  final List<Widget> children;
  final VoidCallback? onBack;
  final Widget? footer;
  @override
  Widget build(BuildContext context) => DesignerTheme(
        child: Builder(
          builder: (context) => Scaffold(
            backgroundColor: designerDark,
            body: SafeArea(
              bottom: false,
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 8, 20, 12),
                    child: Row(
                      children: [
                        if (onBack != null)
                          IconButton(
                            onPressed: onBack,
                            tooltip:
                                AppLocalizations.of(context).message('back'),
                            icon: const Icon(
                              Icons.arrow_back,
                              color: Colors.white,
                            ),
                          ),
                        const Icon(
                          Icons.eco_rounded,
                          color: Color(0xFF9CEB26),
                          size: 35,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                AppLocalizations.of(context).message('appName'),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 20,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              Text(
                                AppLocalizations.of(context)
                                    .message('dashboardSubtitle'),
                                style: const TextStyle(
                                  color: Color(0xFFC9E9C9),
                                  fontSize: 7,
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (DesignerWizardChrome.actionsOf(context)
                            case final actions?)
                          actions,
                      ],
                    ),
                  ),
                  Expanded(
                    child: Material(
                      color: Colors.white,
                      borderRadius:
                          const BorderRadius.vertical(top: Radius.circular(24)),
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 640),
                          child: Column(
                            children: [
                              Padding(
                                padding:
                                    const EdgeInsets.fromLTRB(12, 10, 20, 0),
                                child: Row(
                                  children: [
                                    if (onBack != null)
                                      IconButton(
                                        onPressed: onBack,
                                        tooltip: AppLocalizations.of(context)
                                            .message('back'),
                                        icon: const Icon(
                                          Icons.arrow_back,
                                          size: 21,
                                        ),
                                      ),
                                    Expanded(
                                      child: Text(
                                        title,
                                        style: const TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Expanded(
                                child: ListView(
                                  padding:
                                      const EdgeInsets.fromLTRB(22, 12, 22, 20),
                                  children: [
                                    DesignerSteps(current: step),
                                    ...children,
                                  ],
                                ),
                              ),
                              if (footer != null)
                                SafeArea(
                                  top: false,
                                  child: Padding(
                                    padding: const EdgeInsets.fromLTRB(
                                      22,
                                      8,
                                      22,
                                      16,
                                    ),
                                    child: footer,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
}

class DesignerHeading extends StatelessWidget {
  const DesignerHeading({
    required this.title,
    required this.subtitle,
    this.icon = Icons.eco,
    super.key,
  });
  final String title, subtitle;
  final IconData icon;
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 20),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: const Color(0xFFE9FBDD),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: designerGreen, size: 29),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 12,
                      height: 1.4,
                      color: Color(0xFF425149),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
}

class DesignerField extends StatelessWidget {
  const DesignerField({required this.label, required this.child, super.key});
  final String label;
  final Widget child;
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 6),
            child,
          ],
        ),
      );
}

class DesignerNextButton extends StatelessWidget {
  const DesignerNextButton({
    required this.label,
    required this.onPressed,
    super.key,
  });
  final String label;
  final VoidCallback? onPressed;
  @override
  Widget build(BuildContext context) => DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(28),
          gradient: const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF65D600), Color(0xFF00831B)],
          ),
          boxShadow: const [
            BoxShadow(
              color: Color(0x22008C20),
              blurRadius: 9,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: FilledButton(
          onPressed: onPressed,
          style: FilledButton.styleFrom(
            backgroundColor: Colors.transparent,
            shadowColor: Colors.transparent,
            disabledBackgroundColor: Colors.transparent,
            minimumSize: const Size(double.infinity, 46),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Flexible(
                child: Text(
                  AppLocalizations.of(context).inlineText(label),
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(width: 9),
              const Icon(Icons.arrow_forward, size: 19),
            ],
          ),
        ),
      );
}

class DesignerActions extends StatelessWidget {
  const DesignerActions({
    required this.onBack,
    required this.onNext,
    this.label = 'Next',
    super.key,
  });
  final VoidCallback onBack;
  final VoidCallback? onNext;
  final String label;
  @override
  Widget build(BuildContext context) => Row(
        children: [
          Expanded(
            flex: 4,
            child: OutlinedButton.icon(
              onPressed: onBack,
              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(0xFF17291E),
                side: const BorderSide(color: Color(0xFFE7EDE7)),
                backgroundColor: Colors.white,
                minimumSize: const Size(0, 46),
              ),
              icon: const Icon(Icons.arrow_back, size: 18),
              label: Text(AppLocalizations.of(context).message('back')),
            ),
          ),
          const SizedBox(width: 18),
          Expanded(
            flex: 5,
            child: DesignerNextButton(label: label, onPressed: onNext),
          ),
        ],
      );
}
