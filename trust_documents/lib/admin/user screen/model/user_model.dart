import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  final String id;
  final String name;
  final String email;
  final String? photoUrl;
  final bool isBlocked;
  final String? role;
  final DateTime createdAt;

  UserModel({
    this.role,
    required this.id,
    required this.name,
    required this.email,
    this.photoUrl,
    required this.isBlocked,
    required this.createdAt,
  });

  factory UserModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return UserModel(
      id: doc.id,
      role: data['role']??"user",
      name: data['name'] ?? 'Unknown',
      email: data['email'] ?? '',
      photoUrl: data['photoUrl'],
      isBlocked: data['isBlocked'] ?? false,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  UserModel copyWith({
    bool? isBlocked,
    String? name,
    String? email,
    String? photoUrl,
    String? role,
  }) => UserModel(
        id: id,
        role: role ?? this.role,
        name: name ?? this.name,
        email: email ?? this.email,
        photoUrl: photoUrl ?? this.photoUrl,
        isBlocked: isBlocked ?? this.isBlocked,
        createdAt: createdAt,
      );
}