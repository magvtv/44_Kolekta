import 'package:cloud_firestore/cloud_firestore.dart';

class User {
  final String id;
  final String deviceToken;
  final String? email;
  final String? phoneNumber;
  final List<String> collectedIds;
  final DateTime createdAt;
  final int totalPurchases;

  const User({
    required this.id,
    required this.deviceToken,
    this.email,
    this.phoneNumber,
    required this.collectedIds,
    required this.createdAt,
    required this.totalPurchases,
  });

  factory User.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return User(
      id: doc.id,
      deviceToken: data['deviceToken'] ?? '',
      email: data['email'],
      phoneNumber: data['phoneNumber'],
      collectedIds: List<String>.from(data['collectedIds'] ?? []),
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      totalPurchases: data['totalPurchases'] ?? 0,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'deviceToken': deviceToken,
      'email': email,
      'phoneNumber': phoneNumber,
      'collectedIds': collectedIds,
      'createdAt': Timestamp.fromDate(createdAt),
      'totalPurchases': totalPurchases,
    };
  }

  User copyWith({
    String? id,
    String? deviceToken,
    String? email,
    String? phoneNumber,
    List<String>? collectedIds,
    DateTime? createdAt,
    int? totalPurchases,
  }) {
    return User(
      id: id ?? this.id,
      deviceToken: deviceToken ?? this.deviceToken,
      email: email ?? this.email,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      collectedIds: collectedIds ?? this.collectedIds,
      createdAt: createdAt ?? this.createdAt,
      totalPurchases: totalPurchases ?? this.totalPurchases,
    );
  }
}