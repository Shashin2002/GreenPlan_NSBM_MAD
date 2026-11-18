import 'package:cloud_firestore/cloud_firestore.dart';

class AppNotification {
  const AppNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.type,
    required this.createdAt,
    required this.isRead,
    this.data = const {},
  });

  final String id;
  final String title;
  final String body;
  final String type;
  final DateTime createdAt;
  final bool isRead;
  final Map<String, dynamic> data;

  factory AppNotification.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> document,
  ) {
    final json = document.data() ?? {};

    return AppNotification(
      id: document.id,
      title: json['title'] as String? ?? 'Notification',
      body: json['body'] as String? ?? '',
      type: json['type'] as String? ?? 'general',
      createdAt: (json['createdAt'] as Timestamp?)?.toDate() ??
          DateTime.now(),
      isRead: json['isRead'] as bool? ?? false,
      data: Map<String, dynamic>.from(
        json['data'] as Map? ?? {},
      ),
    );
  }
}