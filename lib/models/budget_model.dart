import 'package:cloud_firestore/cloud_firestore.dart';

class BudgetModel {
  final String id;
  final String userId;
  final String month; // format: "2024-01"
  final double limit;
  final double spent;
  final DateTime createdAt;
  final DateTime? updatedAt;

  const BudgetModel({
    required this.id,
    required this.userId,
    required this.month,
    required this.limit,
    required this.spent,
    required this.createdAt,
    this.updatedAt,
  });

  double get remaining => (limit - spent).clamp(0, double.infinity);
  double get percentage => limit > 0 ? (spent / limit * 100).clamp(0, 100) : 0;
  bool get isWarning  => percentage >= 80 && percentage < 100;
  bool get isExceeded => spent > limit;

  factory BudgetModel.fromMap(String id, Map<String, dynamic> map) =>
      BudgetModel(
        id:        id,
        userId:    map['userId'] as String,
        month:     map['month'] as String,
        limit:     (map['limit'] as num).toDouble(),
        spent:     (map['spent'] as num? ?? 0).toDouble(),
        createdAt: (map['createdAt'] as Timestamp).toDate(),
        updatedAt: map['updatedAt'] != null
            ? (map['updatedAt'] as Timestamp).toDate()
            : null,
      );

  Map<String, dynamic> toMap() => {
        'userId':    userId,
        'month':     month,
        'limit':     limit,
        'spent':     spent,
        'createdAt': Timestamp.fromDate(createdAt),
        'updatedAt': updatedAt != null ? Timestamp.fromDate(updatedAt!) : null,
      };

  BudgetModel copyWith({
    String? id,
    String? userId,
    String? month,
    double? limit,
    double? spent,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) =>
      BudgetModel(
        id:        id        ?? this.id,
        userId:    userId    ?? this.userId,
        month:     month     ?? this.month,
        limit:     limit     ?? this.limit,
        spent:     spent     ?? this.spent,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
      );
}
