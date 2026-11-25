import 'package:cloud_firestore/cloud_firestore.dart';

/// The small, schema-aware read model used by the Home dashboard.
///
/// `Farmers/{uid}` stores crops as embedded maps, and each crop owns embedded
/// weeks and tasks.  This class deliberately does not infer task due dates or
/// statuses: those fields are not part of the verified contract.
class DashboardSummary {
  const DashboardSummary({required this.cropCount, required this.taskCount});

  factory DashboardSummary.fromFarmerData(Object? value) {
    if (value is! Map) return const DashboardSummary.empty();
    final crops = value['crops'];
    if (crops is! List) return const DashboardSummary.empty();

    var cropCount = 0;
    var taskCount = 0;
    for (final crop in crops) {
      if (crop is! Map) continue;
      // Existing crop deletion removes an entry from this array; no archived
      // marker is part of the established Dashboard data contract.
      cropCount++;
      final weeks = crop['weeks'];
      if (weeks is! List) continue;
      for (final week in weeks) {
        if (week is! Map) continue;
        final tasks = week['tasks'];
        if (tasks is List) taskCount += tasks.length;
      }
    }
    return DashboardSummary(cropCount: cropCount, taskCount: taskCount);
  }

  const DashboardSummary.empty()
      : cropCount = 0,
        taskCount = 0;

  final int cropCount;
  final int taskCount;
}

// This interface is an injection boundary implemented by production and test adapters.
// ignore: one_member_abstracts
abstract interface class DashboardGateway {
  Future<DashboardSummary> loadSummary(String userId);
}

class FirestoreDashboardGateway implements DashboardGateway {
  FirestoreDashboardGateway({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  @override
  Future<DashboardSummary> loadSummary(String userId) async {
    final snapshot = await _firestore.collection('Farmers').doc(userId).get();
    return snapshot.exists
        ? DashboardSummary.fromFarmerData(snapshot.data())
        : const DashboardSummary.empty();
  }
}
