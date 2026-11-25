/// Measurement units offered for field area settings.
enum MeasurementUnit {
  hectares('hectares'),
  acres('acres');

  const MeasurementUnit(this.storageValue);

  final String storageValue;

  /// Unknown and retired stored values safely fall back to hectares.
  static MeasurementUnit fromStorage(String? value) =>
      MeasurementUnit.values.firstWhere(
        (unit) => unit.storageValue == value,
        orElse: () => MeasurementUnit.hectares,
      );
}
