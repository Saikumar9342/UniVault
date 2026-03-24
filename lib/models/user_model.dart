import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  final String uid;
  final String email;
  final String displayName;
  final String? photoUrl;
  final DateTime createdAt;
  final DateTime? lastLogin;
  final String? fcmToken;

  const UserModel({
    required this.uid,
    required this.email,
    required this.displayName,
    this.photoUrl,
    required this.createdAt,
    this.lastLogin,
    this.fcmToken,
  });

  factory UserModel.fromMap(Map<String, dynamic> map) => UserModel(
        uid:         map['uid'] as String,
        email:       map['email'] as String,
        displayName: map['displayName'] as String,
        photoUrl:    map['photoUrl'] as String?,
        createdAt:   (map['createdAt'] as Timestamp).toDate(),
        lastLogin:   map['lastLogin'] != null
            ? (map['lastLogin'] as Timestamp).toDate()
            : null,
        fcmToken:    map['fcmToken'] as String?,
      );

  Map<String, dynamic> toMap() => {
        'uid':         uid,
        'email':       email,
        'displayName': displayName,
        'photoUrl':    photoUrl,
        'createdAt':   Timestamp.fromDate(createdAt),
        'lastLogin':   lastLogin != null ? Timestamp.fromDate(lastLogin!) : null,
        'fcmToken':    fcmToken,
      };

  UserModel copyWith({
    String? uid,
    String? email,
    String? displayName,
    String? photoUrl,
    DateTime? createdAt,
    DateTime? lastLogin,
    String? fcmToken,
  }) =>
      UserModel(
        uid:         uid         ?? this.uid,
        email:       email       ?? this.email,
        displayName: displayName ?? this.displayName,
        photoUrl:    photoUrl    ?? this.photoUrl,
        createdAt:   createdAt   ?? this.createdAt,
        lastLogin:   lastLogin   ?? this.lastLogin,
        fcmToken:    fcmToken    ?? this.fcmToken,
      );
}
