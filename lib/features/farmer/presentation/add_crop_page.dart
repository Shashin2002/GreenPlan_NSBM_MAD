import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Lets a grower add a crop without generating an AI task schedule.
class AddCropPage extends StatefulWidget {
  const AddCropPage({super.key});

  @override
  State<AddCropPage> createState() => _AddCropPageState();
}

class _AddCropPageState extends State<AddCropPage> {
  static const _sriLankanCrops = [
    'Cucumber', 'Bell pepper (Capsicum)', 'Tomato', 'Cherry tomato',
    'Broccoli', 'Lettuce', 'Spinach', 'Cabbage', 'Cauliflower', 'Kale',
    'Zucchini', 'Eggplant (Brinjal)', 'Green beans', 'Chilli pepper',
    'Sweet pepper', 'Basil', 'Mint', 'Parsley', 'Other (type manually)',
  ];
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  String? _selectedCrop;
  DateTime _plantingDate = DateUtils.dateOnly(DateTime.now());
  bool _isSaving = false;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _selectPlantingDate() async {
    final selected = await showDatePicker(
      context: context,
      initialDate: _plantingDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (selected != null && mounted) {
      setState(() => _plantingDate = DateUtils.dateOnly(selected));
    }
  }

  Future<void> _saveCrop() async {
    if (!_formKey.currentState!.validate() || _isSaving) return;
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      _showMessage('Sign in to add a crop.');
      return;
    }

    setState(() => _isSaving = true);
    final now = DateTime.now();
    final cropId = FirebaseFirestore.instance.collection('Farmers').doc().id;
    final crop = <String, dynamic>{
      'id': cropId,
      'name': _nameController.text.trim(),
      'weeks': <Map<String, dynamic>>[],
      'progressPercentage': 0,
      'daysSinceFirstPlanting': now.difference(_plantingDate).inDays.clamp(0, 36500),
      'createdAt': now.toIso8601String(),
      'plantingDate': _plantingDate.toIso8601String(),
      'entryType': 'manual',
    };

    try {
      await FirebaseFirestore.instance.collection('Farmers').doc(user.uid).set(
        {'crops': FieldValue.arrayUnion([crop])},
        SetOptions(merge: true),
      );
      if (mounted) Navigator.of(context).pop(true);
    } on FirebaseException catch (error) {
      _showMessage('Could not save the crop (${error.code}).');
    } on Object {
      _showMessage('Could not save the crop. Please try again.');
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    const green = Color(0xFF2E7D32);
    final dateLabel = MaterialLocalizations.of(context).formatMediumDate(_plantingDate);
    return Scaffold(
      backgroundColor: const Color(0xFFF4F7F5),
      appBar: AppBar(
        backgroundColor: green,
        foregroundColor: Colors.white,
        title: Text('Add Crop', style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
      ),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 700),
          child: Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Container(
                  padding: const EdgeInsets.all(22),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(colors: [Color(0xFF2E7D32), Color(0xFF66BB6A)]),
                    borderRadius: BorderRadius.circular(22),
                    boxShadow: const [BoxShadow(color: Color(0x332E7D32), blurRadius: 18, offset: Offset(0, 8))],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(children: [
                        const CircleAvatar(backgroundColor: Color(0x33FFFFFF), child: Icon(Icons.grass, color: Colors.white)),
                        const SizedBox(width: 14),
                        Text('Add a crop', style: GoogleFonts.poppins(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w700)),
                      ]),
                      const SizedBox(height: 12),
                      Text('Record a crop in your active crops with its planting date.', style: GoogleFonts.poppins(color: Colors.white.withOpacity(0.9))),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Crop details', style: GoogleFonts.poppins(fontSize: 17, fontWeight: FontWeight.w600)),
                      const SizedBox(height: 16),
                      DropdownButtonFormField<String>(
                        value: _selectedCrop,
                        isExpanded: true,
                        decoration: InputDecoration(
                          labelText: 'Choose a greenhouse crop',
                          prefixIcon: const Icon(Icons.eco_outlined),
                          filled: true,
                          fillColor: const Color(0xFFF8FAF8),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
                        ),
                        items: _sriLankanCrops.map((crop) => DropdownMenuItem(value: crop, child: Text(crop, overflow: TextOverflow.ellipsis))).toList(),
                        onChanged: _isSaving ? null : (crop) {
                          setState(() {
                            _selectedCrop = crop;
                            if (crop != null && crop != 'Other (type manually)') {
                              _nameController.text = crop;
                            } else if (crop == 'Other (type manually)') {
                              _nameController.clear();
                            }
                          });
                        },
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _nameController,
                        textCapitalization: TextCapitalization.words,
                        decoration: InputDecoration(
                          labelText: _selectedCrop == 'Other (type manually)' || _selectedCrop == null ? 'Crop name' : 'Crop name (editable)',
                          hintText: 'Choose above or enter another crop',
                          prefixIcon: const Icon(Icons.edit_outlined),
                          filled: true,
                          fillColor: const Color(0xFFF8FAF8),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) return 'Enter a crop name.';
                          if (value.trim().length > 60) return 'Crop name must be 60 characters or fewer.';
                          return null;
                        },
                      ),
                      const SizedBox(height: 14),
                      InkWell(
                        onTap: _isSaving ? null : _selectPlantingDate,
                        borderRadius: BorderRadius.circular(14),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF8FAF8),
                            border: Border.all(color: const Color(0xFFB7D7BA)),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 44,
                                height: 44,
                                decoration: BoxDecoration(
                                  color: const Color(0xFFE5F2E7),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: const Icon(Icons.calendar_month_outlined, color: green),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text('Planting date', style: GoogleFonts.poppins(fontSize: 12, color: Colors.black54)),
                                    Text(dateLabel, style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
                                  ],
                                ),
                              ),
                              const Icon(Icons.edit_calendar_outlined, color: green),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                FilledButton.icon(
                  onPressed: _isSaving ? null : _saveCrop,
                  icon: _isSaving
                      ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                      : const Icon(Icons.add),
                  label: Text(_isSaving ? 'Saving...' : 'Save Crop', style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
                  style: FilledButton.styleFrom(
                    backgroundColor: green,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

