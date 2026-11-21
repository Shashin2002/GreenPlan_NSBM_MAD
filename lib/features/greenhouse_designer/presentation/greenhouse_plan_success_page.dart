import 'package:flutter/material.dart';
import 'package:smart_gebere/features/greenhouse_designer/domain/greenhouse_plan.dart';
import 'package:smart_gebere/l10n/app_localizations.dart';

import 'designer_style.dart';

class GreenhousePlanSuccessPage extends StatelessWidget {
  const GreenhousePlanSuccessPage({
    required this.plan,
    required this.onDetails,
    required this.onAnother,
    super.key,
  });
  final GreenhousePlan plan;
  final VoidCallback onDetails;
  final VoidCallback onAnother;
  @override
  Widget build(BuildContext context) => DesignerWizardPage(
        title: AppLocalizations.of(context).message('uiNewGreenhousePlan'),
        step: 3,
        onBack: onDetails,
        children: [
          const SizedBox(height: 18),
          SizedBox(
            height: 160,
            child: Stack(
              alignment: Alignment.center,
              children: [
                for (var i = 0; i < 8; i++)
                  Positioned(
                    left: i.isEven ? 42.0 + i * 5 : null,
                    right: i.isOdd ? 42.0 + i * 5 : null,
                    top: 8.0 + i * 17,
                    child: Transform.rotate(
                      angle: i * .7,
                      child: Icon(
                        i.isEven ? Icons.eco : Icons.rectangle,
                        size: 12,
                        color: [
                          const Color(0xFF8ED827),
                          const Color(0xFFFFBE31),
                          const Color(0xFF22BFB0),
                          const Color(0xFFEF7561),
                        ][i % 4],
                      ),
                    ),
                  ),
                Container(
                  width: 105,
                  height: 105,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Color(0xFF8EE00A), designerGreen],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Color(0x3D65C400),
                        blurRadius: 24,
                        offset: Offset(0, 8),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.check_rounded,
                    size: 76,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
          Text(
            AppLocalizations.of(context).message('uiGreenhousePlanCreated'),
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 23, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 10),
          Text(
            AppLocalizations.of(context).message(
              'uiYourGreenhousePlanHasBeenSuccessfullyCreatedAndSaved',
            ),
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 14, height: 1.5),
          ),
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: const Color(0xFFE1EBDF)),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x14004F20),
                  blurRadius: 10,
                  offset: Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              children: [
                const SizedBox(width: 62, child: DesignerArtwork(height: 58)),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        plan.name,
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 10,
                        runSpacing: 6,
                        children: [
                          _stat(
                            Icons.grass,
                            AppLocalizations.of(context).message(
                              'uiPlantsc06efd',
                              {'value0': plan.layout.plantCount},
                            ),
                          ),
                          _stat(
                            Icons.grid_view,
                            '${(plan.lengthMeters * (plan.widthMeters - plan.aisleWidthMeters)).toStringAsFixed(1)} m²',
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 26),
          DesignerNextButton(
            label: AppLocalizations.of(context).message('uiViewPlanDetails'),
            onPressed: onDetails,
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: onAnother,
            style: OutlinedButton.styleFrom(
              minimumSize: const Size(double.infinity, 46),
            ),
            icon: const Icon(Icons.add, size: 19),
            label: Text(
              AppLocalizations.of(context).message('uiCreateAnotherPlan'),
            ),
          ),
          const SizedBox(height: 16),
        ],
      );

  Widget _stat(IconData icon, String label) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: designerGreen),
          const SizedBox(width: 4),
          Text(label, style: const TextStyle(fontSize: 10)),
        ],
      );
}
