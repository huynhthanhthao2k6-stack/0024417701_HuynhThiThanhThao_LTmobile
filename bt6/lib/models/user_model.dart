import 'package:firebase_database/firebase_database.dart';

class UserModel {
  final String id;
  final String fullName;
  final String email;
  final String phone;
  final String role; // 'Admin' hoặc 'User'
  final String status; // 'Active' hoặc 'Blocked'
  final String createdAt;

  UserModel({
    required this.id,
    required this.fullName,
    required this.email,
    required this.phone,
    this.role = 'User',
    this.status = 'Active',
    required this.createdAt,
  });

  factory UserModel.fromSnapshot(DataSnapshot snapshot) {
    final data = Map<String, dynamic>.from(snapshot.value as Map);
    return UserModel(
      id: snapshot.key ?? '',
      fullName: data['fullName'] ?? '',
      email: data['email'] ?? '',
      phone: data['phone'] ?? '',
      role: data['role'] ?? 'User',
      status: data['status'] ?? 'Active',
      createdAt: data['createdAt'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'fullName': fullName,
      'email': email,
      'phone': phone,
      'role': role,
      'status': status,
      'createdAt': createdAt,
    };
  }
}
