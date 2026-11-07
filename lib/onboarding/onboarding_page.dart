import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:smart_gebere/core/services/offline_storage.dart';
import 'package:smart_gebere/features/chamoth/presentation/widgets/green_plan_auth_ui.dart';
import 'package:smart_gebere/l10n/app_localizations.dart';
import 'package:smart_gebere/splash/language_selection_page.dart';

/// Three illustrated, informational pages shown only before onboarding is saved.
class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key, this.onCompleted});

  final Future<void> Function()? onCompleted;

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
      icon: Icons.agriculture_rounded,
      accent: Color(0xFF00A52B),
    ),
    _OnboardingItem(
      titleKey: 'onboardingDiseaseDetection',
      descriptionKey: 'onboardingDiseaseDetectionDesc',
      icon: Icons.document_scanner_outlined,
      accent: Color(0xFF087A8C),
    ),
    _OnboardingItem(
      titleKey: 'planGrowHarvest',
      descriptionKey: 'onboardingWorksOfflineDesc',
      icon: Icons.inventory_2_outlined,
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
        MaterialPageRoute<void>(builder: (_) => const LanguageSelectionPage()),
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
        decoration: const BoxDecoration(color: Color(0xFFF0FFF5)),
        child: SafeArea(
          child: Column(
            children: [
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: _completing ? null : _complete,
                  child: Text(l10n.text('skip')),
                ),
              ),
              Expanded(
                child: PageView.builder(
                  controller: _controller,
                  itemCount: _items.length,
                  onPageChanged: (value) => setState(() => _page = value),
                  itemBuilder: (context, index) => _OnboardingContent(
                    item: _items[index],
                    title: l10n.text(_items[index].titleKey),
                    description: l10n.text(_items[index].descriptionKey),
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
                          ? const Color(0xFF00A52B)
                          : const Color(0xFFC6DDCC),
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 22, 24, 28),
                child: AuthGradientButton(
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
        builder: (context, constraints) => SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 28),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: _FarmIllustration(icon: item.icon, color: item.accent),
                ),
                const SizedBox(height: 42),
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
          ),
        ),
      );
}

class _FarmIllustration extends StatelessWidget {
  const _FarmIllustration({required this.icon, required this.color});
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
        height: 230,
        width: 300,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(34),
          gradient: const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFBCEBFF), Color(0xFFEEFFF2)],
          ),
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            const Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: Color(0xFF70C878),
                  borderRadius:
                      BorderRadius.vertical(top: Radius.elliptical(220, 55)),
                ),
                child: SizedBox(height: 88),
              ),
            ),
            Container(
              height: 120,
              width: 178,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: .88),
                borderRadius: BorderRadius.circular(68),
                border: Border.all(color: color, width: 5),
              ),
            ),
            Icon(icon, size: 74, color: color),
            const Positioned(
              right: 25,
              top: 26,
              child: Icon(Icons.wb_sunny_rounded, color: Color(0xFFFFC83D)),
            ),
          ],
        ),
      );
}

class _OnboardingItem {
  const _OnboardingItem({
    required this.titleKey,
    required this.descriptionKey,
    required this.icon,
    required this.accent,
  });
  final String titleKey;
  final String descriptionKey;
  final IconData icon;
  final Color accent;
}
