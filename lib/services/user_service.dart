import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/user_model.dart';

class UserService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Collection reference
  CollectionReference get _usersCollection => _firestore.collection('users');

  // Get current user data
  Future<AppUser?> getCurrentUser() async {
    if (_auth.currentUser == null) return null;

    try {
      DocumentSnapshot doc = await _usersCollection.doc(_auth.currentUser!.uid).get();
      if (doc.exists) {
        return AppUser.fromFirestore(doc);
      }
      return null;
    } catch (e) {
      print('Error getting current user: $e');
      return null;
    }
  }

  // Get current user stream
  Stream<AppUser?> getCurrentUserStream() {
    if (_auth.currentUser == null) {
      return Stream.value(null);
    }

    return _usersCollection
        .doc(_auth.currentUser!.uid)
        .snapshots()
        .map((doc) {
      if (doc.exists) {
        return AppUser.fromFirestore(doc);
      }
      return null;
    });
  }

  // Get user by ID
  Future<AppUser?> getUserById(String userId) async {
    try {
      DocumentSnapshot doc = await _usersCollection.doc(userId).get();
      if (doc.exists) {
        return AppUser.fromFirestore(doc);
      }
      return null;
    } catch (e) {
      print('Error getting user by ID: $e');
      return null;
    }
  }

  // Get all users (admin only)
  Stream<List<AppUser>> getAllUsers() {
    return _usersCollection
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) => AppUser.fromFirestore(doc)).toList();
    });
  }

  // Get users by role
  Stream<List<AppUser>> getUsersByRole(String role) {
    return _usersCollection
        .where('role', isEqualTo: role)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) => AppUser.fromFirestore(doc)).toList();
    });
  }

  // Update user profile
  Future<void> updateUserProfile(Map<String, dynamic> updates) async {
    if (_auth.currentUser == null) {
      throw 'User not authenticated';
    }

    try {
      updates['updatedAt'] = FieldValue.serverTimestamp();
      await _usersCollection.doc(_auth.currentUser!.uid).update(updates);
    } catch (e) {
      print('Error updating user profile: $e');
      throw 'Failed to update profile: $e';
    }
  }

  // Update user by admin
  Future<void> updateUserByAdmin(String userId, Map<String, dynamic> updates) async {
    if (_auth.currentUser == null) {
      throw 'User not authenticated';
    }

    try {
      updates['updatedAt'] = FieldValue.serverTimestamp();
      await _usersCollection.doc(userId).update(updates);
    } catch (e) {
      print('Error updating user by admin: $e');
      throw 'Failed to update user: $e';
    }
  }

  // Update last login
  Future<void> updateLastLogin() async {
    if (_auth.currentUser == null) return;

    try {
      await _usersCollection.doc(_auth.currentUser!.uid).update({
        'lastLoginAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      print('Error updating last login: $e');
    }
  }

  // Verify user (admin only)
  Future<void> verifyUser(String userId) async {
    if (_auth.currentUser == null) {
      throw 'User not authenticated';
    }

    try {
      await _usersCollection.doc(userId).update({
        'isVerified': true,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      print('Error verifying user: $e');
      throw 'Failed to verify user: $e';
    }
  }

  // Change user role (admin only)
  Future<void> changeUserRole(String userId, String newRole) async {
    if (_auth.currentUser == null) {
      throw 'User not authenticated';
    }

    try {
      await _usersCollection.doc(userId).update({
        'role': newRole,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      print('Error changing user role: $e');
      throw 'Failed to change user role: $e';
    }
  }

  // Delete user account (admin only)
  Future<void> deleteUser(String userId) async {
    if (_auth.currentUser == null) {
      throw 'User not authenticated';
    }

    try {
      await _usersCollection.doc(userId).delete();
    } catch (e) {
      print('Error deleting user: $e');
      throw 'Failed to delete user: $e';
    }
  }

  // Search users
  Future<List<AppUser>> searchUsers(String query) async {
    try {
      QuerySnapshot snapshot = await _usersCollection.get();

      List<AppUser> users = snapshot.docs
          .map((doc) => AppUser.fromFirestore(doc))
          .where((user) =>
              user.fullName.toLowerCase().contains(query.toLowerCase()) ||
              user.email.toLowerCase().contains(query.toLowerCase()) ||
              user.rollNumber.toLowerCase().contains(query.toLowerCase()) ||
              user.department.toLowerCase().contains(query.toLowerCase()))
          .toList();

      return users;
    } catch (e) {
      print('Error searching users: $e');
      return [];
    }
  }

  // Get users by department
  Stream<List<AppUser>> getUsersByDepartment(String department) {
    return _usersCollection
        .where('department', isEqualTo: department)
        .orderBy('fullName')
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) => AppUser.fromFirestore(doc)).toList();
    });
  }

  // Get users by year
  Stream<List<AppUser>> getUsersByYear(String year) {
    return _usersCollection
        .where('year', isEqualTo: year)
        .orderBy('fullName')
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) => AppUser.fromFirestore(doc)).toList();
    });
  }

  // Get user statistics
  Future<Map<String, int>> getUserStatistics() async {
    try {
      QuerySnapshot allUsers = await _usersCollection.get();
      QuerySnapshot students = await _usersCollection
          .where('role', isEqualTo: 'student')
          .get();
      QuerySnapshot faculty = await _usersCollection
          .where('role', isEqualTo: 'faculty')
          .get();
      QuerySnapshot admins = await _usersCollection
          .where('role', isEqualTo: 'admin')
          .get();
      QuerySnapshot verified = await _usersCollection
          .where('isVerified', isEqualTo: true)
          .get();

      return {
        'totalUsers': allUsers.docs.length,
        'students': students.docs.length,
        'faculty': faculty.docs.length,
        'admins': admins.docs.length,
        'verified': verified.docs.length,
      };
    } catch (e) {
      print('Error getting user statistics: $e');
      return {
        'totalUsers': 0,
        'students': 0,
        'faculty': 0,
        'admins': 0,
        'verified': 0,
      };
    }
  }

  // Check if user exists by email
  Future<bool> userExistsByEmail(String email) async {
    try {
      QuerySnapshot snapshot = await _usersCollection
          .where('email', isEqualTo: email)
          .get();
      return snapshot.docs.isNotEmpty;
    } catch (e) {
      print('Error checking user existence: $e');
      return false;
    }
  }

  // Check if roll number exists
  Future<bool> rollNumberExists(String rollNumber) async {
    try {
      QuerySnapshot snapshot = await _usersCollection
          .where('rollNumber', isEqualTo: rollNumber)
          .get();
      return snapshot.docs.isNotEmpty;
    } catch (e) {
      print('Error checking roll number: $e');
      return false;
    }
  }
}