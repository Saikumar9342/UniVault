import 'package:cloud_firestore/cloud_firestore.dart';

enum RecordType {
  document,
  transaction,
  subscription,
  insurance,
  bill,
  loan,
  license,
  id,
  other;

  String get label => switch (this) {
        RecordType.document     => 'Document',
        RecordType.transaction  => 'Transaction',
        RecordType.subscription => 'Subscription',
        RecordType.insurance    => 'Insurance',
        RecordType.bill         => 'Bill',
        RecordType.loan         => 'Loan',
        RecordType.license      => 'License',
        RecordType.id           => 'ID Card',
        RecordType.other        => 'Other',
      };

  static RecordType fromString(String value) =>
      RecordType.values.firstWhere(
        (e) => e.name == value,
        orElse: () => RecordType.other,
      );
}

class RecordModel {
  final String id;
  final String userId;
  final String title;
  final double? amount;
  final String? category;
  final RecordType type;
  final String? provider;
  final DateTime? transactionDate;
  final DateTime? expiryDate;
  final int reminderDays;
  final String? fileUrl;
  final String? fileName;
  final String? notes;
  final bool isRecurring;
  final DateTime createdAt;
  final DateTime? updatedAt;

  const RecordModel({
    required this.id,
    required this.userId,
    required this.title,
    this.amount,
    this.category,
    required this.type,
    this.provider,
    this.transactionDate,
    this.expiryDate,
    this.reminderDays = 7,
    this.fileUrl,
    this.fileName,
    this.notes,
    this.isRecurring = false,
    required this.createdAt,
    this.updatedAt,
  });

  factory RecordModel.fromMap(String id, Map<String, dynamic> map) =>
      RecordModel(
        id:              id,
        userId:          map['userId'] as String,
        title:           map['title'] as String,
        amount:          (map['amount'] as num?)?.toDouble(),
        category:        map['category'] as String?,
        type:            RecordType.fromString(map['type'] as String? ?? 'other'),
        provider:        map['provider'] as String?,
        transactionDate: map['transactionDate'] != null
            ? (map['transactionDate'] as Timestamp).toDate()
            : null,
        expiryDate: map['expiryDate'] != null
            ? (map['expiryDate'] as Timestamp).toDate()
            : null,
        reminderDays: map['reminderDays'] as int? ?? 7,
        fileUrl:      map['fileUrl'] as String?,
        fileName:     map['fileName'] as String?,
        notes:        map['notes'] as String?,
        isRecurring:  map['isRecurring'] as bool? ?? false,
        createdAt:    (map['createdAt'] as Timestamp).toDate(),
        updatedAt:    map['updatedAt'] != null
            ? (map['updatedAt'] as Timestamp).toDate()
            : null,
      );

  Map<String, dynamic> toMap() => {
        'userId':          userId,
        'title':           title,
        'amount':          amount,
        'category':        category,
        'type':            type.name,
        'provider':        provider,
        'transactionDate': transactionDate != null
            ? Timestamp.fromDate(transactionDate!)
            : null,
        'expiryDate': expiryDate != null
            ? Timestamp.fromDate(expiryDate!)
            : null,
        'reminderDays': reminderDays,
        'fileUrl':      fileUrl,
        'fileName':     fileName,
        'notes':        notes,
        'isRecurring':  isRecurring,
        'createdAt':    Timestamp.fromDate(createdAt),
        'updatedAt':    updatedAt != null ? Timestamp.fromDate(updatedAt!) : null,
      };

  RecordModel copyWith({
    String? id,
    String? userId,
    String? title,
    double? amount,
    String? category,
    RecordType? type,
    String? provider,
    DateTime? transactionDate,
    DateTime? expiryDate,
    int? reminderDays,
    String? fileUrl,
    String? fileName,
    String? notes,
    bool? isRecurring,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) =>
      RecordModel(
        id:              id              ?? this.id,
        userId:          userId          ?? this.userId,
        title:           title           ?? this.title,
        amount:          amount          ?? this.amount,
        category:        category        ?? this.category,
        type:            type            ?? this.type,
        provider:        provider        ?? this.provider,
        transactionDate: transactionDate ?? this.transactionDate,
        expiryDate:      expiryDate      ?? this.expiryDate,
        reminderDays:    reminderDays    ?? this.reminderDays,
        fileUrl:         fileUrl         ?? this.fileUrl,
        fileName:        fileName        ?? this.fileName,
        notes:           notes           ?? this.notes,
        isRecurring:     isRecurring     ?? this.isRecurring,
        createdAt:       createdAt       ?? this.createdAt,
        updatedAt:       updatedAt       ?? this.updatedAt,
      );
}
