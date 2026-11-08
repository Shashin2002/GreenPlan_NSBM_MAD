import 'fertilizer_feeding_entry.dart';

class FeedingCrop {
  const FeedingCrop(
    this.id,
    this.name, {
    this.source = 'crops',
    this.plantedAt,
    this.durationDays,
  });
  final String id;
  final String name;
  final String source;
  final DateTime? plantedAt;
  final int? durationDays;

  bool get hasGrowthCycle =>
      plantedAt != null && durationDays != null && durationDays! > 0;
}

class FeedingListing {
  const FeedingListing(
    this.entries, {
    this.fromCache = false,
    this.hasPendingWrites = false,
  });
  final List<FertilizerFeedingEntry> entries;
  final bool fromCache;
  final bool hasPendingWrites;
}

abstract interface class FertilizerScheduleRepository {
  String get ownerUid;
  bool get isCurrentOwner;
  Stream<String?> get authChanges;
  Future<List<FeedingCrop>> loadCrops();
  Stream<FeedingListing> watch();
  String newId();
  Future<void> save(FertilizerFeedingEntry entry, {bool create = false});
  Future<void> delete(String entryId);
}
