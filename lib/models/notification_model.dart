import 'package:cloud_firestore/cloud_firestore.dart';

enum NotificationType { expiry, budget, ai, subscription, system }

class NotificationModel {
  final String id;
  final String userId;
  final String title;
  final String body;
  final NotificationType type;
  final bool isRead;
  final String? relatedId; // recordId or budgetId
  final DateTime createdAt;

  const NotificationModel({
    required this.id,
    required this.userId,
    required this.title,
    required this.body,
    required this.type,
    this.isRead = false,
    this.relatedId,
    required this.createdAt,
  });

  factory NotificationModel.fromMap(String id, Map<String, dynamic> map) =>
      NotificationModel(
        id:        id,
        userId:    map['userId'] as String,
        title:     map['title'] as String,
        body:      map['body'] as String,
        type:      NotificationType.values.firstWhere(
          (e) => e.name == map['type'],
          orElse: () => NotificationType.system,
        ),
        isRead:    map['isRead'] as bool? ?? false,
        relatedId: map['relatedId'] as String?,
        createdAt: (map['createdAt'] as Timestamp).toDate(),
      );

  Map<String, dynamic> toMap() => {
        'userId':    userId,
        'title':     title,
        'body':      body,
        'type':      type.name,
        'isRead':    isRead,
        'relatedId': relatedId,
        'createdAt': Timestamp.fromDate(createdAt),
      };

  NotificationModel copyWith({bool? isRead}) => NotificationModel(
        id:        id,
        userId:    userId,
        title:     title,
        body:      body,
        type:      type,
        isRead:    isRead ?? this.isRead,
        relatedId: relatedId,
        createdAt: createdAt,
      );
}
