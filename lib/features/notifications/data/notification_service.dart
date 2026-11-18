import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/app_notification.dart';

class NotificationService {
  NotificationService({
    FirebaseFirestore? firestore,
    FirebaseAuth? auth,
  })  : _firestore = firestore ?? FirebaseFirestore.instance,
        _auth = auth ?? FirebaseAuth.instance;

  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  // Get the currently authenticated user's notification collection.
  CollectionReference<Map<String, dynamic>> get _notifications {
    final user = _auth.currentUser;

    if (user == null) {
      throw StateError('User is not logged in.');
    }

    return _firestore
        .collection('user_data')
        .doc(user.uid)
        .collection('notifications');
  }

  // Listen to notifications in real time.
  Stream<List<AppNotification>> getNotifications() {
    return _notifications
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map(AppNotification.fromFirestore)
              .toList(),
        );
  }

  // Save a received notification to Firestore.
  Future<void> saveNotification({
    required String title,
    required String body,
    String type = 'general',
    Map<String, dynamic> data = const {},
    String? notificationId,
  }) async {
    final document = notificationId == null
        ? _notifications.doc()
        : _notifications.doc(notificationId);

    await document.set({
      'title': title,
      'body': body,
      'type': type,
      'data': data,
      'isRead': false,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  // Mark one notification as read.
  Future<void> markAsRead(String notificationId) async {
    await _notifications.doc(notificationId).update({
      'isRead': true,
    });
  }

  // Mark all notifications as read.
  Future<void> markAllAsRead() async {
    final snapshot = await _notifications
        .where('isRead', isEqualTo: false)
        .get();

    final batch = _firestore.batch();

    for (final document in snapshot.docs) {
      batch.update(document.reference, {
        'isRead': true,
      });
    }

    await batch.commit();
  }

  // Delete one notification.
  Future<void> deleteNotification(String notificationId) async {
    await _notifications.doc(notificationId).delete();
  }
}