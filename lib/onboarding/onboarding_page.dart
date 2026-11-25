import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:smart_gebere/core/services/offline_storage.dart';
import 'package:smart_gebere/features/chamoth/presentation/widgets/green_plan_auth_ui.dart';
import 'package:smart_gebere/l10n/app_localizations.dart';
import 'package:smart_gebere/splash/language_selection_page.dart';

/// Three illustrated, informational pages shown only before onboarding is saved.
class OnboardingPage extends StatefulWidget {
  const OnboardingPage({
    super.key,
    this.onCompleted,
    this.loginBuilder,
  });

  final Future<void> Function()? onCompleted;
  final WidgetBuilder? loginBuilder;

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  final _controller = PageController();
  var _page = 0;
  var _completing = false;

  static const _items = <_OnboardingItem>[
    _OnboardingItem(
      titleKey: 'onboardingCropPlanning',
      descriptionKey: 'onboardingCropPlanningDesc',
      artwork: 'assets/auth/onboarding_greenhouse.png',
      accent: Color(0xFF00A52B),
    ),
    _OnboardingItem(
      titleKey: 'onboardingDiseaseDetection',
      descriptionKey: 'onboardingDiseaseDetectionDesc',
      artwork: 'assets/auth/onboarding_disease_scan.png',
      accent: Color(0xFF087A8C),
    ),
    _OnboardingItem(
      titleKey: 'planGrowHarvest',
      descriptionKey: 'onboardingWorksOfflineDesc',
      artwork: 'assets/auth/onboarding_harvest.png',
      accent: Color(0xFF198A42),
    ),
  ];

  Future<void> _next() async {
    if (_page < _items.length - 1) {
      await _controller.nextPage(
        duration: const Duration(milliseconds: 320),
        curve: Curves.easeOutCubic,
      );
      return;
    }
    await _complete();
  }

  Future<void> _complete() async {
    if (_completing) return;
    setState(() => _completing = true);
    try {
      await (widget.onCompleted?.call() ??
          OfflineStorage.setUserPref('onboarding_completed', true));
      if (!mounted) return;
      await Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(
          builder: widget.loginBuilder ?? (_) => const LanguageSelectionPage(),
        ),
      );
    } finally {
      if (mounted) setState(() => _completing = false);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      body: DecoratedBox(
        // Retain the illustrated three-page flow while adopting the other
        // version's subtle, page-specific background treatment.
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              _items[_page].accent.withValues(alpha: 0.10),
              const Color(0xFFF0FFF5),
              _items[_page].accent.withValues(alpha: 0.05),
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              Align(
                alignment: Alignment.centerRight,
                child: Padding(
                  padding: const EdgeInsets.only(right: 12),
                  child: TextButton(
                    onPressed: _completing ? null : _complete,
                    style: TextButton.styleFrom(
                      foregroundColor: const Color(0xFF006D17),
                      textStyle: GoogleFonts.poppins(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    child: Text(l10n.text('skip')),
                  ),
                ),
              ),
              Expanded(
                child: PageView.builder(
                  controller: _controller,
                  itemCount: _items.length,
                  onPageChanged: (value) => setState(() => _page = value),
                  itemBuilder: (context, index) => KeyedSubtree(
                    key: ValueKey('onboarding-current-page-$index'),
                    child: _OnboardingContent(
                      item: _items[index],
                      title: l10n.text(_items[index].titleKey),
                      description: l10n.text(_items[index].descriptionKey),
                    ),
                  ),
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  _items.length,
                  (index) => AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    width: index == _page ? 26 : 9,
                    height: 9,
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    decoration: BoxDecoration(
                      color: index == _page
                          ? _items[_page].accent
                          : _items[_page].accent.withValues(alpha: 0.22),
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 22, 24, 28),
                child: AuthGradientButton(
                  key: const ValueKey('onboarding-next'),
                  label: _page == _items.length - 1
                      ? l10n.text('getStarted')
                      : l10n.text('next'),
                  icon: _page == _items.length - 1
                      ? Icons.arrow_forward_rounded
                      : Icons.navigate_next_rounded,
                  onPressed: _completing ? null : _next,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OnboardingContent extends StatelessWidget {
  const _OnboardingContent({
    required this.item,
    required this.title,
    required this.description,
  });

  final _OnboardingItem item;
  final String title;
  final String description;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (context, constraints) {
          final planningPage = item.titleKey == 'onboardingCropPlanning';
          final copy = Padding(
            padding: const EdgeInsets.symmetric(horizontal: 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.poppins(
                    color: const Color(0xFF111A14),
                    fontSize: 29,
                    height: 1.16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  description,
                  style: GoogleFonts.poppins(
                    color: const Color(0xFF43574B),
                    fontSize: 15,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          );
          final illustration = _FarmIllustration(
            artwork: item.artwork,
            accent: item.accent,
            page: item.titleKey,
            height: constraints.maxHeight * .52,
          );
          final items = planningPage
              ? [copy, const SizedBox(height: 24), illustration]
              : [illustration, const SizedBox(height: 30), copy];

          return SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: items,
              ),
            ),
          );
        },
      );
}

class _FarmIllustration extends StatelessWidget {
  const _FarmIllustration({
    required this.artwork,
    required this.accent,
    required this.page,
    required this.height,
  });
  final String artwork;
  final Color accent;
  final String page;
  final double height;

  @override
  Widget build(BuildContext context) => SizedBox(
        height: height,
        width: double.infinity,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(artwork, fit: BoxFit.cover),
            if (page == 'onboardingDiseaseDetection')
              const Positioned(
                right: 12,
                top: 85,
                child: _ScanStatusCard(),
              ),
            if (page == 'planGrowHarvest')
              const Positioned(right: 14, top: 16, child: _YieldCard()),
          ],
        ),
      );
}

class _ScanStatusCard extends StatelessWidget {
  const _ScanStatusCard();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: .94),
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [BoxShadow(color: Color(0x22000000), blurRadius: 10)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.error_rounded,
                color: Color(0xFFD92D20),
                size: 17,
              ),
              const SizedBox(width: 5),
              Text(
                l10n.text('diseaseDetected'),
                style:
                    const TextStyle(fontSize: 11, fontWeight: FontWeight.w700),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.check_circle_rounded,
                color: Color(0xFF00A52B),
                size: 17,
              ),
              const SizedBox(width: 5),
              Text(
                l10n.text('suggestedCare'),
                style:
                    const TextStyle(fontSize: 11, fontWeight: FontWeight.w700),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _YieldCard extends StatelessWidget {
  const _YieldCard();

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.fromLTRB(12, 10, 12, 8),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: .94),
          borderRadius: BorderRadius.circular(18),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              AppLocalizations.of(context).text('higherYield'),
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
            ),
            const Text(
              '+24%',
              style: TextStyle(
                color: Color(0xFF008A18),
                fontSize: 24,
                fontWeight: FontWeight.w800,
              ),
            ),
            const Icon(
              Icons.trending_up_rounded,
              color: Color(0xFF00A52B),
              size: 25,
            ),
          ],
        ),
      );
}

class _OnboardingItem {
  const _OnboardingItem({
    required this.titleKey,
    required this.descriptionKey,
    required this.artwork,
    required this.accent,
  });
  final String titleKey;
  final String descriptionKey;
  final String artwork;
  final Color accent;
}
