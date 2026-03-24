import 'package:cloud_firestore/cloud_firestore.dart';

class DocumentModel {
  final String id;
  final String userId;
  final String name;
  final String? description;
  final String fileUrl;
  final String fileName;
  final String fileType; // 'pdf', 'image'
  final int fileSize;    // bytes
  final String? category;
  final DateTime? expiryDate;
  final DateTime uploadedAt;

  const DocumentModel({
    required this.id,
    required this.userId,
    required this.name,
    this.description,
    required this.fileUrl,
    required this.fileName,
    required this.fileType,
    required this.fileSize,
    this.category,
    this.expiryDate,
    required this.uploadedAt,
  });

  bool get isPdf   => fileType.toLowerCase() == 'pdf';
  bool get isImage => ['jpg', 'jpeg', 'png', 'webp'].contains(fileType.toLowerCase());

  String get fileSizeFormatted {
    if (fileSize < 1024) return '${fileSize}B';
    if (fileSize < 1024 * 1024) return '${(fileSize / 1024).toStringAsFixed(1)}KB';
    return '${(fileSize / (1024 * 1024)).toStringAsFixed(1)}MB';
  }

  factory DocumentModel.fromMap(String id, Map<String, dynamic> map) =>
      DocumentModel(
        id:          id,
        userId:      map['userId'] as String,
        name:        map['name'] as String,
        description: map['description'] as String?,
        fileUrl:     map['fileUrl'] as String,
        fileName:    map['fileName'] as String,
        fileType:    map['fileType'] as String,
        fileSize:    map['fileSize'] as int? ?? 0,
        category:    map['category'] as String?,
        expiryDate:  map['expiryDate'] != null
            ? (map['expiryDate'] as Timestamp).toDate()
            : null,
        uploadedAt:  (map['uploadedAt'] as Timestamp).toDate(),
      );

  Map<String, dynamic> toMap() => {
        'userId':      userId,
        'name':        name,
        'description': description,
        'fileUrl':     fileUrl,
        'fileName':    fileName,
        'fileType':    fileType,
        'fileSize':    fileSize,
        'category':    category,
        'expiryDate':  expiryDate != null ? Timestamp.fromDate(expiryDate!) : null,
        'uploadedAt':  Timestamp.fromDate(uploadedAt),
      };
}
