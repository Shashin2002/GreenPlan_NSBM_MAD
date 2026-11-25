class CustomFertilizer {
  const CustomFertilizer({
    required this.id,
    required this.name,
    required this.mixingRateGramsPerLitre,
    this.description = '',
    this.npkComposition = '',
    this.form = '',
  });

  final String id;
  final String name;
  final String description;
  final String npkComposition;
  final String form;
  final double mixingRateGramsPerLitre;

  String get normalizedName => name.trim().toLowerCase();
}

abstract interface class CustomFertilizerLibrary {
  String get ownerUid;
  bool get isCurrentOwner;
  Stream<List<CustomFertilizer>> watchCustomFertilizers();
  Future<CustomFertilizer> createCustomFertilizer(CustomFertilizer fertilizer);
  Future<void> updateCustomFertilizer(CustomFertilizer fertilizer);
  Future<void> deleteCustomFertilizer(String fertilizerId);
}
