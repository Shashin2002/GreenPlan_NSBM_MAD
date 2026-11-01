import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:smart_gebere/core/models/farm_record.dart';
import 'package:smart_gebere/core/services/offline_storage.dart';
import 'package:smart_gebere/core/widgets/green_plan_bottom_navigation_bar.dart';
import 'package:smart_gebere/features/harvest/harvest_calendar_page.dart';
import 'package:smart_gebere/features/harvest/harvest_ui.dart';
import 'package:uuid/uuid.dart';

class LogHarvestPage extends StatefulWidget {
  const LogHarvestPage({super.key});

  @override
  State<LogHarvestPage> createState() => _LogHarvestPageState();
}

class _LogHarvestPageState extends State<LogHarvestPage> {
  final _formKey = GlobalKey<FormState>();
  final _weightController = TextEditingController(text: '18');
  final _crateController = TextEditingController(text: '2');
  final _notesController = TextEditingController();

  static const _cropOptions = ['Tomato', 'Cucumber', 'Pepper'];
  static const _cropEmojis = ['🍅', '🥒', '🫑'];
  static const _greenhouseOptions = [
    'North Plot',
    'Home Garden',
    'Market house',
    'Pack house',
  ];

  String _selectedCrop = 'Tomato';
  String _selectedGreenhouse = 'North Plot';
  String _quality = 'Excellent';
  DateTime _harvestDate = DateTime(2026, 10, 4);
  TimeOfDay _harvestTime = const TimeOfDay(hour: 7, minute: 30);
  bool _isSubmitting = false;
  String? _photoLabel;

  @override
  void dispose() {
    _weightController.dispose();
    _crateController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _harvestDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );
    if (date != null) setState(() => _harvestDate = date);
  }

  Future<void> _pickTime() async {
    final time = await showTimePicker(
      context: context,
      initialTime: _harvestTime,
    );
    if (time != null) setState(() => _harvestTime = time);
  }

  Future<void> _pickPhoto() async {
    try {
      final picked = await ImagePicker().pickImage(source: ImageSource.gallery);
      if (picked != null && mounted) {
        setState(() => _photoLabel = picked.name);
      }
    } on Exception catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Unable to attach photo: $error')),
        );
      }
    }
  }

  Future<void> _saveHarvest() async {
    if (_isSubmitting || !_formKey.currentState!.validate()) return;
    setState(() => _isSubmitting = true);

    try {
      final weight = double.parse(_weightController.text);
      final crateCount = int.parse(_crateController.text);
      final user = FirebaseAuth.instance.currentUser;
      final now = DateTime.now();
      final details = [
        _selectedGreenhouse,
        '$crateCount ${crateCount == 1 ? 'crate' : 'crates'}',
        '$_quality quality',
      ].join(' • ');
      final notes = _notesController.text.trim();
      final record = FarmRecord(
        id: const Uuid().v4(),
        userId: user?.uid ?? 'local-user',
        type: RecordType.harvest,
        cropName: _selectedCrop,
        date: DateTime(
          _harvestDate.year,
          _harvestDate.month,
          _harvestDate.day,
          _harvestTime.hour,
          _harvestTime.minute,
        ),
        description: '$details • Harvest recorded for $_selectedCrop',
        harvestQuantity: weight,
        harvestUnit: 'kg',
        qualityRating: switch (_quality) {
          'Excellent' => 5,
          'Good' => 4,
          _ => 3,
        },
        notes: notes.isEmpty ? 'No additional notes.' : notes,
        imageUrls: const [],
        createdAt: now,
        updatedAt: now,
      );

      await OfflineStorage.saveFarmRecord(record.id, record.toJson());
      final userId = user?.uid;
      if (userId != null && userId.isNotEmpty) {
        await FirebaseFirestore.instance
            .collection('farmers')
            .doc(userId)
            .collection('records')
            .doc(record.id)
            .set(record.toJson());
      }

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Harvest saved successfully.')),
      );
      Navigator.of(context).maybePop();
    } on Object catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Unable to save harvest: $error')),
        );
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: HarvestUi.backgroundTop,
      body: HarvestPageBackground(
        child: SafeArea(
          bottom: false,
          child: Column(
            children: [
              HarvestAppHeader(
                title: 'Log Harvest',
                subtitle: "Record today's collection",
                onBack: () => Navigator.of(context).maybePop(),
              ),
              Expanded(
                child: Form(
                  key: _formKey,
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 22),
                    children: [
                      _banner(),
                      const SizedBox(height: 20),
                      _cropSection(),
                      const SizedBox(height: 20),
                      _formCard(),
                      const SizedBox(height: 20),
                      _qualitySection(),
                      const SizedBox(height: 20),
                      _photoSection(),
                      const SizedBox(height: 20),
                      _yieldCard(),
                      const SizedBox(height: 16),
                    ],
                  ),
                ),
              ),
              _bottomActions(),
            ],
          ),
        ),
      ),
      bottomNavigationBar: GreenPlanBottomNavigationBar(
        currentIndex: 2,
        onDestinationSelected: (index) {
          if (index == 3) {
            Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const HarvestCalendarPage(),
              ),
            );
          } else if (index != 2) {
            Navigator.of(context).popUntil((route) => route.isFirst);
          }
        },
      ),
    );
  }

  Widget _banner() {
    return const HarvestHeroCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          HarvestSmallCaps('TODAY • SUNDAY, OCT 4', color: Colors.white),
          SizedBox(height: 8),
          Text(
            'New harvest entry',
            style: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.w800,
            ),
          ),
          SizedBox(height: 4),
          Text(
            'Fill in the details below to save this collection.',
            style: TextStyle(color: Colors.white, fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget _cropSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const HarvestSectionHeading(title: 'Which crop?'),
        Row(
          children: List.generate(_cropOptions.length, (index) {
            final crop = _cropOptions[index];
            final selected = crop == _selectedCrop;
            return Expanded(
              child: Padding(
                padding: EdgeInsets.only(right: index == 2 ? 0 : 8),
                child: GestureDetector(
                  onTap: () => setState(() => _selectedCrop = crop),
                  child: Container(
                    height: 94,
                    decoration: BoxDecoration(
                      color: selected ? HarvestUi.green : Colors.white,
                      borderRadius: BorderRadius.circular(18),
                      boxShadow: selected ? null : const [HarvestUi.cardShadow],
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          _cropEmojis[index],
                          style: const TextStyle(fontSize: 26),
                        ),
                        const SizedBox(height: 7),
                        Text(
                          crop,
                          style: TextStyle(
                            color:
                                selected ? Colors.white : HarvestUi.greenDark,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }),
        ),
      ],
    );
  }

  Widget _formCard() {
    return HarvestCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _fieldLabel('Greenhouse'),
          Container(
            height: 48,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: HarvestUi.greenLight,
              borderRadius: BorderRadius.circular(14),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: _selectedGreenhouse,
                isExpanded: true,
                icon: const Icon(
                  Icons.keyboard_arrow_down,
                  color: HarvestUi.green,
                ),
                style: const TextStyle(
                  color: HarvestUi.greenDark,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
                items: _greenhouseOptions
                    .map(
                      (place) => DropdownMenuItem(
                        value: place,
                        child: Text('$place • $_selectedCrop'),
                      ),
                    )
                    .toList(),
                onChanged: (value) {
                  if (value != null) {
                    setState(() => _selectedGreenhouse = value);
                  }
                },
              ),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _valueField(
                  label: 'Date',
                  value: _isoDate(_harvestDate),
                  onTap: _pickDate,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _valueField(
                  label: 'Time',
                  value: _timeString(_harvestTime),
                  onTap: _pickTime,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _editableField(
                  label: 'Weight',
                  controller: _weightController,
                  suffix: 'kg',
                  decimal: true,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _editableField(
                  label: 'Crates',
                  controller: _crateController,
                  suffix: 'units',
                  decimal: false,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _qualitySection() {
    const qualities = ['Excellent', 'Good', 'Fair'];
    return Column(
      children: [
        const HarvestSectionHeading(title: 'Quality & condition'),
        HarvestCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: qualities.map((quality) {
                  final selected = _quality == quality;
                  return Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(
                        right: quality == qualities.last ? 0 : 7,
                      ),
                      child: GestureDetector(
                        onTap: () => setState(() => _quality = quality),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: selected
                                ? HarvestUi.green
                                : HarvestUi.greenLight,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            quality,
                            style: TextStyle(
                              color:
                                  selected ? Colors.white : HarvestUi.greenDark,
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),
              _fieldLabel('Notes (optional)'),
              TextFormField(
                controller: _notesController,
                maxLines: 3,
                style: const TextStyle(
                  color: HarvestUi.greenDark,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
                decoration: InputDecoration(
                  filled: true,
                  fillColor: HarvestUi.greenLight,
                  hintText: 'Add a note about this harvest',
                  hintStyle:
                      const TextStyle(color: HarvestUi.muted, fontSize: 11),
                  contentPadding: const EdgeInsets.all(12),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _photoSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const HarvestSectionHeading(title: 'Add photos'),
        Row(
          children: [
            const Expanded(
              child: _PhotoPlaceholder(
                gradient: [Color(0xFFBDE9C4), Color(0xFF4CAF50)],
                emoji: '🍅',
              ),
            ),
            const SizedBox(width: 10),
            const Expanded(
              child: _PhotoPlaceholder(
                gradient: [Color(0xFFE7F189), Color(0xFF55A64D)],
                emoji: '🧺',
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: GestureDetector(
                onTap: _pickPhoto,
                child: CustomPaint(
                  painter: _DashedRoundedBorderPainter(),
                  child: Container(
                    height: 104,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.6),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.add_rounded,
                          color: HarvestUi.green,
                          size: 25,
                        ),
                        const SizedBox(height: 3),
                        Text(
                          _photoLabel == null ? 'Add' : 'Added',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: HarvestUi.green,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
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
      ],
    );
  }

  Widget _yieldCard() {
    return HarvestCard(
      color: HarvestUi.cream,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: const Color(0xFFFFE9B2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.bar_chart_rounded, color: HarvestUi.amber),
          ),
          const SizedBox(width: 10),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Yield prediction update',
                  style: TextStyle(
                    color: Color(0xFF8A4B08),
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                SizedBox(height: 4),
                Text.rich(
                  TextSpan(
                    style: TextStyle(
                      color: Color(0xFF9B6B2B),
                      fontSize: 11,
                      height: 1.4,
                    ),
                    children: [
                      TextSpan(
                        text:
                            "Based on today's 18 kg, we predict the next harvest will be around ",
                      ),
                      TextSpan(
                        text: 'Oct 11',
                        style: TextStyle(fontWeight: FontWeight.w800),
                      ),
                      TextSpan(text: ' with '),
                      TextSpan(
                        text: '~22 kg',
                        style: TextStyle(fontWeight: FontWeight.w800),
                      ),
                      TextSpan(text: '.'),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _bottomActions() {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      decoration: const BoxDecoration(
        color: Colors.white,
        boxShadow: [HarvestUi.cardShadow],
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            SizedBox(
              width: 48,
              height: 48,
              child: OutlinedButton(
                onPressed: () => Navigator.of(context).maybePop(),
                style: OutlinedButton.styleFrom(
                  padding: EdgeInsets.zero,
                  foregroundColor: HarvestUi.green,
                  side: const BorderSide(color: HarvestUi.green),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: const Icon(Icons.close_rounded),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: HarvestPrimaryButton(
                label: 'Save harvest',
                onPressed: _isSubmitting ? null : _saveHarvest,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _fieldLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        text,
        style: const TextStyle(
          color: HarvestUi.muted,
          fontSize: 10,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _valueField({
    required String label,
    required String value,
    required VoidCallback onTap,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _fieldLabel(label),
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          child: Container(
            height: 48,
            alignment: Alignment.centerLeft,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: HarvestUi.greenLight,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Text(
              value,
              style: const TextStyle(
                color: HarvestUi.greenDark,
                fontSize: 11,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _editableField({
    required String label,
    required TextEditingController controller,
    required String suffix,
    required bool decimal,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _fieldLabel(label),
        TextFormField(
          controller: controller,
          keyboardType: TextInputType.numberWithOptions(decimal: decimal),
          validator: (value) {
            final parsed = decimal
                ? double.tryParse(value ?? '')
                : int.tryParse(value ?? '');
            return parsed == null || parsed <= 0
                ? 'Enter a valid $label.'
                : null;
          },
          style: const TextStyle(
            color: HarvestUi.greenDark,
            fontSize: 12,
            fontWeight: FontWeight.w800,
          ),
          decoration: InputDecoration(
            filled: true,
            fillColor: HarvestUi.greenLight,
            suffixText: suffix,
            suffixStyle: const TextStyle(
              color: HarvestUi.muted,
              fontSize: 10,
              fontWeight: FontWeight.w600,
            ),
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 13),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide.none,
            ),
          ),
        ),
      ],
    );
  }

  String _isoDate(DateTime date) => '${date.year.toString().padLeft(4, '0')}-'
      '${date.month.toString().padLeft(2, '0')}-'
      '${date.day.toString().padLeft(2, '0')}';

  String _timeString(TimeOfDay time) =>
      '${time.hour.toString().padLeft(2, '0')}:'
      '${time.minute.toString().padLeft(2, '0')}';
}

class _PhotoPlaceholder extends StatelessWidget {
  const _PhotoPlaceholder({
    required this.gradient,
    required this.emoji,
  });

  final List<Color> gradient;
  final String emoji;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 104,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: gradient,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Center(child: Text(emoji, style: const TextStyle(fontSize: 30))),
    );
  }
}

class _DashedRoundedBorderPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          Offset.zero & size,
          const Radius.circular(16),
        ),
      );
    final paint = Paint()
      ..color = HarvestUi.green
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    for (final metric in path.computeMetrics()) {
      var distance = 0.0;
      while (distance < metric.length) {
        final end = (distance + 5).clamp(0, metric.length).toDouble();
        canvas.drawPath(metric.extractPath(distance, end), paint);
        distance += 9;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashedRoundedBorderPainter oldDelegate) =>
      false;
}
