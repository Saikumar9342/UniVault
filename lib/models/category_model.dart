import 'package:cloud_firestore/cloud_firestore.dart';

class CategoryModel {
  final String id;
  final String userId;
  final String name;
  final String icon;    // codepoint as hex string
  final int color;      // ARGB integer
  final bool isDefault;
  final DateTime createdAt;

  const CategoryModel({
    required this.id,
    required this.userId,
    required this.name,
    required this.icon,
    required this.color,
    this.isDefault = false,
    required this.createdAt,
  });

  factory CategoryModel.fromMap(String id, Map<String, dynamic> map) =>
      CategoryModel(
        id:        id,
        userId:    map['userId'] as String,
        name:      map['name'] as String,
        icon:      map['icon'] as String,
        color:     map['color'] as int,
        isDefault: map['isDefault'] as bool? ?? false,
        createdAt: (map['createdAt'] as Timestamp).toDate(),
      );

  Map<String, dynamic> toMap() => {
        'userId':    userId,
        'name':      name,
        'icon':      icon,
        'color':     color,
        'isDefault': isDefault,
        'createdAt': Timestamp.fromDate(createdAt),
      };
}

// Default categories seeded on first login
final defaultCategories = [
  {'name': 'Food',         'icon': '0xe56c', 'color': 0xFFEF4444},
  {'name': 'Transport',    'icon': '0xe531', 'color': 0xFF3B82F6},
  {'name': 'Health',       'icon': '0xe3f5', 'color': 0xFF10B981},
  {'name': 'Shopping',     'icon': '0xe59c', 'color': 0xFFF59E0B},
  {'name': 'Bills',        'icon': '0xe870', 'color': 0xFF8B5CF6},
  {'name': 'Insurance',    'icon': '0xe6f9', 'color': 0xFF06B6D4},
  {'name': 'Loan',         'icon': '0xe870', 'color': 0xFFEC4899},
  {'name': 'Entertainment','icon': '0xe87c', 'color': 0xFFF97316},
  {'name': 'Other',        'icon': '0xe8b8', 'color': 0xFF6B7280},
];
