import 'package:flutter/material.dart';
import 'package:smart_gebere/l10n/app_localizations.dart';

class AboutUsPage extends StatelessWidget {
  const AboutUsPage({super.key});

  static const _green = Color(0xFF2E7D32);

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: const Color(0xFFF7FAF7),
        appBar: AppBar(
          title: Text(AppLocalizations.of(context).message('uiAboutUs')),
          backgroundColor: Colors.white,
          foregroundColor: _green,
          surfaceTintColor: Colors.transparent,
        ),
        body: SafeArea(
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  const SizedBox(height: 12),
                  Center(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(24),
                      child: Image.asset(
                        'assets/apkIcon.jpg',
                        width: 96,
                        height: 96,
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    AppLocalizations.of(context).message('appName'),
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                      color: _green,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    AppLocalizations.of(context)
                        .message('uiPlanBetterGrowWithConfidence'),
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Color(0xFF66776B)),
                  ),
                  const SizedBox(height: 28),
                  _section(
                    Icons.eco_outlined,
                    AppLocalizations.of(context).message('uiOurPurpose'),
                    AppLocalizations.of(context).message(
                      'uiGreenPlanBringsEverydayFarmPlanningIntoOnePlaceHelping',
                    ),
                  ),
                  _section(
                    Icons.agriculture_outlined,
                    AppLocalizations.of(context).message('uiBuiltForYourFarm'),
                    AppLocalizations.of(context).message(
                      'uiExploreCropsPlanTasksCheckWeatherRecordIncomeAnd',
                    ),
                  ),
                  _section(
                    Icons.auto_awesome_outlined,
                    AppLocalizations.of(context).message('uiSupportAsYouGrow'),
                    AppLocalizations.of(context).message(
                      'uiCropHealthToolsAndAnAIFarmingAssistantHelp',
                    ),
                  ),
                  _section(
                    Icons.groups_outlined,
                    AppLocalizations.of(context)
                        .message('uiTheTeamBehindGreenPlan'),
                    AppLocalizations.of(context).message(
                      'uiCreatedByTheGreenPlanDevelopmentTeamWithAFocus',
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    AppLocalizations.of(context)
                        .message('uiThankYouForGrowingWithGreenPlan'),
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: _green,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ),
      );

  Widget _section(IconData icon, String title, String description) => Card(
        color: Colors.white,
        elevation: 0,
        margin: const EdgeInsets.only(bottom: 16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: Color(0xFFD5E6D9)),
        ),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: _green, size: 28),
              const SizedBox(height: 12),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF17452D),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                description,
                style: const TextStyle(height: 1.6, color: Color(0xFF66776B)),
              ),
            ],
          ),
        ),
      );
}
