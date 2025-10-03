import 'package:cloud_firestore/cloud_firestore.dart';

class AppUser {
  final String uid;
  final String email;
  final String fullName;
  final String phoneNumber;
  final String address;
  final String department;
  final String year;
  final String rollNumber;
  final String role; // 'student', 'admin', 'faculty'
  final bool isVerified;
  final bool phoneVerified;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final DateTime? lastLoginAt;

  AppUser({
    required this.uid,
    required this.email,
    required this.fullName,
    required this.phoneNumber,
    required this.address,
    required this.department,
    required this.year,
    required this.rollNumber,
    this.role = 'student',
    this.isVerified = false,
    this.phoneVerified = false,
    required this.createdAt,
    this.updatedAt,
    this.lastLoginAt,
  });

  // Convert from Firestore document
  factory AppUser.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    
    return AppUser(
      uid: doc.id,
      email: data['email'] ?? '',
      fullName: data['fullName'] ?? '',
      phoneNumber: data['phoneNumber'] ?? '',
      address: data['address'] ?? '',
      department: data['department'] ?? '',
      year: data['year'] ?? '',
      rollNumber: data['rollNumber'] ?? '',
      role: data['role'] ?? 'student',
      isVerified: data['isVerified'] ?? false,
      phoneVerified: data['phoneVerified'] ?? false,
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      updatedAt: data['updatedAt'] != null 
          ? (data['updatedAt'] as Timestamp).toDate() 
          : null,
      lastLoginAt: data['lastLoginAt'] != null 
          ? (data['lastLoginAt'] as Timestamp).toDate() 
          : null,
    );
  }

  // Convert to Firestore document
  Map<String, dynamic> toFirestore() {
    return {
      'uid': uid,
      'email': email,
      'fullName': fullName,
      'phoneNumber': phoneNumber,
      'address': address,
      'department': department,
      'year': year,
      'rollNumber': rollNumber,
      'role': role,
      'isVerified': isVerified,
      'phoneVerified': phoneVerified,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': updatedAt != null ? Timestamp.fromDate(updatedAt!) : null,
      'lastLoginAt': lastLoginAt != null ? Timestamp.fromDate(lastLoginAt!) : null,
    };
  }

  // Copy with changes
  AppUser copyWith({
    String? uid,
    String? email,
    String? fullName,
    String? phoneNumber,
    String? address,
    String? department,
    String? year,
    String? rollNumber,
    String? role,
    bool? isVerified,
    bool? phoneVerified,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? lastLoginAt,
  }) {
    return AppUser(
      uid: uid ?? this.uid,
      email: email ?? this.email,
      fullName: fullName ?? this.fullName,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      address: address ?? this.address,
      department: department ?? this.department,
      year: year ?? this.year,
      rollNumber: rollNumber ?? this.rollNumber,
      role: role ?? this.role,
      isVerified: isVerified ?? this.isVerified,
      phoneVerified: phoneVerified ?? this.phoneVerified,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      lastLoginAt: lastLoginAt ?? this.lastLoginAt,
    );
  }

  // Check if user is admin
  bool get isAdmin => role == 'admin';

  // Check if user is faculty
  bool get isFaculty => role == 'faculty';

  // Check if user is student
  bool get isStudent => role == 'student';
}