import 'package:flutter/material.dart';
import 'package:smart_gebere/l10n/app_localizations.dart';

class AboutUsPage extends StatelessWidget {
  const AboutUsPage({super.key});

  static const _green = Color(0xFF2E7D32);

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: const Color(0xFFF7FAF7),
        appBar: AppBar(
          title: Text(AppLocalizations.of(context).inlineText('About Us')),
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
                    AppLocalizations.of(context).inlineText('GreenPlan'),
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
                        .inlineText('Plan better. Grow with confidence.'),
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: const Color(0xFF66776B)),
                  ),
                  const SizedBox(height: 28),
                  _section(
                      Icons.eco_outlined,
                      'Our purpose',
                      'GreenPlan brings everyday farm planning into one place, '
                          'helping growers organise their work and make informed decisions.'),
                  _section(
                      Icons.agriculture_outlined,
                      'Built for your farm',
                      'Explore crops, plan tasks, check weather, record income and '
                          'expenses, and review your farm performance.'),
                  _section(
                      Icons.auto_awesome_outlined,
                      'Support as you grow',
                      'Crop health tools and an AI farming assistant help you '
                          'explore growing questions alongside your farm information.'),
                  _section(
                      Icons.groups_outlined,
                      'The team behind GreenPlan',
                      'Created by the GreenPlan development team, with a focus on '
                          'practical tools for farming and greenhouse management.'),
                  const SizedBox(height: 8),
                  Text(
                    AppLocalizations.of(context)
                        .inlineText('Thank you for growing with GreenPlan.'),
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
