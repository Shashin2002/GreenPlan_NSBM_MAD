import 'fertilizer_feeding_entry.dart';

class FeedingCrop {
  const FeedingCrop(this.id, this.name);
  final String id;
  final String name;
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
}
