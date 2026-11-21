import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:smart_gebere/features/bill_of_materials/bill_of_materials_page.dart';
import 'package:smart_gebere/l10n/app_localizations.dart';

class GreenhouseDesigner extends StatefulWidget {
  const GreenhouseDesigner({super.key});

  @override
  State<GreenhouseDesigner> createState() => _GreenhouseDesignerState();
}

class _GreenhouseDesignerState extends State<GreenhouseDesigner> {
  static const _green = Color(0xFF176B45);
  static const _darkGreen = Color(0xFF124B35);
  static const _ink = Color(0xFF202923);
  static const _canvas = Color(0xFFF6F8F5);

  String? _landReferenceName;
  String _irrigationMethod = 'Drip irrigation';

  Future<void> _selectLandReference() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.image,
      );
      if (!mounted || result == null || result.files.isEmpty) return;
      setState(() => _landReferenceName = result.files.single.name);
    } on Object catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppLocalizations.of(context)
                .message('uiCouldNotOpenTheImagePicker'),
          ),
        ),
      );
    }
  }

  void _showCalculatingMessage() {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context).message('uiCalculating')),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _canvas,
      appBar: AppBar(
        backgroundColor: _canvas,
        surfaceTintColor: Colors.transparent,
        leading: IconButton(
          tooltip: AppLocalizations.of(context).message('back'),
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.maybePop(context),
        ),
        title: Text(
          AppLocalizations.of(context).message('uiGreenhouseDesigner'),
          style: const TextStyle(
            color: _ink,
            fontSize: 19,
            fontWeight: FontWeight.w700,
          ),
        ),
        centerTitle: false,
      ),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 8, 18, 20),
          children: [
            _buildIntro(),
            const SizedBox(height: 20),
            _buildLandAreaCard(),
            const SizedBox(height: 16),
            _buildLandUploadCard(),
            const SizedBox(height: 18),
            _buildRecommendationCard(),
            const SizedBox(height: 22),
            _buildSectionHeading(
              AppLocalizations.of(context).message('uiMaterialsList'),
              AppLocalizations.of(context).message('uiSuggestedForYourDesign'),
            ),
            const SizedBox(height: 10),
            _buildMaterialsCard(),
            const SizedBox(height: 22),
            _buildSectionHeading(
              AppLocalizations.of(context).message('uiIrrigationMethod'),
              AppLocalizations.of(context).message('uiChooseAWateringSystem'),
            ),
            const SizedBox(height: 10),
            _buildIrrigationOptions(),
            const SizedBox(height: 24),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Container(
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 12),
          decoration: BoxDecoration(
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: .07),
                blurRadius: 14,
                offset: const Offset(0, -4),
              ),
            ],
          ),
          child: SizedBox(
            height: 54,
            child: ElevatedButton.icon(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const BillOfMaterialsPage(),
                  ),
                );
              },
              icon: const Icon(Icons.receipt_long_outlined),
              label: Text(
                AppLocalizations.of(context)
                    .message('uiGenerateBillOfMaterials'),
                style:
                    const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: _darkGreen,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildIntro() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppLocalizations.of(context).message('uiPlanYourGreenhouse'),
          style: const TextStyle(
            color: _ink,
            fontSize: 22,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          AppLocalizations.of(context)
              .message('uiReviewYourLandDetailsAndChooseASetupThat'),
          style: const TextStyle(
            color: Color(0xFF68736B),
            fontSize: 13,
            height: 1.45,
          ),
        ),
      ],
    );
  }

  Widget _buildLandAreaCard() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
      decoration: _cardDecoration(),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: const Color(0xFFE8F2EA),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.landscape_outlined, color: _green),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppLocalizations.of(context).message('uiLandArea'),
                  style: const TextStyle(
                    color: Color(0xFF667168),
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  AppLocalizations.of(context).inlineText('90 m²'),
                  style: const TextStyle(
                    color: _ink,
                    fontSize: 19,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
          TextButton.icon(
            onPressed: _showCalculatingMessage,
            icon: const Icon(Icons.calculate_outlined, size: 17),
            label: Text(AppLocalizations.of(context).message('uiAutoCal')),
            style: TextButton.styleFrom(
              foregroundColor: _green,
              textStyle:
                  const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
              visualDensity: VisualDensity.compact,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLandUploadCard() {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: _selectLandReference,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 21),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFB9D3C0), width: 1.2),
          ),
          child: Column(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: const Color(0xFFEAF4EC),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: const Icon(
                  Icons.add_photo_alternate_outlined,
                  color: _green,
                  size: 24,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                _landReferenceName ??
                    AppLocalizations.of(context)
                        .message('uiUploadLandReference'),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: _ink,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                _landReferenceName == null
                    ? AppLocalizations.of(context)
                        .message('uiAddAPhotoOrSitePlanToGuideYour')
                    : AppLocalizations.of(context)
                        .message('uiTapToChooseADifferentImage'),
                textAlign: TextAlign.center,
                style:
                    const TextStyle(color: Color(0xFF78827A), fontSize: 11.5),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRecommendationCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFEAF4EC),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFD7E9DB)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.auto_awesome, color: _green, size: 21),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppLocalizations.of(context).message('uiAIRecommendation'),
                  style: const TextStyle(
                    color: _darkGreen,
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  AppLocalizations.of(context).message(
                    'uiANaturallyVentilatedMTunnelWithDripIrrigationIs',
                  ),
                  style: const TextStyle(
                    color: Color(0xFF526359),
                    fontSize: 12,
                    height: 1.45,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeading(String title, String subtitle) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: _ink,
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                subtitle,
                style: const TextStyle(
                  color: Color(0xFF78827A),
                  fontSize: 11.5,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildMaterialsCard() {
    const materials = [
      ('GI frame pipes', '16 lengths • 32 mm', Icons.straighten),
      ('UV polythene cover', '200μ • 96 m²', Icons.wb_sunny_outlined),
      ('Shade net', '50% • 42 m²', Icons.grid_4x4),
      ('Grow bags', '30 cm • 288 units', Icons.shopping_bag_outlined),
    ];

    return DecoratedBox(
      decoration: _cardDecoration(),
      child: Column(
        children: [
          for (var index = 0; index < materials.length; index++) ...[
            ListTile(
              dense: true,
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 13, vertical: 3),
              leading: Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: const Color(0xFFEAF4EC),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(materials[index].$3, color: _green, size: 19),
              ),
              title: Text(
                AppLocalizations.of(context).catalogText(materials[index].$1),
                style: const TextStyle(
                  color: _ink,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
              subtitle: Text(
                AppLocalizations.of(context).catalogText(materials[index].$2),
                style: const TextStyle(color: Color(0xFF78827A), fontSize: 11),
              ),
              trailing: const Icon(Icons.check_circle, color: _green, size: 18),
            ),
            if (index != materials.length - 1)
              const Divider(height: 1, indent: 60, endIndent: 14),
          ],
        ],
      ),
    );
  }

  Widget _buildIrrigationOptions() {
    const options = [
      (
        'Drip irrigation',
        'Water directly to each plant',
        Icons.water_drop_outlined
      ),
      ('Sprinkler system', 'Water distributed over the crop', Icons.grain),
    ];

    return Column(
      children: [
        for (final option in options)
          Padding(
            padding: const EdgeInsets.only(bottom: 9),
            child: Material(
              color: Colors.white,
              borderRadius: BorderRadius.circular(15),
              child: InkWell(
                onTap: () => setState(() => _irrigationMethod = option.$1),
                borderRadius: BorderRadius.circular(15),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 13, vertical: 12),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(15),
                    border: Border.all(
                      color: _irrigationMethod == option.$1
                          ? _green
                          : const Color(0xFFE5EAE5),
                      width: _irrigationMethod == option.$1 ? 1.4 : 1,
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(option.$3, color: _green, size: 21),
                      const SizedBox(width: 11),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              AppLocalizations.of(context)
                                  .catalogText(option.$1),
                              style: const TextStyle(
                                color: _ink,
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              AppLocalizations.of(context)
                                  .catalogText(option.$2),
                              style: const TextStyle(
                                color: Color(0xFF78827A),
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Icon(
                        _irrigationMethod == option.$1
                            ? Icons.radio_button_checked
                            : Icons.radio_button_off,
                        color: _irrigationMethod == option.$1
                            ? _green
                            : const Color(0xFF9AA39C),
                        size: 20,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }

  BoxDecoration _cardDecoration() => BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE7ECE7)),
      );
}
